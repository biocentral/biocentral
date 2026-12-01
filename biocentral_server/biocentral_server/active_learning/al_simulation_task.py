import base64
import tempfile
import torch
import random
import numpy as np
import torchmetrics

from pathlib import Path
from biotrainer_core.functions.seeding import seed_all
from biotrainer_core.data_classes import BiotrainerModelResult, SequenceData, Variant
from typing import Callable, Tuple, List, Optional, Set, Dict, Union
from biotrainer.shared import SimpleTorchMetricsCalculator, Bootstrapper

from .delta_embeddings import with_delta_embeddings
from .evaluation import evaluate
from .model_bundle import ModelBundle
from .al_iteration_tasks import (
    ActiveLearningEngineeringIterationTask,
    ActiveLearningScreeningIterationTask,
)
from .al_config import (
    ActiveLearningEngineeringCampaignConfig,
    ActiveLearningEngineeringIterationConfig,
    ActiveLearningEngineeringSimulationConfig,
    ActiveLearningScreeningCampaignConfig,
    ActiveLearningScreeningIterationConfig,
    ActiveLearningScreeningSimulationConfig,
    ActiveLearningEvaluationSchedule,
    ActiveLearningModelType,
    ActiveLearningOptimizationMode,
)

from ..utils import get_logger
from ..server_management import (
    TaskInterface,
    TaskDTO,
    TaskStatus,
    ActiveLearningEvaluationResult,
    ActiveLearningIterationResult,
    ActiveLearningScreeningSimulationResult,
    BiocentralModelResult,
    BiotrainerCheckpoint,
    PreEmbedMixin,
)

logger = get_logger(__name__)

# Landscape variants embedded per request
LANDSCAPE_EMBEDDING_CHUNK_SIZE = 20_000


