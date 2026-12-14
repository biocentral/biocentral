import random

from junban import PipelineStep

from ..engineering_pipeline_context import EngineeringPipelineContext


class MutationGenerationStep(PipelineStep[EngineeringPipelineContext]):
    def _check_entry_assumptions(self, context: EngineeringPipelineContext) -> bool:
        return True

    def _check_exit_assumptions(self, context: EngineeringPipelineContext) -> bool:
        n_mutations = len(context.mutations or [])
        assert n_mutations >= context.n_suggestions, (
            f"Only {n_mutations} candidates for {context.n_suggestions} suggestions, "
            f"the round cannot fill its budget!"
        )
        return True

    def get_start_message(self) -> str:
        return "Generating mutations..."

    def get_end_message(self) -> str:
        return "Mutations generated."

    def _execute(
        self, context: EngineeringPipelineContext
    ) -> EngineeringPipelineContext:
        training_data_sequences = {
            data_point.seq for data_point in context.al_training_data
        }
        # The wildtype cannot be named as a variant of itself
        excluded = training_data_sequences | {context.wildtype_sequence}
        # Every iteration reseeds identically, so mix in the iteration to draw a fresh
        # sample each round instead of replaying the same permutation
        rng = random.Random(random.getrandbits(64) + context.iteration)

        context.mutations = context.mutation_generation_strategy.generate(
            context, excluded, rng
        )
        return context
