from collections import Counter
from typing import Dict, Tuple

from Bio.SeqUtils.ProtParam import ProteinAnalysis

from ..server_management.shared_endpoint_models import (
    ProtParamResult,
    ResidueComposition,
    HalfLife,
    ExtinctionCoefficient,
)

STANDARD_AMINO_ACIDS = "ACDEFGHIKLMNPQRSTVWY"
COMPOSITION_ORDER = STANDARD_AMINO_ACIDS + "OUBZX"

# Residue (amino acid minus H2O) formulas
_RESIDUE_ATOMS: Dict[str, Dict[str, int]] = {
    "A": {"C": 3, "H": 5, "N": 1, "O": 1},
    "R": {"C": 6, "H": 12, "N": 4, "O": 1},
    "N": {"C": 4, "H": 6, "N": 2, "O": 2},
    "D": {"C": 4, "H": 5, "N": 1, "O": 3},
    "C": {"C": 3, "H": 5, "N": 1, "O": 1, "S": 1},
    "Q": {"C": 5, "H": 8, "N": 2, "O": 2},
    "E": {"C": 5, "H": 7, "N": 1, "O": 3},
    "G": {"C": 2, "H": 3, "N": 1, "O": 1},
    "H": {"C": 6, "H": 7, "N": 3, "O": 1},
    "I": {"C": 6, "H": 11, "N": 1, "O": 1},
    "L": {"C": 6, "H": 11, "N": 1, "O": 1},
    "K": {"C": 6, "H": 12, "N": 2, "O": 1},
    "M": {"C": 5, "H": 9, "N": 1, "O": 1, "S": 1},
    "F": {"C": 9, "H": 9, "N": 1, "O": 1},
    "P": {"C": 5, "H": 7, "N": 1, "O": 1},
    "S": {"C": 3, "H": 5, "N": 1, "O": 2},
    "T": {"C": 4, "H": 7, "N": 1, "O": 2},
    "W": {"C": 11, "H": 10, "N": 2, "O": 1},
    "Y": {"C": 9, "H": 9, "N": 1, "O": 2},
    "V": {"C": 5, "H": 9, "N": 1, "O": 1},
}

# N-end rule: residue -> (mammalian, yeast, E. coli) as (hours, is_lower_bound), None = unknown
_HALF_LIFE: Dict[str, Tuple[Tuple[float, bool], Tuple[float, bool], Tuple[float, bool] | None]] = {
    "A": ((4.4, False), (20, True), (10, True)),
    "R": ((1, False), (2, False), (2, False)),
    "N": ((1.4, False), (3, False), (10, True)),
    "D": ((1.1, False), (3, False), (10, True)),
    "C": ((1.2, False), (20, True), (10, True)),
    "Q": ((0.8, False), (10, False), (10, True)),
    "E": ((1, False), (30, False), (10, True)),
    "G": ((30, False), (20, True), (10, True)),
    "H": ((3.5, False), (10, False), (10, True)),
    "I": ((20, False), (30, False), (10, True)),
    "L": ((5.5, False), (3, False), (2, False)),
    "K": ((1.3, False), (3, False), (2, False)),
    "M": ((30, False), (20, True), (10, True)),
    "F": ((1.1, False), (3, False), (2, False)),
    "P": ((20, True), (20, True), None),
    "S": ((1.9, False), (20, True), (10, True)),
    "T": ((7.2, False), (20, True), (10, True)),
    "W": ((2.8, False), (3, False), (2, False)),
    "Y": ((2.8, False), (10, False), (2, False)),
    "V": ((100, False), (20, True), (10, True)),
}

_STABILITY_THRESHOLD = 40.0


def _half_life(entry) -> HalfLife:
    if entry is None:
        return HalfLife()
    return HalfLife(hours=entry[0], is_lower_bound=entry[1])


def calculate_protparam(sequence: str) -> ProtParamResult:
    """Calculate ProtParam-like parameters. Ambiguous residues are skipped (except for length and composition)."""
    sequence = sequence.upper()
    length = len(sequence)
    analyzed = "".join(aa for aa in sequence if aa in STANDARD_AMINO_ACIDS)
    if not analyzed:
        raise ValueError("Sequence contains no unambiguous amino acids for ProtParam analysis")

    counts = Counter(sequence)
    composition = {}
    other = length - sum(counts.get(aa, 0) for aa in COMPOSITION_ORDER)
    for aa in COMPOSITION_ORDER:
        count = counts.get(aa, 0) + (other if aa == "X" else 0)
        composition[aa] = ResidueComposition(count=count, percent=round(100.0 * count / length, 1))

    protein = ProteinAnalysis(analyzed)
    analyzed_counts = Counter(analyzed)

    atoms: Counter = Counter({"H": 2, "O": 1})  # terminal water
    for aa, count in analyzed_counts.items():
        for element, n in _RESIDUE_ATOMS[aa].items():
            atoms[element] += n * count
    ordered_atoms = {el: atoms[el] for el in ("C", "H", "N", "O", "S") if atoms[el] > 0}
    formula = "".join(f"{el}{n}" for el, n in ordered_atoms.items())

    mol_weight = protein.molecular_weight()
    ext_reduced, ext_cystines = protein.molar_extinction_coefficient()

    def extinction(value: int) -> ExtinctionCoefficient:
        return ExtinctionCoefficient(coefficient=value, abs_01_percent=round(value / mol_weight, 3))

    n_term = analyzed[0] if sequence[0] in STANDARD_AMINO_ACIDS else sequence[0]
    half_lives = _HALF_LIFE.get(sequence[0], (None, None, None))

    percent = {aa: analyzed_counts[aa] / len(analyzed) for aa in STANDARD_AMINO_ACIDS}
    aliphatic = 100.0 * (percent["A"] + 2.9 * percent["V"] + 3.9 * (percent["I"] + percent["L"]))
    instability = protein.instability_index()

    return ProtParamResult(
        length=length,
        n_analyzed=len(analyzed),
        composition=composition,
        molecular_weight=round(mol_weight, 2),
        theoretical_pi=round(protein.isoelectric_point(), 2),
        n_negative=analyzed_counts["D"] + analyzed_counts["E"],
        n_positive=analyzed_counts["R"] + analyzed_counts["K"],
        atomic_composition=ordered_atoms,
        formula=formula,
        n_atoms=sum(ordered_atoms.values()),
        extinction_cystines=extinction(ext_cystines),
        extinction_reduced=extinction(ext_reduced),
        n_terminal_residue=n_term,
        half_life_mammalian=_half_life(half_lives[0]),
        half_life_yeast=_half_life(half_lives[1]),
        half_life_e_coli=_half_life(half_lives[2]),
        instability_index=round(instability, 2),
        is_stable=instability < _STABILITY_THRESHOLD,
        aliphatic_index=round(aliphatic, 2),
        gravy=round(protein.gravy(), 3),
    )