class ActiveLearningSimulationTask(TaskInterface, PreEmbedMixin):
    """Round loop shared by simulations: reveal labels, count hits, track metrics, stop.

    Subclasses decide how a single iteration is run.
    """

    def __init__(
        self,
        al_campaign_config: Union[
            ActiveLearningScreeningCampaignConfig,
            ActiveLearningEngineeringCampaignConfig,
        ],
        al_simulation_config: Union[
            ActiveLearningScreeningSimulationConfig,
            ActiveLearningEngineeringSimulationConfig,
        ],
    ):
        super().__init__()
        self.al_campaign_config = al_campaign_config
        self.al_simulation_config = al_simulation_config

        self.all_labels_dict: Dict[str, str] = {
            data_point.seq_id: str(data_point.label)
            for data_point in self.al_simulation_config.simulation_data
        }
        # Save all labels for discrete optimization mode to avoid problems with label masking
        self.all_discrete_labels_set: Optional[Set[str]] = (
            {
                str(data_point.label).lower()
                for data_point in self.al_simulation_config.simulation_data
                if data_point.label is not None
            }
            if self.al_campaign_config.optimization_mode
            == ActiveLearningOptimizationMode.DISCRETE
            else None
        )

        self.al_simulation_result = ActiveLearningScreeningSimulationResult(
            campaign_name=self.al_campaign_config.name,
            potential_hits=self._get_potential_hits(),
        )

    def _get_potential_hits(self) -> List[str]:
        sim_data_ids = set(
            [
                data_point.seq_id
                for data_point in self.al_simulation_config.simulation_data
            ]
        )
        # Re-use the hits calculation to calculate all potential targets across the simulation data
        return self._calculate_hits(iteration_suggestions=sim_data_ids)

    def _get_start_data(self) -> Tuple[List[SequenceData], int]:
        start_ids_set: set[str]
        if self.al_simulation_config.start_ids:
            start_ids_set = set(self.al_simulation_config.start_ids)
        else:
            random_instance = random.Random(self.al_campaign_config.seed)
            random_sample = random_instance.sample(
                self.al_simulation_config.simulation_data,
                self.al_simulation_config.n_start,
            )
            start_ids_set = set([data_point.seq_id for data_point in random_sample])
        return [
            data_point.copy_with_label(label=data_point.label, set_name="train")
            if data_point.seq_id in start_ids_set
            else data_point.copy_without_label()
            for data_point in self.al_simulation_config.simulation_data
        ], len(start_ids_set)

    def _run_single_iteration(
        self,
        iteration_number: int,
        n_to_suggest: int,
        coefficient: float,
        current_training_data: List[SequenceData],
        update_dto_callback: Callable,
    ) -> ActiveLearningIterationResult:
        raise NotImplementedError

    def _canonicalize_iteration_result(
        self,
        al_iteration_result: ActiveLearningIterationResult,
        update_dto_callback: Callable,
    ) -> ActiveLearningIterationResult:
        """Express the result's entity ids as simulation_data seq_ids."""
        return al_iteration_result

    def _run_iteration_task(
        self, al_iteration_task: TaskInterface, update_dto_callback: Callable
    ) -> ActiveLearningIterationResult:
        al_iteration_dto: Optional[TaskDTO] = None
        for current_dto in self.run_subtask(al_iteration_task):
            al_iteration_dto = current_dto
            update_dto_callback(al_iteration_dto)

        if not al_iteration_dto or al_iteration_dto.al_iteration_result is None:
            update_dto_callback(TaskDTO.errored("AL iteration failed!"))
            raise Exception("No AL iteration result received!")

        return al_iteration_dto.al_iteration_result

    @staticmethod
    def _compute_next_coefficient(coefficient: float, n_iteration_hits: int) -> float:
        """Exploration coefficient for the next round, given the hits of the last one.

        TODO implement
        """
        step = 0.1
        coefficient += -step if n_iteration_hits > 0 else step
        return min(1.0, max(0.0, coefficient))

    def _calculate_hits(self, iteration_suggestions: Set[str]) -> List[str]:
        """Calculate the number of target successes (hits) for the given iteration suggestions (seq_ids)."""
        min_max_percentile = self.al_simulation_config.hit_percentile
        suggestion_labels = {
            seq_id: self.all_labels_dict[seq_id] for seq_id in iteration_suggestions
        }

        mode = self.al_campaign_config.optimization_mode
        match mode:
            case ActiveLearningOptimizationMode.MAXIMIZE:
                all_labels_float = {
                    seq_id: float(self.all_labels_dict[seq_id])
                    for seq_id in self.all_labels_dict
                }
                suggestion_labels_float = {
                    seq_id: float(label) for seq_id, label in suggestion_labels.items()
                }
                max_percentile = np.percentile(
                    list(all_labels_float.values()), 100 - min_max_percentile
                )
                over_percentile = [
                    sugg_id
                    for sugg_id, sugg_label in suggestion_labels_float.items()
                    if sugg_label >= max_percentile
                ]
                assert len(over_percentile) == len(
                    set(over_percentile)
                ), f"Found duplicates: {over_percentile}"
                return over_percentile
            case ActiveLearningOptimizationMode.MINIMIZE:
                all_labels_float = {
                    seq_id: float(self.all_labels_dict[seq_id])
                    for seq_id in self.all_labels_dict
                }
                suggestion_labels_float = {
                    seq_id: float(label) for seq_id, label in suggestion_labels.items()
                }
                min_percentile = np.percentile(
                    list(all_labels_float.values()), min_max_percentile
                )
                under_percentile = [
                    sugg_id
                    for sugg_id, sugg_label in suggestion_labels_float.items()
                    if sugg_label <= min_percentile
                ]
                assert len(under_percentile) == len(
                    set(under_percentile)
                ), f"Found duplicates: {under_percentile}"
                return under_percentile
            case ActiveLearningOptimizationMode.VALUE:
                target_delta = self.al_simulation_config.hit_target_delta
                target_value = self.al_campaign_config.target_value
                suggestion_labels_float = {
                    seq_id: float(label) for seq_id, label in suggestion_labels.items()
                }
                within_delta = [
                    sugg_id
                    for sugg_id, sugg_label in suggestion_labels_float.items()
                    if abs(sugg_label - target_value) <= target_delta
                ]
                assert len(within_delta) == len(
                    set(within_delta)
                ), f"Found duplicates: {within_delta}"
                return within_delta
            case ActiveLearningOptimizationMode.INTERVAL:
                target_lb, target_ub = (
                    self.al_campaign_config.target_lb,
                    self.al_campaign_config.target_ub,
                )
                suggestion_labels_float = {
                    seq_id: float(label) for seq_id, label in suggestion_labels.items()
                }
                within_interval = [
                    sugg_id
                    for sugg_id, sugg_label in suggestion_labels_float.items()
                    if target_lb <= sugg_label <= target_ub
                ]
                assert len(within_interval) == len(
                    set(within_interval)
                ), f"Found duplicates: {within_interval}"
                return within_interval
            case ActiveLearningOptimizationMode.DISCRETE:
                target_labels = self.al_campaign_config.discrete_targets
                correct = [
                    sugg_id
                    for sugg_id, sugg_label in suggestion_labels.items()
                    if sugg_label in target_labels
                ]
                assert len(correct) == len(set(correct)), f"Found duplicates: {correct}"
                return correct

    def _check_stopping_criteria(
        self,
        n_total_suggestions: int,
        n_total_hits: int,
        n_consecutive_failures: int,
    ) -> Tuple[bool, List[str]]:
        stopping_config = self.al_simulation_config.stopping_config
        max_labels_exceeded = (
            n_total_suggestions >= stopping_config.max_labels_budget
            if stopping_config.max_labels_budget is not None
            else False
        )
        n_hits_reached = (
            n_total_hits >= stopping_config.n_hits
            if stopping_config.n_hits is not None
            else False
        )
        consecutive_failures_exceeded = (
            n_consecutive_failures >= stopping_config.max_consecutive_failures
            if stopping_config.max_consecutive_failures is not None
            else False
        )
        if max_labels_exceeded or n_hits_reached or consecutive_failures_exceeded:
            mle_message = (
                f"Max labels budget ({stopping_config.max_labels_budget}) exceeded!"
                if max_labels_exceeded
                else None
            )
            n_hits_message = (
                f"Number of hits ({stopping_config.n_hits}) accomplished!"
                if n_hits_reached
                else None
            )
            cfe_message = (
                f"Consecutive failures ({stopping_config.max_consecutive_failures}) exceeded!"
                if consecutive_failures_exceeded
                else None
            )
            return True, [
                m for m in [mle_message, n_hits_message, cfe_message] if m is not None
            ]
        else:
            return False, []

    def _update_classification_metrics(
        self,
        al_iteration_result: ActiveLearningIterationResult,
    ):
        all_preds_vs_actual = {
            data_point.entity_id: (
                str(data_point.prediction).lower(),
                str(self.all_labels_dict[data_point.entity_id]).lower(),
            )
            for data_point in al_iteration_result.results
        }
        suggestion_preds_vs_actual = {
            entity_id: p_v_a
            for entity_id, p_v_a in all_preds_vs_actual.items()
            if entity_id in set(al_iteration_result.suggestions)
        }
        all_labels_list = list(self.all_discrete_labels_set or [])

        accuracy_metric = torchmetrics.Accuracy(
            task="multiclass", num_classes=len(all_labels_list)
        )
        metrics_calculator = SimpleTorchMetricsCalculator(
            device=torch.device("cpu"), name="accuracy", torch_metric=accuracy_metric
        )
        # Calculate accuracy for all predictions
        all_preds_dict = {
            entity_id: torch.tensor(all_labels_list.index(p[0]))
            for entity_id, p in all_preds_vs_actual.items()
        }

        all_actuals_dict = {
            entity_id: torch.tensor(all_labels_list.index(p[1]))
            for entity_id, p in all_preds_vs_actual.items()
        }
        seq_ids = list(all_preds_dict.keys())

        bootstrapped_metrics_all = Bootstrapper._do_bootstrapping(
            iterations=30,
            sample_size=-1,
            confidence_level=0.05,
            seq_ids=seq_ids,
            all_predictions_dict=all_preds_dict,
            all_targets_dict=all_actuals_dict,
            metrics_calculator=metrics_calculator,
        )
        metrics_calculator.reset()

        # Calculate accuracy for suggestions only
        sugg_preds_dict = {
            entity_id: torch.tensor(all_labels_list.index(p[0]))
            for entity_id, p in suggestion_preds_vs_actual.items()
        }

        sugg_actuals_dict = {
            entity_id: torch.tensor(all_labels_list.index(p[1]))
            for entity_id, p in suggestion_preds_vs_actual.items()
        }
        seq_ids = list(sugg_preds_dict.keys())

        bootstrapped_metrics_suggs = Bootstrapper._do_bootstrapping(
            iterations=30,
            sample_size=-1,
            confidence_level=0.05,
            seq_ids=seq_ids,
            all_predictions_dict=sugg_preds_dict,
            all_targets_dict=sugg_actuals_dict,
            metrics_calculator=metrics_calculator,
        )

        self.al_simulation_result.iteration_metrics_total.extend(
            bootstrapped_metrics_all
        )
        self.al_simulation_result.iteration_metrics_suggestions.extend(
            bootstrapped_metrics_suggs
        )

    def _update_regression_metrics(
        self, al_iteration_result: ActiveLearningIterationResult
    ):
        all_preds_vs_actual = {
            data_point.entity_id: (
                float(data_point.prediction),
                float(self.all_labels_dict[data_point.entity_id]),
            )
            for data_point in al_iteration_result.results
        }
        suggestion_preds_vs_actual = {
            entity_id: p_v_a
            for entity_id, p_v_a in all_preds_vs_actual.items()
            if entity_id in set(al_iteration_result.suggestions)
        }

        mae_metric = torchmetrics.MeanAbsoluteError()
        metrics_calculator = SimpleTorchMetricsCalculator(
            device=torch.device("cpu"), name="mae", torch_metric=mae_metric
        )

        # Calculate MAE for all predictions
        all_preds_dict = {
            entity_id: torch.tensor(p[0])
            for entity_id, p in all_preds_vs_actual.items()
        }
        all_actuals_dict = {
            entity_id: torch.tensor(p[1])
            for entity_id, p in all_preds_vs_actual.items()
        }
        seq_ids = list(all_preds_dict.keys())

        bootstrapped_metrics_all = Bootstrapper._do_bootstrapping(
            iterations=30,
            sample_size=-1,
            confidence_level=0.05,
            seq_ids=seq_ids,
            all_predictions_dict=all_preds_dict,
            all_targets_dict=all_actuals_dict,
            metrics_calculator=metrics_calculator,
        )
        metrics_calculator.reset()

        # Calculate MAE for suggestions only
        sugg_preds_dict = {
            entity_id: torch.tensor(p[0])
            for entity_id, p in suggestion_preds_vs_actual.items()
        }
        sugg_actuals_dict = {
            entity_id: torch.tensor(p[1])
            for entity_id, p in suggestion_preds_vs_actual.items()
        }
        sugg_seq_ids = list(sugg_preds_dict.keys())

        bootstrapped_metrics_suggs = Bootstrapper._do_bootstrapping(
            iterations=30,
            sample_size=-1,
            confidence_level=0.05,
            seq_ids=sugg_seq_ids,
            all_predictions_dict=sugg_preds_dict,
            all_targets_dict=sugg_actuals_dict,
            metrics_calculator=metrics_calculator,
        )

        self.al_simulation_result.iteration_metrics_total.extend(
            bootstrapped_metrics_all
        )
        self.al_simulation_result.iteration_metrics_suggestions.extend(
            bootstrapped_metrics_suggs
        )

        for target, preds_vs_actual in (
            ("candidates", all_preds_vs_actual),
            ("picked", suggestion_preds_vs_actual),
        ):
            evaluation = evaluate(
                target=target,
                iteration=al_iteration_result.iteration,
                predictions=[p for p, _ in preds_vs_actual.values()],
                labels=[a for _, a in preds_vs_actual.values()],
                ranking=False,
            )
            if evaluation is not None:
                self.al_simulation_result.evaluations.append(evaluation)

    def _update_metrics(
        self,
        iteration_hits: List[str],
        n_consecutive_failures: int,
        al_iteration_result: ActiveLearningIterationResult,
    ):
        self.al_simulation_result.iteration_hits.append(iteration_hits)
        self.al_simulation_result.iteration_consecutive_failures.append(
            n_consecutive_failures
        )

        if (
            self.al_campaign_config.optimization_mode
            == ActiveLearningOptimizationMode.DISCRETE
        ):
            self._update_classification_metrics(al_iteration_result)
        else:
            self._update_regression_metrics(al_iteration_result)

    def _run_simulation(self, update_dto_callback: Callable):
        # Set seed for simulation reproducibility
        seed_all(self.al_campaign_config.seed)

        current_data_with_masking, n_start_data = self._get_start_data()
        n_total_suggestions = 0
        n_total_hits = 0
        n_consecutive_failures = 0
        coefficient = 0.5
        n_sim_data_total = len(self.al_simulation_config.simulation_data)
        n_max_iterations = self.al_simulation_config.stopping_config.n_max_iterations
        for iteration_idx in range(n_max_iterations):
            iteration = iteration_idx + 1
            if n_total_suggestions + n_start_data >= n_sim_data_total:
                # No new data left
                logger.info(
                    f"AL - Simulation has no new data left to label after {iteration} iterations!"
                )
                self.al_simulation_result.stop_reasons = ["No new data left to label!"]
                return TaskDTO(
                    status=TaskStatus.FINISHED,
                    al_simulation_result=self.al_simulation_result,
                )

            # Limit number of suggestions per iteration to budget if applicable
            stopping_config = self.al_simulation_config.stopping_config
            n_to_suggest = self.al_simulation_config.n_suggestions_per_iteration
            if stopping_config.max_labels_budget is not None:
                n_to_suggest = min(
                    stopping_config.max_labels_budget - n_total_suggestions,
                    n_to_suggest,
                )

            # Run iteration
            al_iteration_result = self._canonicalize_iteration_result(
                self._run_single_iteration(
                    iteration_number=iteration,
                    n_to_suggest=n_to_suggest,
                    coefficient=coefficient,
                    current_training_data=current_data_with_masking,
                    update_dto_callback=update_dto_callback,
                ),
                update_dto_callback,
            )

            # Update iteration metrics
            iteration_suggestions = set(al_iteration_result.suggestions)
            n_total_suggestions += len(iteration_suggestions)
            iteration_hits = self._calculate_hits(iteration_suggestions)
            n_iteration_hits = len(iteration_hits)
            logger.info(
                f"Hits (target successes) for iteration {iteration}: {n_iteration_hits}"
            )
            n_total_hits += n_iteration_hits
            n_consecutive_failures = (
                0 if n_iteration_hits > 0 else n_consecutive_failures + 1
            )
            coefficient = self._compute_next_coefficient(coefficient, n_iteration_hits)
            logger.info(f"Coefficient for iteration {iteration + 1}: {coefficient}")
            self._update_metrics(
                iteration_hits=iteration_hits,
                n_consecutive_failures=n_consecutive_failures,
                al_iteration_result=al_iteration_result,
            )

            # Check stopping criteria
            should_stop, stop_reasons = self._check_stopping_criteria(
                n_total_suggestions=n_total_suggestions,
                n_total_hits=n_total_hits,
                n_consecutive_failures=n_consecutive_failures,
            )
            if should_stop:
                logger.info(f"AL - Simulation stopped after {iteration} iterations!")
                self.al_simulation_result.stop_reasons = stop_reasons
                return TaskDTO(
                    status=TaskStatus.FINISHED,
                    al_simulation_result=self.al_simulation_result,
                )

            # Next iteration with updated training data
            current_data_with_masking = [
                data_point.copy_with_label(
                    label=self.all_labels_dict[data_point.seq_id],
                    set_name="train",
                )
                if data_point.seq_id in iteration_suggestions
                else data_point
                for data_point in current_data_with_masking
            ]

        # Max iterations exceeded without any other stopping criterion
        logger.info("AL - Simulation max iterations exceeded without stopping!")
        self.al_simulation_result.stop_reasons = [
            f"Maximum number of iterations ({n_max_iterations}) "
            f"exceeded without meeting any other stopping criterion!"
        ]
        return TaskDTO(
            status=TaskStatus.FINISHED, al_simulation_result=self.al_simulation_result
        )


