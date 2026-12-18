#!/usr/bin/env python3
"""Write a random, valid Swiss-Prot flat-file subset without loading the input into memory."""

import gzip
import random
from pathlib import Path

from tqdm import tqdm
from typing import TextIO


def _open_input(path: Path) -> TextIO:
    if path.suffix == ".gz":
        return gzip.open(path, "rt", encoding="utf-8")
    return path.open("rt", encoding="utf-8")


def _open_output(path: Path) -> TextIO:
    if path.suffix == ".gz":
        return gzip.open(path, "wt", encoding="utf-8", newline="\n")
    return path.open("wt", encoding="utf-8", newline="\n")


def subsample_swissprot_dat(
    input_path: Path, output_path: Path, sample_size: int = 100, seed: int | None = None
) -> tuple[int, int]:
    """Write a uniformly sampled subset of flat-file entries using reservoir sampling.

    Returns (entries written, entries observed).
    """
    if sample_size < 1:
        raise ValueError("sample_size must be greater than zero")

    rng = random.Random(seed)
    col_h_and_col_g = ["Q46085", "Q9X721"]  # Add ColH/ColG for debugging reasons
    reservoir: list[list[str]] = []
    current: list[str] = []
    entry_count = 0

    def consider(lines: list[str]) -> None:
        nonlocal entry_count
        entry_count += 1
        if entry_count <= sample_size:
            reservoir.append(lines)
        else:
            i = rng.randrange(entry_count)
            uniprot_accession = lines[1].split()[1].rstrip(";")
            if uniprot_accession in col_h_and_col_g:
                index = col_h_and_col_g.index(uniprot_accession)
                reservoir[index] = lines
            elif 1 < i < sample_size:
                reservoir[i] = lines

    with _open_input(input_path) as source:
        for line in tqdm(source):
            if line.rstrip("\n") == "//":
                current.append(line)
                consider(current)
                current = []
            else:
                current.append(line)
    # A well-formed file ends with //, but tolerate a trailing partial entry.
    if current:
        consider(current)

    if entry_count == 0:
        raise ValueError(f"No Swiss-Prot entries found in {input_path}")

    output_path.parent.mkdir(parents=True, exist_ok=True)
    with _open_output(output_path) as out:
        for entry in reservoir:
            out.writelines(entry)

    return len(reservoir), entry_count


def main() -> None:
    input_file = Path("/media/sebie/data/uniprot_sprot.dat.gz")
    output_file = Path("uniprot_ci_sampled.dat.gz")
    count = 100
    seed = 44

    print(f"Sampling {count} entries from {input_file}...")
    sampled, total = subsample_swissprot_dat(input_file, output_file, count, seed)
    print(f"Wrote {sampled} of {total} Swiss-Prot entries to {output_file}")


if __name__ == "__main__":
    main()