from __future__ import annotations

from enum import Enum

from biotrainer_core.data_classes import Mutation, SequenceData
from biotrainer_core.utils.constants import STANDARD_AAS
from pydantic import BaseModel, Field, field_validator, model_validator

from ..server_management.shared_endpoint_models.embedder_base_model import (
    EmbedderModelBase,
)
from .delta_embeddings import DELTA_INCOMPATIBLE_EMBEDDERS


class ActiveLearningModelType(str, Enum):
    GAUSSIAN_PROCESS = "GAUSSIAN_PROCESS"
    FNN_MCD = "FNN_MCD"
    RANDOM = "RANDOM"

    @staticmethod
    def from_string(status: str) -> ActiveLearningModelType:
        return ActiveLearningModelType(status.upper())


class ActiveLearningOptimizationMode(str, Enum):
    INTERVAL = "INTERVAL"
    VALUE = "VALUE"
    MAXIMIZE = "MAXIMIZE"
    MINIMIZE = "MINIMIZE"
    DISCRETE = "DISCRETE"

    @staticmethod
    def from_string(status: str) -> ActiveLearningOptimizationMode:
        return ActiveLearningOptimizationMode(status.upper())


class ActiveLearningScreeningCampaignConfig(EmbedderModelBase):
    """Configuration for an active learning screening campaign"""

    name: str = Field(description="Name of the active learning campaign")
    model_type: ActiveLearningModelType = Field(description="Type of model to use")
    # embedder_name in EmbedderModelBase
    optimization_mode: ActiveLearningOptimizationMode = Field(description="Optimization mode selection")
    seed: int | None = Field(default=42, description="Random seed for reproducibility.")

    """Configuration for continuous optimization"""
    target_lb: float | None = Field(
        default=None,
        description="Lower bound of the target value to optimize (mode: INTERVAL)",
    )
    target_ub: float | None = Field(
        default=None,
        description="Upper bound of the target value to optimize (mode: INTERVAL)",
    )
    target_value: float | None = Field(default=None, description="Target value to optimize (mode: VALUE)")

    @model_validator(mode="after")
    def validate_continuous_config(self):
        if self.optimization_mode != ActiveLearningOptimizationMode.DISCRETE:
            if self.optimization_mode == ActiveLearningOptimizationMode.INTERVAL:
                if self.target_lb is None and self.target_ub is None:
                    raise ValueError("Interval optimization needs target_lb or target_ub")

                # Set defaults
                if self.target_lb is None:
                    self.target_lb = float("-inf")
                if self.target_ub is None:
                    self.target_ub = float("inf")

                if self.target_lb >= self.target_ub:
                    raise ValueError("target_lb must be < target_ub")

            elif self.optimization_mode == ActiveLearningOptimizationMode.VALUE:
                if self.target_value is None:
                    raise ValueError("Value optimization needs target_value")

        return self

    """Configuration for discrete optimization"""
    discrete_targets: list[str] | None = Field(
        default=None, description="List of target labels (must be subset of all labels)"
    )

    @model_validator(mode="after")
    def validate_discrete_config(self):
        if self.optimization_mode == ActiveLearningOptimizationMode.DISCRETE:
            discrete_targets_list = self.discrete_targets or []
            if len(discrete_targets_list) == 0:
                raise ValueError(
                    "discrete_targets must be specified and contain at least one label for discrete optimization!"
                )

            discrete_targets_set = set(discrete_targets_list)
            if len(discrete_targets_set) != len(discrete_targets_list):
                raise ValueError("discrete_targets must not contain duplicate entries!")

        return self


class ActiveLearningScreeningIterationConfig(BaseModel):
    """Configuration for a single iteration of active learning"""

    iteration: int = Field(description="Iteration number")
    iteration_data: list[SequenceData] = Field(
        description="List of sequence training data for this iteration", min_length=2
    )
    coefficient: float = Field(
        description="Exploitation-Exploration coefficient value (must be between 0 and 1, 1 is maximum exploration)",
        ge=0.0,
        le=1.0,
    )
    n_suggestions: int = Field(description="Number of suggestions to propose from this iteration", ge=1)

    @field_validator("iteration_data")
    @classmethod
    def validate_iteration_data(cls, v: list[SequenceData]):
        iteration_ids = [data_point.seq_id for data_point in v]
        if len(iteration_ids) != len(set(iteration_ids)):
            raise ValueError("iteration_data contains duplicate entries!")
        return v


