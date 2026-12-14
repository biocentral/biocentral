"""How an engineering iteration obtains the candidates it scores."""

from __future__ import annotations

import random
from abc import ABC, abstractmethod
from typing import (
    TYPE_CHECKING,
    Annotated,
    Dict,
    List,
    Literal,
    Optional,
    Sequence,
    Set,
    Union,
)

import numpy as np
from biotrainer_core.data_classes import Mutation
from biotrainer_core.utils.constants import STANDARD_AAS
from pydantic import BaseModel, ConfigDict, Field, model_validator
from scipy import stats

from ..utils import get_logger

if TYPE_CHECKING:
    from .pipelines.protein_engineering.engineering_pipeline_context import (
        EngineeringPipelineContext,
    )

logger = get_logger(__name__)

MAX_DRAWS = 1_000_000  # rule-of-thumb


class SubstitutionDepthBase(BaseModel, ABC):
    """Distribution of Hamming distance of generated variants to parents."""

    model_config = ConfigDict(extra="forbid")

    @abstractmethod
    def weights(self) -> Dict[int, float]:
        """Relative probability of each depth that can be drawn."""


class FixedDepth(SubstitutionDepthBase):
    """Every candidate has the same number of substitutions."""

    method: Literal["fixed"] = "fixed"
    depth: int = Field(default=1, ge=1, description="Substitutions per candidate")

    def weights(self) -> Dict[int, float]:
        return {self.depth: 1.0}


class UniformDepth(SubstitutionDepthBase):
    """Every depth from min_depth to max_depth is equally likely."""

    method: Literal["uniform"] = "uniform"
    min_depth: int = Field(default=1, ge=1)
    max_depth: int = Field(ge=1)

    @model_validator(mode="after")
    def validate_depths(self):
        if self.max_depth < self.min_depth:
            raise ValueError("max_depth must be at least min_depth!")
        return self

    def weights(self) -> Dict[int, float]:
        depths = np.arange(self.min_depth, self.max_depth + 1)
        pmf = stats.randint(self.min_depth, self.max_depth + 1).pmf(depths)
        return dict(zip(depths.tolist(), pmf.tolist()))


class PoissonDepth(SubstitutionDepthBase):
    """Depths follow a Poisson distribution, truncated to 1..max_depth."""

    method: Literal["poisson"] = "poisson"
    mean: float = Field(gt=0.0, description="Mean of the untruncated distribution")
    max_depth: int = Field(ge=1)

    def weights(self) -> Dict[int, float]:
        depths = np.arange(1, self.max_depth + 1)
        return dict(zip(depths.tolist(), stats.poisson(self.mean).pmf(depths).tolist()))


SubstitutionDepth = Annotated[
    Union[FixedDepth, UniformDepth, PoissonDepth], Field(discriminator="method")
]


def _design_space(
    wildtype_sequence: str, allowed_substitutions: Optional[List[Mutation]]
) -> Dict[int, List[str]]:
    """Residues each position may take, keyed by 0-based index.

    Notes:
        Defaults to all standard amino acids for each position.

        Includes wildtype residue at each position.
    """
    if allowed_substitutions is None:
        return {index: sorted(STANDARD_AAS) for index in range(len(wildtype_sequence))}

    alphabets: Dict[int, Set[str]] = {}
    for mutation in allowed_substitutions:
        index = mutation.get_pos()
        alphabets.setdefault(index, {wildtype_sequence[index]}).add(mutation.mt)
    return {index: sorted(alphabets[index]) for index in sorted(alphabets)}


def _num_reachable_sequences(
    num_alternatives: Sequence[int], depths: Sequence[int]
) -> int:
    """Counts how many unique sequences are reachable from a base sequence at the given depths.

    Args:
        num_alternatives: Number of alternative residues allowed for each position.
        depths: Numbers of positions to mutate.
    """
    max_depth = max(depths, default=0)
    counts = [0] * (max_depth + 1)
    counts[0] = 1
    for alternative_count in num_alternatives:
        for degree in range(min(max_depth, len(num_alternatives)), 0, -1):
            counts[degree] += counts[degree - 1] * alternative_count
    return sum(counts[depth] for depth in depths)


class MutationGenerationStrategyBase(BaseModel, ABC):
    """How a round picks the candidates that the surrogate model scores."""

    model_config = ConfigDict(extra="forbid")

    @abstractmethod
    def generate(
        self,
        context: EngineeringPipelineContext,
        excluded: Set[str],
        rng: random.Random,
    ) -> List[str]:
        """Up to context.n_mutations distinct candidates, none of them in excluded."""


class DrawFromPool(MutationGenerationStrategyBase):
    """Randomly draws candidates from the candidate pool."""

    method: Literal["draw_from_pool"] = "draw_from_pool"

    # TODO: Move candidate sampling to biotrainer.bioengineer
    def generate(
        self,
        context: EngineeringPipelineContext,
        excluded: Set[str],
        rng: random.Random,
    ) -> List[str]:
        """Randomly samples up to `context.n_mutations` distinct pool members not in `excluded`.

        Notes:
            Sequences are ordered by draw.
        """
        pool = context.candidate_pool
        assert pool is not None, "Drawing from a pool needs a candidate pool!"
        n_candidates = context.n_mutations
        # Draw indices rather than iterate a set, so seeded runs agree across workers
        sampled: Dict[str, None] = {}
        # While the excluded and the candidates still to draw are at most half the pool, each
        # draw is accepted with probability above 1/2, so rejection takes under 2 draws per candidate
        if 2 * (n_candidates + len(excluded)) <= len(pool):
            for _ in range(MAX_DRAWS):
                sequence = pool[rng.randrange(len(pool))]
                if sequence not in excluded:
                    sampled[sequence] = None
                    if len(sampled) == n_candidates:
                        return list(sampled)
        # Too few drawable members, or a pool of duplicates ran out of draws
        drawable = [
            sequence for sequence in dict.fromkeys(pool) if sequence not in excluded
        ]
        return rng.sample(drawable, min(n_candidates, len(drawable)))


