from __future__ import annotations

from typing import List

from biotrainer_core.data_classes import ZeroShotMethod
from pydantic import BaseModel, Field, model_validator

from . import PerplexityResult
from .model_output import OutputType
from .protparam_result import ProtParamResult
from .uniprot_result import UniProtResult
from .prediction_output import (
    PerResidueClassOutput,
    PerResidueValueOutput,
    PerSequenceClassOutput,
    MutationOutput,
)


class SecondaryStructureResult(BaseModel):
    """ProtT5SecondaryStructure"""

    d3: PerResidueClassOutput = Field(description="3-state secondary structure (d3_Yhat)")
    d8: PerResidueClassOutput = Field(description="8-state DSSP secondary structure (d8_Yhat)")


class BindingResult(BaseModel):
    """BindEmbed"""

    metal: PerResidueClassOutput
    nucleic: PerResidueClassOutput
    small: PerResidueClassOutput


class ProteinAnalysisResult(BaseModel):
    """Unified analysis of a single protein: all prediction models plus perplexity, one dedicated field per model."""

    seq_id: str = Field(description="Sequence id of the analyzed protein")
    sequence: str = Field(description="Analyzed sequence")
    perplexity: PerplexityResult = Field(description="Perplexity of the sequence "
                                                     "(seq2perplexity only contains a single entry under seq_id)")
    protparam: ProtParamResult = Field(description="Physico-chemical parameters (ProtParam style)")
    uniprot: UniProtResult = Field(description="UniProt annotations (ground truth) from the local Swiss-Prot database")

    # Per-residue
    conservation: PerResidueClassOutput  # ProtT5Conservation
    secondary_structure: SecondaryStructureResult  # ProtT5SecondaryStructure
    binding: BindingResult  # BindEmbed
    disorder_seth: PerResidueValueOutput  # Seth
    disorder_udonpred: PerResidueValueOutput  # UdonPred
    membrane_tmbed: PerResidueClassOutput  # TMbed

    # Per-sequence
    membrane_light_attention: PerSequenceClassOutput  # LightAttentionMembrane
    subcellular_localization: PerSequenceClassOutput  # LightAttentionSubcellularLocalization
    exotoxin: PerSequenceClassOutput  # ExoTox

    # Mutation
    # variant_effect_vespag: MutationOutput  # VespaG, TODO: Disabled for now

    def _per_residue_outputs(self) -> dict[str, PerResidueClassOutput | PerResidueValueOutput]:
        return {
            "conservation": self.conservation,
            "secondary_structure.d3": self.secondary_structure.d3,
            "secondary_structure.d8": self.secondary_structure.d8,
            "binding.metal": self.binding.metal,
            "binding.nucleic": self.binding.nucleic,
            "binding.small": self.binding.small,
            "disorder_seth": self.disorder_seth,
            "disorder_udonpred": self.disorder_udonpred,
            "membrane_tmbed": self.membrane_tmbed,
        }

    @model_validator(mode="after")
    def validate_output_consistency(self) -> ProteinAnalysisResult:
        """Strict consistency check: all per-residue outputs have the same length as the sequence
        (and thus each other)."""
        for name, per_residue in self._per_residue_outputs().items():
            if per_residue.output.output_type != OutputType.PER_RESIDUE:
                raise ValueError(f"Output '{name}' is not a per-residue output")
            length = len(per_residue.values)
            if length != len(self.sequence):
                raise ValueError(
                    f"Per-residue output '{name}' has length {length} for sequence '{self.seq_id}', "
                    f"expected {len(self.sequence)}"
                )
        return self