def _check_residues(residues: str) -> str:
    invalid = sorted(set(residues) - set(STANDARD_AAS))
    if invalid:
        raise ValueError(f"Excluded residues must be standard amino acids, got {''.join(invalid)}!")
    return residues


class SubstitutionExclusions(BaseModel):
    """Residues the generator must not introduce, a compact alternative to allowed_substitutions"""

    everywhere: str = Field(
        default="",
        description="Residues excluded at every position, e.g. 'CP'",
    )
    at_positions: dict[int, str] = Field(
        default_factory=dict,
        description="Residues excluded at single one-indexed positions, e.g. {15: 'W'}",
    )

    @field_validator("everywhere")
    @classmethod
    def validate_everywhere(cls, v: str) -> str:
        return _check_residues(v)

    @field_validator("at_positions")
    @classmethod
    def validate_at_positions(cls, v: dict[int, str]) -> dict[int, str]:
        for position, residues in v.items():
            if position < 1:
                raise ValueError(f"Excluded positions are one-indexed, got position {position}!")
            _check_residues(residues)
        return v

    def is_empty(self) -> bool:
        return not self.everywhere and not any(self.at_positions.values())

    def to_allowed_substitutions(self, wildtype_sequence: str) -> list[Mutation] | None:
        """Every substitution not excluded, or None if nothing is excluded.

        The wildtype residue is never a substitution, so excluding it has no effect.
        Positions without any remaining substitution are left out, which freezes them.
        """
        for position in self.at_positions:
            if position > len(wildtype_sequence):
                raise ValueError(
                    f"Excluded position {position} lies outside the wildtype sequence "
                    f"of length {len(wildtype_sequence)}!"
                )
        if self.is_empty():
            return None
        allowed: list[Mutation] = []
        for position, wildtype_residue in enumerate(wildtype_sequence, start=1):
            excluded = set(self.everywhere) | set(self.at_positions.get(position, ""))
            for residue in STANDARD_AAS:
                if residue != wildtype_residue and residue not in excluded:
                    allowed.append(
                        Mutation(
                            wt=wildtype_residue,
                            position=position,
                            mt=residue,
                            one_indexed=True,
                        )
                    )
        return allowed


def _design_space(wildtype_sequence: str, allowed_substitutions: list[Mutation] | None) -> set[tuple[int, str]]:
    """Substitutions as (0-based position, residue), None meaning any substitution"""
    if allowed_substitutions is None:
        return {
            (index, residue)
            for index, wildtype_residue in enumerate(wildtype_sequence)
            for residue in STANDARD_AAS
            if residue != wildtype_residue
        }
    return {(mutation.get_pos(), mutation.mt) for mutation in allowed_substitutions if mutation.mt != mutation.wt}


class ActiveLearningEngineeringCampaignConfig(EmbedderModelBase):
    """Configuration for an active learning engineering campaign"""

    name: str = Field(description="Name of the active learning campaign")
    model_type: ActiveLearningModelType = Field(description="Type of model to use")
    # embedder_name in EmbedderModelBase
    optimization_mode: ActiveLearningOptimizationMode = Field(description="Optimization mode selection")
    seed: int | None = Field(default=42, description="Random seed for reproducibility.")
    wildtype_sequence: str = Field(description="Wildtype sequence to engineer")
    use_delta_embeddings: bool = Field(
        default=False,
        description="Use each sequence's embedding minus the wildtype embedding as model "
        "input (only supported for residue-aware embedders)",
    )
    allowed_substitutions: list[Mutation] | None = Field(
        default=None,
        description="Wildtype-relative substitutions the generator may draw from. None "
        "allows any standard amino acid at any position. "
        "The design space always includes the wildtype residue at every position",
        min_length=1,
    )
    excluded_substitutions: SubstitutionExclusions | None = Field(
        default=None,
        description="Residues the generator must not introduce, converted to "
        "allowed_substitutions. If both are given, they must describe the same design space",
    )

    @model_validator(mode="after")
    def validate_config(self):
        if self.optimization_mode not in [
            ActiveLearningOptimizationMode.MAXIMIZE,
            ActiveLearningOptimizationMode.MINIMIZE,
        ]:
            raise ValueError("Only MAXIMIZE and MINIMIZE are supported for engineering campaigns!")
        if self.use_delta_embeddings and self.embedder_name in DELTA_INCOMPATIBLE_EMBEDDERS:
            raise ValueError(
                f"Delta embeddings need an embedder that encodes the residues, which {self.embedder_name} does not!"
            )
        # A position convention mismatch would otherwise surface as a generator that
        # silently proposes nothing a landscape can score
        for mutation in self.allowed_substitutions or []:
            index = mutation.get_pos()
            if index >= len(self.wildtype_sequence):
                raise ValueError(
                    f"Substitution {mutation.to_string()} lies outside the wildtype sequence "
                    f"of length {len(self.wildtype_sequence)}!"
                )
            if self.wildtype_sequence[index] != mutation.wt:
                raise ValueError(
                    f"Substitution {mutation.to_string()} disagrees with the wildtype sequence, "
                    f"which has '{self.wildtype_sequence[index]}' at position "
                    f"{mutation.position}!"
                )

        if self.excluded_substitutions is not None:
            converted = self.excluded_substitutions.to_allowed_substitutions(self.wildtype_sequence)
            if converted is not None and len(converted) == 0:
                raise ValueError(
                    "excluded_substitutions exclude every substitution, so no candidates could be generated!"
                )
            if self.allowed_substitutions is None:
                self.allowed_substitutions = converted
            elif _design_space(self.wildtype_sequence, self.allowed_substitutions) != _design_space(
                self.wildtype_sequence, converted
            ):
                raise ValueError("allowed_substitutions and excluded_substitutions describe different design spaces!")

        return self


