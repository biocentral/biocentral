from typing import Dict, Optional

from pydantic import BaseModel, Field


class ResidueComposition(BaseModel):
    count: int = Field(description="Number of occurrences in the sequence")
    percent: float = Field(description="Percentage of the full sequence length")


class HalfLife(BaseModel):
    hours: Optional[float] = Field(
        default=None, description="Estimated half-life in hours, None if unknown"
    )
    is_lower_bound: bool = Field(
        default=False, description="True if the half-life is reported as '>hours'"
    )


class ExtinctionCoefficient(BaseModel):
    coefficient: float = Field(description="Extinction coefficient in M-1 cm-1 at 280 nm, measured in water")
    abs_01_percent: float = Field(description="Absorbance of a 0.1% (1 g/l) solution")


class ProtParamResult(BaseModel):
    """Physico-chemical parameters in the style of Expasy ProtParam (computed with Biopython).

    Ambiguous or non-standard residues (X, B, Z, U, O, J, ...) are skipped for all parameters
    except length and composition, where they are reported like in ProtParam.
    """

    length: int = Field(description="Number of amino acids (including ambiguous residues)")
    n_analyzed: int = Field(description="Number of unambiguous residues used for the parameters below")
    composition: Dict[str, ResidueComposition] = Field(
        description="One-letter code -> count and percentage, "
        "including U, O, B, Z and X (all other characters are reported as X)"
    )
    molecular_weight: float = Field(description="Molecular weight in Da")
    theoretical_pi: float = Field(description="Theoretical isoelectric point")
    n_negative: int = Field(description="Total number of negatively charged residues (Asp + Glu)")
    n_positive: int = Field(description="Total number of positively charged residues (Arg + Lys)")
    atomic_composition: Dict[str, int] = Field(description="Element -> number of atoms")
    formula: str = Field(description="Chemical formula")
    n_atoms: int = Field(description="Total number of atoms")
    extinction_cystines: ExtinctionCoefficient = Field(
        description="Assuming all pairs of Cys residues form cystines"
    )
    extinction_reduced: ExtinctionCoefficient = Field(description="Assuming all Cys residues are reduced")
    n_terminal_residue: str = Field(description="N-terminal residue of the sequence")
    half_life_mammalian: HalfLife = Field(description="Mammalian reticulocytes, in vitro")
    half_life_yeast: HalfLife = Field(description="Yeast, in vivo")
    half_life_e_coli: HalfLife = Field(description="Escherichia coli, in vivo")
    instability_index: float = Field(description="Instability index (II)")
    is_stable: bool = Field(description="Protein is classified as stable (II < 40)")
    aliphatic_index: float = Field(description="Aliphatic index")
    gravy: float = Field(description="Grand average of hydropathicity (GRAVY)")