class _RandomSubstitutionStrategy(MutationGenerationStrategyBase):
    """Generates candidates by substituting residues in base sequences, within the design
    space and, if there is a candidate pool, restricted to the sequences it holds."""

    substitution_depth: SubstitutionDepth = Field(
        default_factory=FixedDepth,
        description="Distribution of the substitutions each candidate carries against its base",
    )

    @abstractmethod
    def base_sequences(self, context: EngineeringPipelineContext) -> List[str]:
        """The sequences to mutate."""

    def generate(
        self,
        context: EngineeringPipelineContext,
        excluded: Set[str],
        rng: random.Random,
    ) -> List[str]:
        """Randomly draws up to `context.n_mutations` distinct candidates by substituting
        residues in the base sequences, each picked uniformly per draw.

        Notes:
            Returns fewer if the bases allow fewer valid sequences or `MAX_DRAWS` is
            reached first. Depths beyond the number of positions are ignored.

            Sequences are ordered by draw.
        """
        # Repeated bases would weight their own neighbourhoods more heavily
        base_sequences = list(dict.fromkeys(self.base_sequences(context)))
        assert len(base_sequences) > 0, "No base sequences provided!"
        design_space = _design_space(
            context.wildtype_sequence, context.allowed_substitutions
        )
        pool = (
            set(context.candidate_pool) if context.candidate_pool is not None else None
        )
        positions = sorted(design_space)
        depth_weights = self.substitution_depth.weights()
        depths = [
            depth
            for depth, weight in depth_weights.items()
            if weight > 0 and depth <= len(positions)
        ]
        weights = [depth_weights[depth] for depth in depths]

        reachable = len(base_sequences) * _num_reachable_sequences(
            [len(design_space[index]) - 1 for index in positions], depths
        )
        target = min(context.n_mutations, reachable)
        generated: Dict[str, None] = {}
        for _ in range(MAX_DRAWS):
            if len(generated) == target:
                break
            base = base_sequences[rng.randrange(len(base_sequences))]
            # A single depth draws no random number, so the draws of a fixed depth stay as they were
            depth = depths[0] if len(depths) == 1 else rng.choices(depths, weights)[0]
            candidate = list(base)
            for index in rng.sample(positions, depth):
                choices = [
                    residue for residue in design_space[index] if residue != base[index]
                ]
                if not choices:
                    break
                candidate[index] = rng.choice(choices)
            else:
                sequence = "".join(candidate)
                if sequence in excluded:
                    continue
                if pool is not None and sequence not in pool:
                    continue
                generated[sequence] = None
        candidates = list(generated)
        if len(candidates) < context.n_mutations:
            logger.info(
                f"Iteration {context.iteration}: generated {len(candidates)} of "
                f"{context.n_mutations} candidates requested, limited by the design space "
                f"reachable from {len(base_sequences)} base sequences."
            )
        return candidates


class MutateBaseSequences(_RandomSubstitutionStrategy):
    """Mutates the base sequences of the iteration."""

    method: Literal["mutate_base_sequences"] = "mutate_base_sequences"

    def base_sequences(self, context: EngineeringPipelineContext) -> List[str]:
        return context.base_sequences


class MutateBestMeasured(_RandomSubstitutionStrategy):
    """Mutates the best variants measured so far, ranked by label."""

    method: Literal["mutate_best_measured"] = "mutate_best_measured"
    top_k: Optional[int] = Field(
        default=None,
        ge=1,
        description="Number of best variants to mutate, all if omitted",
    )

    def base_sequences(self, context: EngineeringPipelineContext) -> List[str]:
        # al_config imports this module
        from .al_config import ActiveLearningOptimizationMode

        mode = context.al_optimization_mode
        if mode not in (
            ActiveLearningOptimizationMode.MAXIMIZE,
            ActiveLearningOptimizationMode.MINIMIZE,
        ):
            raise ValueError(
                f"Cannot rank measured variants for the optimization mode {mode}!"
            )
        measured = [data for data in context.al_training_data if data.label is not None]
        # The sort is stable, so ties keep the order of the training data
        measured.sort(
            key=lambda data: float(data.label),
            reverse=mode == ActiveLearningOptimizationMode.MAXIMIZE,
        )
        return [data.seq for data in measured[: self.top_k]]


MutationGenerationStrategy = Annotated[
    Union[DrawFromPool, MutateBaseSequences, MutateBestMeasured],
    Field(discriminator="method"),
]


class ScheduledStrategy(BaseModel):
    """A mutation generation strategy and the first round it applies to."""

    model_config = ConfigDict(extra="forbid")

    from_round: int = Field(ge=1, description="First round the strategy applies to")
    strategy: MutationGenerationStrategy