class ActiveLearningEngineeringIterationConfig(BaseModel):
    """Configuration for a single iteration of active learning"""

    iteration: int = Field(description="Iteration number")
    base_sequences: list[str] | None = Field(
        default=None,
        description="Sequences used to generate mutations (defaults to the wildtype sequence of the campaign)",
        min_length=1,
    )
    training_data: list[SequenceData] = Field(description="List of training data for this iteration", min_length=1)
    coefficient: float = Field(
        description="Exploitation-Exploration coefficient value (must be between 0 and 1, 1 is maximum exploration)",
        ge=0.0,
        le=1.0,
    )
    n_suggestions: int = Field(description="Number of suggestions to propose from this iteration", ge=1)
    n_mutations: int = Field(
        default=1000,
        description="Number of mutations to generate and score in this iteration",
        ge=1,
    )
    n_substitutions: int = Field(
        default=1,
        description="Substitutions each generated candidate carries against its base sequence",
        ge=1,
    )
    generate_candidates: bool = Field(
        default=False,
        description="Generate candidates even when a candidate pool is supplied, keeping "
        "only the generated sequences the pool contains",
    )

    @field_validator("training_data")
    @classmethod
    def validate_training_data(cls, v: list[SequenceData]):
        iteration_ids = [data_point.seq_id for data_point in v]
        if len(iteration_ids) != len(set(iteration_ids)):
            raise ValueError("iteration_data contains duplicate entries!")
        return v

    @model_validator(mode="after")
    def validate_config(self):
        base_sequences = self.base_sequences or []
        if len(base_sequences) != len(set(base_sequences)):
            raise ValueError("base_sequences contains duplicate entries!")

        return self


class ActiveLearningStoppingConfig(BaseModel):
    """Configuration for stopping criteria for active learning campaigns"""

    max_labels_budget: int | None = Field(
        default=None,
        description="Maximum number of labels that can be tested in the lab"
        " ('We can afford to test 100 proteins total')",
        ge=1,
    )
    n_hits: int | None = Field(
        default=None,
        description="Number of positive targets (hits) found before stopping ('Stop when we find 10 good proteins')",
        ge=1,
    )
    max_consecutive_failures: int | None = Field(
        default=None,
        description="Maximum number of iterations in a row that "
        "do not yield a new target "
        "('Stop if 3 rounds yield nothing')",
        ge=1,
    )
    n_max_iterations: int = Field(
        default=100,
        description="Hard upper limit on the number of iterations, applied even if no other criterion is reached",
        ge=1,
    )

    @model_validator(mode="after")
    def validate_stopping_config(self):
        # n_max_iterations is a backstop with a default, not a criterion the caller
        # chooses, so it does not satisfy this requirement on its own.
        if self.max_labels_budget is None and self.n_hits is None and self.max_consecutive_failures is None:
            raise ValueError("At least one of max_labels_budget, n_hits, max_consecutive_failures must be specified!")
        return self


