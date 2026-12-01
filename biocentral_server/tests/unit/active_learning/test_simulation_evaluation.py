"""Unit tests for the evaluations a simulated engineering campaign makes of its round models.

The models are trained for real on a small linear landscape and handed to the simulation
task as the training hook would hand them over. Only the embedding database, which needs
a running embedder, is replaced.
"""

import base64
import contextlib
import tempfile

import torch
from biotrainer_core.data_classes import SequenceData

from biocentral_server.active_learning.al_config import (
    ActiveLearningEngineeringCampaignConfig,
    ActiveLearningEngineeringSimulationConfig,
    ActiveLearningModelType,
    ActiveLearningOptimizationMode,
    ActiveLearningStoppingConfig,
)
from biocentral_server.active_learning.al_config import (
    ActiveLearningEvaluationSchedule as Schedule,
)
from biocentral_server.active_learning.al_simulation_task import (
    ActiveLearningEngineeringSimulationTask,
)
from biocentral_server.active_learning.model_bundle import ModelBundle
from biocentral_server.server_management import ActiveLearningScreeningSimulationResult
from biotrainer.training import BiotrainerModel

N_VARIANTS = 150
N_TRAIN, N_VAL = 30, 6
WEIGHTS = torch.tensor([1.0, -2.0, 0.5, 3.0, -1.0])
LANDSCAPE_METRICS = {
    "mae",
    "rmse",
    "spearman",
    "ndcg_10",
    "ndcg_96",
    "ndcg_1pct",
    "ndcg_10pct",
}


def _embeddings():
    return torch.randn(
        N_VARIANTS, len(WEIGHTS), generator=torch.Generator().manual_seed(1)
    )


def _landscape():
    labels = _embeddings() @ WEIGHTS
    return [
        SequenceData(
            seq_id=f"v{i}", seq="M" + "A" * (i + 1), label=str(labels[i].item())
        )
        for i in range(N_VARIANTS)
    ]


def _task(model_type=ActiveLearningModelType.GAUSSIAN_PROCESS, **options):
    campaign = ActiveLearningEngineeringCampaignConfig(
        name="sim",
        model_type=model_type,
        optimization_mode=ActiveLearningOptimizationMode.MAXIMIZE,
        embedder_name="one_hot_encoding",
        wildtype_sequence="MAAA",
    )
    simulation = ActiveLearningEngineeringSimulationConfig(
        simulation_data=_landscape(),
        start_ids=["v0", "v1"],
        n_suggestions_per_iteration=1,
        n_candidates_per_iteration=3,
        stopping_config=ActiveLearningStoppingConfig(max_labels_budget=2),
        **options,
    )
    return ActiveLearningEngineeringSimulationTask(campaign, simulation)


def _stub_embedding(task):
    """Serve the landscape's embeddings, reversed and re-identified as a real embedder would."""
    by_hash = {
        row.get_hash(): embedding for row, embedding in zip(_landscape(), _embeddings())
    }
    sizes = []

    def embed(
        embedder_name,
        sequence_input,
        reduced,
        update_dto_callback=None,
        custom_tokenizer_config=None,
        seed=None,
    ):
        sizes.append(len(sequence_input))
        return None, [
            SequenceData(
                seq_id=row.get_hash(), seq=row.seq, embedding=by_hash[row.get_hash()]
            )
            for row in reversed(sequence_input)
        ]

    task._pre_embed_with_db = embed
    return sizes


@contextlib.contextmanager
def _trained():
    """A round's model, with the input data the round trained on and the ids it has seen."""
    embeddings, landscape = _embeddings(), _landscape()

    def row(index, set_name, seq_id=None, labelled=True):
        return SequenceData(
            seq_id=seq_id or landscape[index].seq_id,
            seq=landscape[index].seq,
            embedding=embeddings[index],
            attributes={
                "set": set_name,
                **({"target": landscape[index].label} if labelled else {}),
            },
        )

    train = [row(i, "train") for i in range(2, 2 + N_TRAIN)]
    val = [row(i, "val") for i in range(2 + N_TRAIN, 2 + N_TRAIN + N_VAL)]
    candidates = [
        row(i, "pred", seq_id=f"candidate{i}", labelled=False)
        for i in range(2 + N_TRAIN + N_VAL, 2 + N_TRAIN + N_VAL + 8)
    ]
    dummy = SequenceData(
        seq_id="DummyTestSeq",
        seq="GG",
        embedding=torch.zeros(len(WEIGHTS)),
        attributes={"set": "test", "target": "0"},
    )
    input_data = [*train, *val, dummy, *candidates]
    with tempfile.TemporaryDirectory() as output_dir:
        result = BiotrainerModel().train(
            config={
                "protocol": "sequence_to_value",
                "model_choice": "GP",
                "embedder_name": "one_hot_encoding",
                "num_epochs": 40,
                "patience": 40,
                "seed": 42,
                "output_dir": output_dir,
            },
            input_data=input_data,
            write_to_file=False,
        )
        yield result, input_data, {row.seq_id for row in [*train, *val]}


