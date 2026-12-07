from __future__ import annotations

from typing import Annotated, List, Literal, Union

from pydantic import BaseModel, Field
from biotrainer_core.data_classes import Mutation

from .model_output import ModelOutputMetaData


class PerResidueClassOutput(BaseModel):
    """Per-residue categorical output. One class shortcut per residue (string aligned to the sequence)."""

    kind: Literal["per_residue_class"] = "per_residue_class"
    output: ModelOutputMetaData = Field(description="Metadata of the output, including its classes")
    values: str = Field(description="Class shortcuts, one character per residue")


class PerResidueValueOutput(BaseModel):
    """Per-residue continuous output. One value per residue."""

    kind: Literal["per_residue_value"] = "per_residue_value"
    output: ModelOutputMetaData = Field(description="Metadata of the output, including value range and unit")
    values: List[float] = Field(description="One value per residue")


class PerSequenceClassOutput(BaseModel):
    """Per-sequence categorical output."""

    kind: Literal["per_sequence_class"] = "per_sequence_class"
    output: ModelOutputMetaData = Field(description="Metadata of the output, including its classes")
    values: str = Field(description="Class shortcut")


class PerSequenceValueOutput(BaseModel):
    """Per-sequence continuous output."""

    kind: Literal["per_sequence_value"] = "per_sequence_value"
    output: ModelOutputMetaData = Field(description="Metadata of the output, including value range and unit")
    values: float = Field(description="Value of the sequence")


class MutationScore(BaseModel):
    mutation: Mutation = Field(description="Single amino acid variant")
    value: float = Field(description="Score of the mutation")


class MutationOutput(BaseModel):
    """Mutation-based output (single amino acid variants)."""

    kind: Literal["mutation"] = "mutation"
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
