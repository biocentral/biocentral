from typing import Dict


def validate_protein_sequences(v: Dict[str, str]) -> Dict[str, str]:
    """Validate protein sequences"""
    min_seq_length = 7
    max_seq_length = 5000  # TODO: Make this configurable

    for seq_id, seq in v.items():
        if not isinstance(seq, str):
            raise ValueError(f"{seq_id} is not a string")
        if len(seq) < min_seq_length:
            raise ValueError(
                f"{seq_id} is too short, min_seq_length={min_seq_length}, "
                f"max_seq_length={max_seq_length}"
            )
        elif len(seq) > max_seq_length:
            raise ValueError(
                f"{seq_id} is too long, max_seq_length={max_seq_length}, "
                f"min_seq_length={min_seq_length}"
            )
    return v