class ActiveLearningScreeningSimulationTask(ActiveLearningSimulationTask):
    def _run_single_iteration(
        self,
        iteration_number: int,
        n_to_suggest: int,
        coefficient: float,
        current_training_data: List[SequenceData],
        update_dto_callback: Callable,
    ) -> ActiveLearningIterationResult:
        al_iteration_config = ActiveLearningScreeningIterationConfig(
            iteration=iteration_number,
            iteration_data=current_training_data,
            coefficient=coefficient,
            n_suggestions=n_to_suggest,
        )
        return self._run_iteration_task(
            ActiveLearningScreeningIterationTask(
                al_campaign_config=self.al_campaign_config,
                al_iteration_config=al_iteration_config,
                embeddings=self._embeddings,
                all_labels_in_data=self.all_discrete_labels_set,
            ),
            update_dto_callback,
        )

    def run_task(self, update_dto_callback: Callable) -> TaskDTO:
        # Embed all simulation data
        simulation_data = self.al_simulation_config.simulation_data
        embedder_name = self.al_campaign_config.embedder_name
        error_dto, embeddings = self._pre_embed_with_db(
            embedder_name=embedder_name,
            sequence_input=simulation_data,
            reduced=True,
            update_dto_callback=update_dto_callback,
            seed=self.al_campaign_config.seed,
        )
        if error_dto:
            return error_dto
        assert (
            embeddings is not None
        ), "embeddings is None after pre-embedding before active learning iteration!"
        self._embeddings = embeddings

        return self._run_simulation(update_dto_callback)