def _train_round(task, iteration):
    with _trained() as (result, input_data, seen):
        task._iteration = iteration
        task._after_training(result, input_data)
    return result, seen


def _by_target(task):
    grouped = {}
    for evaluation in task.al_simulation_result.evaluations:
        grouped.setdefault(evaluation.target, []).append(evaluation)
    return grouped


class TestConfig:
    def test_no_model_hook_when_nothing_needs_the_model(self):
        assert _task()._training_hook() is None

    def test_a_model_hook_exists_once_something_needs_the_model(self):
        for options in (
            {"validation_evaluation": Schedule.FINAL},
            {"landscape_evaluation": Schedule.EVERY_ROUND},
        ):
            assert _task(**options)._training_hook() is not None

    def test_the_random_baseline_has_no_model_to_evaluate(self):
        task = _task(
            model_type=ActiveLearningModelType.RANDOM,
            validation_evaluation=Schedule.EVERY_ROUND,
            landscape_evaluation=Schedule.EVERY_ROUND,
        )
        assert task._training_hook() is None


class TestEveryRound:
    def test_validation_and_landscape_are_evaluated_for_the_round(self):
        task = _task(
            validation_evaluation=Schedule.EVERY_ROUND,
            landscape_evaluation=Schedule.EVERY_ROUND,
        )
        _stub_embedding(task)
        task._load_landscape(lambda _dto: None)
        _, seen = _train_round(task, iteration=2)

        evaluated = _by_target(task)
        (validation,) = evaluated["validation"]
        assert (validation.iteration, validation.n_evaluated) == (2, N_VAL)

        (landscape,) = evaluated["landscape"]
        assert landscape.iteration == 2
        # Only variants the model has not seen are evaluated
        assert landscape.n_evaluated == N_VARIANTS - len(seen)
        metrics = {metric.name: metric.mean for metric in landscape.metrics}
        assert set(metrics) == LANDSCAPE_METRICS
        # A GP on a linear landscape ranks it well; a bundle conditioned on the wrong
        # data would not, nor would embeddings that do not line up with the labels
        # (the stub returns them reversed)
        assert metrics["spearman"] > 0.9

    def test_each_round_adds_its_own_evaluation(self):
        task = _task(validation_evaluation=Schedule.EVERY_ROUND)
        _train_round(task, iteration=1)
        _train_round(task, iteration=2)
        assert [e.iteration for e in _by_target(task)["validation"]] == [1, 2]


class TestFinal:
    def test_only_the_last_round_is_evaluated(self):
        task = _task(
            validation_evaluation=Schedule.FINAL, landscape_evaluation=Schedule.FINAL
        )
        sizes = _stub_embedding(task)
        _train_round(task, iteration=1)
        _train_round(task, iteration=2)
        assert task.al_simulation_result.evaluations == []
        # The landscape is not embedded until it is needed
        assert sizes == []

        task._finalize(lambda _dto: None)
        evaluated = _by_target(task)
        assert [e.iteration for e in evaluated["validation"]] == [2]
        assert [e.iteration for e in evaluated["landscape"]] == [2]
        assert sum(sizes) == N_VARIANTS
        assert evaluated["landscape"][0].n_evaluated == N_VARIANTS - (N_TRAIN + N_VAL)


class TestFinalModel:
    def _finished_task(self):
        task = _task(keep_final_model=True)
        _train_round(task, iteration=1)
        last, seen = _train_round(task, iteration=2)
        task._finalize(lambda _dto: None)
        return task, last, seen

    def test_last_rounds_model_is_returned_with_the_result(self):
        task, last, _ = self._finished_task()
        final_model = task.al_simulation_result.final_model
        assert (
            final_model.model_result.derived_values.model_hash
            == last.derived_values.model_hash
        )
        # The predictions of the round would dwarf the model itself
        assert final_model.model_result.predictions == []
        assert {checkpoint.name for checkpoint in final_model.checkpoints} >= {
            "hold_out_checkpoint.safetensors",
            "out.json",
            "al_bundle.json",
        }

    def test_the_model_survives_the_wire_and_loads(self, tmp_path):
        task, _, seen = self._finished_task()
        # Server to client: raw bytes cannot be JSON, so they travel as base64 text
        received = ActiveLearningScreeningSimulationResult.model_validate_json(
            task.al_simulation_result.model_dump_json()
        )
        for checkpoint in received.final_model.checkpoints:
            (tmp_path / checkpoint.name).write_bytes(
                base64.b64decode(checkpoint.checkpoint)
            )

        bundle = ModelBundle.load(tmp_path)
        assert bundle.metadata["iteration"] == 2
        assert set(bundle.metadata["train_ids"]) == seen
        assert bundle.metadata["embedder_name"] == "one_hot_encoding"
