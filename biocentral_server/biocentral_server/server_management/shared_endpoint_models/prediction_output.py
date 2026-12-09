from __future__ import annotations

from enum import Enum
from typing import Annotated, List, Literal, Union

from pydantic import BaseModel, Field
from biotrainer_core.data_classes import Mutation

from .model_output import ModelOutputMetaData


class PredictionKind(str, Enum):
    PER_RESIDUE_CLASS = "per_residue_class"
    PER_RESIDUE_VALUE = "per_residue_value"
    PER_SEQUENCE_CLASS = "per_sequence_class"
    PER_SEQUENCE_VALUE = "per_sequence_value"
    MUTATION = "mutation"


class PerResidueClassOutput(BaseModel):
    """Per-residue categorical output. One class shortcut per residue (string aligned to the sequence)."""

    kind: Literal[PredictionKind.PER_RESIDUE_CLASS]
    output: ModelOutputMetaData = Field(description="Metadata of the output, including its classes")
    values: str = Field(description="Class shortcuts, one character per residue")


class PerResidueValueOutput(BaseModel):
    """Per-residue continuous output. One value per residue."""

    kind: Literal[PredictionKind.PER_RESIDUE_VALUE]
    output: ModelOutputMetaData = Field(description="Metadata of the output, including value range and unit")
    values: List[float] = Field(description="One value per residue")


class PerSequenceClassOutput(BaseModel):
    """Per-sequence categorical output."""

    kind: Literal[PredictionKind.PER_SEQUENCE_CLASS]
    output: ModelOutputMetaData = Field(description="Metadata of the output, including its classes")
    values: str = Field(description="Class shortcut")


class PerSequenceValueOutput(BaseModel):
    """Per-sequence continuous output."""

    kind: Literal[PredictionKind.PER_SEQUENCE_VALUE]
    output: ModelOutputMetaData = Field(description="Metadata of the output, including value range and unit")
    values: float = Field(description="Value of the sequence")


class MutationScore(BaseModel):
    mutation: Mutation = Field(description="Single amino acid variant")
    value: float = Field(description="Score of the mutation")


class MutationOutput(BaseModel):
    """Mutation-based output (single amino acid variants)."""

    kind: Literal[PredictionKind.MUTATION]
    output: ModelOutputMetaData = Field(description="Metadata of the output")
    values: List[MutationScore] = Field(description="Mutation scores")


PredictionOutput = Annotated[
    Union[
        PerResidueClassOutput,
        PerResidueValueOutput,
        PerSequenceClassOutput,
        PerSequenceValueOutput,
        MutationOutput,
    ],
    Field(discriminator="kind"),
]