class ActiveLearningEngineeringSimulationTask(ActiveLearningSimulationTask):
    """Simulates an engineering campaign over a labelled landscape.

    Each iteration scores a fresh sample of unlabelled landscape variants through the
    engineering pipeline, so its features (e.g. delta embeddings) apply, and every
    suggestion has a label to reveal.
    """

    def __init__(
        self,
        al_campaign_config: ActiveLearningEngineeringCampaignConfig,
        al_simulation_config: ActiveLearningEngineeringSimulationConfig,
    ):
        super().__init__(al_campaign_config, al_simulation_config)
        # Suggestions come back as variant descriptors, matched to the landscape by sequence
        self.seq_id_by_sequence: Dict[str, str] = {
            data_point.seq: data_point.seq_id
            for data_point in al_simulation_config.simulation_data
        }
        self.candidate_pool: List[str] = list(self.seq_id_by_sequence)

        self._higher_is_better = (
            al_campaign_config.optimization_mode
            == ActiveLearningOptimizationMode.MAXIMIZE
        )
        self._iteration = 0
        # Landscape labels and embeddings, row-aligned, once embedded
        self._landscape: Optional[Tuple[List[str], np.ndarray, torch.Tensor]] = None
        # Result and files of the last trained model
        self._latest_model: Optional[Tuple[BiotrainerModelResult, Dict[str, bytes]]] = (
            None
        )
        self._final_validation: Optional[ActiveLearningEvaluationResult] = None

    def _training_hook(self) -> Optional[Callable]:
        """Hook handing each trained round model over to this task, None if none is needed."""
        config = self.al_simulation_config
        wants_model = (
            config.validation_evaluation != ActiveLearningEvaluationSchedule.NONE
            or config.landscape_evaluation != ActiveLearningEvaluationSchedule.NONE
            or config.keep_final_model
        )
        has_model = self.al_campaign_config.model_type != ActiveLearningModelType.RANDOM
        return self._after_training if wants_model and has_model else None

    def _after_training(
        self, result: BiotrainerModelResult, input_data: List[SequenceData]
    ) -> None:
        """Evaluate the round's model as configured and keep its files, while they exist."""
        config = self.al_simulation_config
        seen_ids = {
            data_point.seq_id
            for data_point in input_data
            if data_point.get_set() in ("train", "val")
        }
        campaign = self.al_campaign_config
        files = ModelBundle.collect_files(
            result,
            {
                "embedder_name": campaign.embedder_name,
                "model_type": campaign.model_type.value,
                "use_delta_embeddings": campaign.use_delta_embeddings,
                "wildtype_sequence": campaign.wildtype_sequence,
                "seed": campaign.seed,
                "iteration": self._iteration,
                "train_ids": sorted(seen_ids),
            },
        )
        self._latest_model = (result, files)

        if (
            config.validation_evaluation == ActiveLearningEvaluationSchedule.NONE
            and config.landscape_evaluation
            != ActiveLearningEvaluationSchedule.EVERY_ROUND
        ):
            return
        with tempfile.TemporaryDirectory() as bundle_dir:
            ModelBundle.write_files(files, Path(bundle_dir))
            bundle = ModelBundle.load(Path(bundle_dir))
            self._evaluate_validation(bundle, input_data)
            if (
                config.landscape_evaluation
                == ActiveLearningEvaluationSchedule.EVERY_ROUND
            ):
                self._evaluate_landscape(bundle, seen_ids, self._iteration)

    def _evaluate_validation(
        self, bundle: ModelBundle, input_data: List[SequenceData]
    ) -> None:
        schedule = self.al_simulation_config.validation_evaluation
        if schedule == ActiveLearningEvaluationSchedule.NONE:
            return
        validation = [
            data_point for data_point in input_data if data_point.get_set() == "val"
        ]
        if not validation:
            return
        evaluation = evaluate(
            target="validation",
            iteration=self._iteration,
            predictions=bundle.predict(
                torch.stack(
                    [torch.as_tensor(data_point.embedding) for data_point in validation]
                )
            ),
            labels=[float(data_point.get_target()) for data_point in validation],
            ranking=True,
            higher_is_better=self._higher_is_better,
        )
        if schedule == ActiveLearningEvaluationSchedule.EVERY_ROUND:
            self.al_simulation_result.evaluations.append(evaluation)
        else:
            self._final_validation = evaluation

    def _evaluate_landscape(
        self, bundle: ModelBundle, seen_ids: Set[str], iteration: int
    ) -> None:
        """Evaluate on the landscape variants the model has not seen."""
        ids, labels, embeddings = self._landscape
        unseen = np.array([seq_id not in seen_ids for seq_id in ids])
        # Predicting the few seen variants too is cheaper than copying the embeddings
        evaluation = evaluate(
            target="landscape",
            iteration=iteration,
            predictions=bundle.predict(embeddings)[unseen],
            labels=labels[unseen],
            ranking=True,
            higher_is_better=self._higher_is_better,
        )
        if evaluation is not None:
            self.al_simulation_result.evaluations.append(evaluation)

    def _load_landscape(self, update_dto_callback: Callable) -> None:
        """Embed the whole landscape, as the rounds' models are given them."""
        campaign = self.al_campaign_config

        def embed(sequences: List[SequenceData]):
            return self._pre_embed_with_db(
                embedder_name=campaign.embedder_name,
                sequence_input=sequences,
                reduced=True,
                update_dto_callback=update_dto_callback,
                custom_tokenizer_config=None,
                seed=campaign.seed,
            )

        if campaign.use_delta_embeddings:
            embed = with_delta_embeddings(embed, campaign.wildtype_sequence)

        landscape = self.al_simulation_config.simulation_data
        embeddings: Optional[torch.Tensor] = None
        # Chunked, as the embedded data points hold their own copies of the embeddings
        for start in range(0, len(landscape), LANDSCAPE_EMBEDDING_CHUNK_SIZE):
            chunk = landscape[start : start + LANDSCAPE_EMBEDDING_CHUNK_SIZE]
            error_dto, embedded = embed(chunk)
            if error_dto:
                raise Exception(f"Could not embed the landscape: {error_dto.error}")
            embedding_by_hash = {
                data_point.get_hash(): data_point.embedding for data_point in embedded
            }
            if embeddings is None:
                first_embedding = next(iter(embedding_by_hash.values()))
                embeddings = torch.empty(
                    len(landscape), len(first_embedding), dtype=torch.float32
                )
            for offset, data_point in enumerate(chunk):
                embeddings[start + offset] = embedding_by_hash[data_point.get_hash()]

        self._landscape = (
            [data_point.seq_id for data_point in landscape],
            np.array([float(self.all_labels_dict[d.seq_id]) for d in landscape]),
            embeddings,
        )

    def _finalize(self, update_dto_callback: Callable) -> None:
        """Evaluate and keep the last round's model, as far as it is not done each round."""
        config = self.al_simulation_config
        if self._latest_model is None:
            return
        result, files = self._latest_model

        if self._final_validation is not None:
            self.al_simulation_result.evaluations.append(self._final_validation)
        if config.landscape_evaluation == ActiveLearningEvaluationSchedule.FINAL:
            self._load_landscape(update_dto_callback)
            with tempfile.TemporaryDirectory() as bundle_dir:
                ModelBundle.write_files(files, Path(bundle_dir))
                bundle = ModelBundle.load(Path(bundle_dir))
                self._evaluate_landscape(
                    bundle,
                    set(bundle.metadata["train_ids"]),
                    bundle.metadata["iteration"],
                )
        self._landscape = None

        if config.keep_final_model:
            self.al_simulation_result.final_model = BiocentralModelResult(
                model_result=result.model_copy(update={"predictions": []}),
                logging_file="",
                # Base64 text, as the model endpoints return checkpoints: JSON cannot carry bytes
                checkpoints=[
                    BiotrainerCheckpoint(
                        name=name, checkpoint=base64.b64encode(content)
                    )
                    for name, content in files.items()
                ],
            )

    def _run_single_iteration(
        self,
        iteration_number: int,
        n_to_suggest: int,
        coefficient: float,
        current_training_data: List[SequenceData],
        update_dto_callback: Callable,
    ) -> ActiveLearningIterationResult:
        self._iteration = iteration_number
        training_data = [
            data_point
            for data_point in current_training_data
            if data_point.get_set() == "train"
        ]
        al_iteration_config = ActiveLearningEngineeringIterationConfig(
            iteration=iteration_number,
            base_sequences=self._base_sequences(training_data),
            training_data=training_data,
            coefficient=coefficient,
            n_suggestions=n_to_suggest,
            n_mutations=self.al_simulation_config.n_candidates_per_iteration,
            n_substitutions=self.al_simulation_config.n_substitutions,
            generate_candidates=self.al_simulation_config.generate_candidates,
        )
        return self._run_iteration_task(
            ActiveLearningEngineeringIterationTask(
                al_campaign_config=self.al_campaign_config,
                al_iteration_config=al_iteration_config,
                candidate_pool=self.candidate_pool,
                after_training=self._training_hook(),
            ),
            update_dto_callback,
        )

    def _base_sequences(self, training_data: List[SequenceData]) -> List[str]:
        """The wildtype plus everything measured so far, for the generator to mutate.

        Generating from the measured variants is what lets a campaign reach the
        multi-substitution region, where most of a combinatorial landscape lives. The
        wildtype is added explicitly rather than relied on to be among them: a landscape
        need not contain its own wildtype row, and without it the generator could only
        ever propose substitutions at positions it had already measured.
        """
        wildtype_sequence = self.al_campaign_config.wildtype_sequence
        measured = [data_point.seq for data_point in training_data]
        return list(dict.fromkeys([wildtype_sequence] + measured))

    def _seq_id(self, entity_id: str) -> str:
        sequence = Variant.parse(entity_id).get_mutant_sequence(
            self.al_campaign_config.wildtype_sequence
        )
        if sequence not in self.seq_id_by_sequence:
            raise ValueError(
                f"Suggested variant {entity_id} is not in simulation_data!"
            )
        return self.seq_id_by_sequence[sequence]

    def _canonicalize_iteration_result(
        self,
        al_iteration_result: ActiveLearningIterationResult,
        update_dto_callback: Callable,
    ) -> ActiveLearningIterationResult:
        canonical = al_iteration_result.model_copy(
            update={
                "results": [
                    result.model_copy(
                        update={"entity_id": self._seq_id(result.entity_id)}
                    )
                    for result in al_iteration_result.results
                ],
                "suggestions": [
                    self._seq_id(entity_id)
                    for entity_id in al_iteration_result.suggestions
                ],
            }
        )
        # Clients assemble iteration_results from these updates, keyed by iteration, so
        # this replaces the one the iteration subtask reported with descriptor ids
        update_dto_callback(
            TaskDTO(status=TaskStatus.RUNNING, al_iteration_result=canonical)
        )
        return canonical

    def run_task(self, update_dto_callback: Callable) -> TaskDTO:
        # No pre-embedding of the candidates: each iteration embeds its own via the database
        if (
            self.al_simulation_config.landscape_evaluation
            == ActiveLearningEvaluationSchedule.EVERY_ROUND
            and self._training_hook() is not None
        ):
            self._load_landscape(update_dto_callback)
        self._run_simulation(update_dto_callback)
        self._finalize(update_dto_callback)
        return TaskDTO(
            status=TaskStatus.FINISHED, al_simulation_result=self.al_simulation_result
        )
