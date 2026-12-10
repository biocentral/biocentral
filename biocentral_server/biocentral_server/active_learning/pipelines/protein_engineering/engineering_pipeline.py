from junban import Pipeline
from typing import Callable, List, Optional, Set, Tuple

from ..al_shared import (
    AcquisitionStep,
    BatchSelectionStep,
    TrainModelStep,
    InferenceStep,
    ALContext,
)
from .steps import EmbeddingStep, MutationGenerationStep
from .engineering_pipeline_context import EngineeringPipelineContext
from ...al_config import (
    ActiveLearningEngineeringCampaignConfig,
    ActiveLearningEngineeringIterationConfig,
)
from ....utils import get_logger
from ....server_management import (
    ActiveLearningIterationResult,
    BiocentralModelResult,
)


def al_engineering_pipeline(
    al_campaign_config: ActiveLearningEngineeringCampaignConfig,
    al_iteration_config: ActiveLearningEngineeringIterationConfig,
    embedding_subtask_wrapper: Callable,
    biotrainer_subtask_wrapper: Callable,
    candidate_pool: Optional[List[str]] = None,
) -> Tuple[
    ActiveLearningIterationResult, Optional[BiocentralModelResult], Optional[Set[str]]
]:
    """Run an iteration, returning its result, the model it trained and the ids of the
    variants that model was validated on, if any."""
    pipeline_context = EngineeringPipelineContext(
        al_optimization_mode=al_campaign_config.optimization_mode,
        al_model_type=al_campaign_config.model_type,
        embedder_name=al_campaign_config.embedder_name,
        al_training_data=al_iteration_config.training_data,
        base_sequences=al_iteration_config.base_sequences
        or [al_campaign_config.wildtype_sequence],
        wildtype_sequence=al_campaign_config.wildtype_sequence,
        embedding_subtask_wrapper=embedding_subtask_wrapper,
        biotrainer_subtask_wrapper=biotrainer_subtask_wrapper,
        iteration=al_iteration_config.iteration,
        coefficient=al_iteration_config.coefficient,
        n_suggestions=al_iteration_config.n_suggestions,
        seed=al_campaign_config.seed,
        n_mutations=al_iteration_config.n_mutations,
        n_substitutions=al_iteration_config.n_substitutions,
        generate_candidates=al_iteration_config.generate_candidates,
        allowed_substitutions=al_campaign_config.allowed_substitutions,
        candidate_pool=candidate_pool,
        all_labels_in_data=None,
    )
    steps = [
        MutationGenerationStep(),
        EmbeddingStep(),
        TrainModelStep(),
        InferenceStep(),
        AcquisitionStep(),
        BatchSelectionStep(),
    ]
    pipeline: Pipeline[ALContext] = Pipeline(
        steps=steps, name="AL Engineering Pipeline", logger=get_logger(__name__)
    )
    final_context = pipeline.execute(pipeline_context)
    return (
        final_context.collect_iteration_result(),
        final_context.biocentral_model,
        final_context.validation_ids,
    )