class _ActiveLearningSimulationConfig(BaseModel):
    """Fields and checks shared by screening and engineering simulations"""

    simulation_data: list[SequenceData] = Field(
        description="List of all sequence data for the simulation", min_length=3
    )
    n_start: int | None = Field(
        default=None,
        description="Number of initial sequences to use for training (chosen randomly, seed from campaign config used)",
        ge=2,  # 1 train, 1 val
    )
    start_ids: list[str] | None = Field(
        default=None,
        description="List of sequence IDs to start the simulated campaign",
        min_length=2,  # 1 train, 1 val
    )

    n_suggestions_per_iteration: int = Field(description="Number of suggestions to propose per iteration", ge=1)
    stopping_config: ActiveLearningStoppingConfig = Field(description="Stopping criteria for the simulation")

    # Configuration of what counts as a hit (target success)
    hit_percentile: float = Field(
        default=1.0,
        description="Percentile of all labels that counts as a hit "
        "(modes: MAXIMIZE, MINIMIZE). 1.0 means the top/bottom 1% of the labels.",
        gt=0.0,
        lt=50.0,
    )

    @field_validator("simulation_data")
    @classmethod
    def validate_simulation_data(cls, v: list[SequenceData]):
        simulation_ids = []
        for seq_data in v:
            label = seq_data.label
            if label is None or label == "None" or label == "":
                raise ValueError("All sequence data must have a label for an active learning simulation!")
            simulation_ids.append(seq_data.seq_id)
        if len(simulation_ids) != len(set(simulation_ids)):
            raise ValueError("simulation_data contains duplicate entries!")
        return v

    @model_validator(mode="after")
    def validate_start_data(self):
        if self.n_start is not None and self.start_ids is not None:
            raise ValueError("Cannot specify both n_start and start_ids")
        if self.n_start and len(self.simulation_data) < self.n_start:
            raise ValueError(f"Not enough sequence data for n_start={self.n_start}")
        if self.start_ids:
            start_ids_unique = set(self.start_ids)
            if len(start_ids_unique) != len(self.start_ids):
                raise ValueError("start_ids contains duplicate entries!")

            simulation_ids = {data_point.seq_id for data_point in self.simulation_data}
            if not start_ids_unique.issubset(simulation_ids):
                raise ValueError("start_ids not a subset of simulation_data ids!")
        return self


class ActiveLearningScreeningSimulationConfig(_ActiveLearningSimulationConfig):
    """Configuration for a simulation of active learning on a complete dataset"""

    hit_target_delta: float = Field(
        default=0.5,
        description="Absolute tolerance around the target value that counts as a hit (mode: VALUE)",
        gt=0.0,
    )


class ActiveLearningEngineeringSimulationConfig(_ActiveLearningSimulationConfig):
    """Configuration for a simulated engineering campaign over a labelled landscape.

    Each round scores candidates drawn from simulation_data, so every suggestion has a
    label to reveal. Engineering campaigns only maximize or minimize, so there is no
    hit_target_delta. A campaign with a model is evaluated each round on the landscape
    variants it has not seen, so the embeddings of the whole landscape stay in memory for
    the whole simulation.
    """

    n_candidates_per_iteration: int = Field(
        default=1000,
        description="Number of unlabelled landscape variants to score per iteration",
        ge=1,
    )
    generate_candidates: bool = Field(
        default=False,
        description="Build each round's candidates by mutating the variants measured so "
        "far, keeping only those the landscape contains, instead of drawing them from the "
        "landscape uniformly",
    )
    n_substitutions: int = Field(
        default=1,
        description="Substitutions each generated candidate carries against its base "
        "sequence (generate_candidates only)",
        ge=1,
    )

    @field_validator("simulation_data")
    @classmethod
    def validate_unique_sequences(cls, v: list[SequenceData]):
        # Suggestions are matched back to the landscape by sequence
        sequences = [data_point.seq for data_point in v]
        if len(sequences) != len(set(sequences)):
            raise ValueError("simulation_data contains duplicate sequences!")
        return v

    @model_validator(mode="after")
    def validate_candidates(self):
        if self.n_candidates_per_iteration < self.n_suggestions_per_iteration:
            raise ValueError("n_candidates_per_iteration must be at least n_suggestions_per_iteration")
        return self
