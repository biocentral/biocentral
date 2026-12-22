from __future__ import annotations

import gzip
import hashlib
import logging
import os
import re
import sqlite3
from pathlib import Path
from typing import TYPE_CHECKING, List, Optional

import httpx
from Bio import SwissProt
from tqdm import tqdm

if TYPE_CHECKING:
    from biotrainer_core.data_classes import AnnotatedVariant
    from ....server_management.shared_endpoint_models import UniProtEntry, UniProtFeature, UniProtResult

logger = logging.getLogger(__name__)

DEFAULT_UNIPROT_DB_PATH = "/app/uniprot/uniprot_sprot.sqlite"
UNIPROT_SCHEMA = """
CREATE TABLE meta (key TEXT PRIMARY KEY, value TEXT);
CREATE TABLE entry (
    accession TEXT PRIMARY KEY, entry_name TEXT NOT NULL, protein_name TEXT, gene_name TEXT,
    organism TEXT, taxonomy_id INTEGER, sequence TEXT NOT NULL
);
CREATE TABLE accession_alias (alias TEXT NOT NULL, accession TEXT NOT NULL);
CREATE TABLE sequence_hash (hash TEXT NOT NULL, accession TEXT NOT NULL);
CREATE TABLE feature (accession TEXT NOT NULL, type TEXT NOT NULL, start INTEGER NOT NULL,
    end INTEGER NOT NULL, description TEXT, feature_id TEXT, evidence TEXT);
CREATE TABLE comment (accession TEXT NOT NULL, topic TEXT NOT NULL, text TEXT NOT NULL);
CREATE TABLE keyword (accession TEXT NOT NULL, keyword TEXT NOT NULL);
CREATE TABLE cross_reference (accession TEXT NOT NULL, database TEXT NOT NULL, identifier TEXT NOT NULL,
    properties TEXT);
"""
UNIPROT_INDEXES = """
CREATE INDEX idx_alias ON accession_alias(alias);
CREATE INDEX idx_alias_acc ON accession_alias(accession);
CREATE INDEX idx_hash ON sequence_hash(hash);
CREATE INDEX idx_feature ON feature(accession);
CREATE INDEX idx_xref ON cross_reference(accession);
CREATE INDEX idx_comment ON comment(accession);
CREATE INDEX idx_keyword ON keyword(accession);
"""

class UniProtLookupError(Exception):
    pass


_SUBSTITUTION = re.compile(
    r"^\s*([A-Z]+(?:\s*\|\s*[A-Z]+)*)\s*->\s*([A-Z]+(?:\s*[,;]\s*[A-Z]+)*|Missing)(?![A-Za-z])"
)

def _make_feature(type_, start, end, description, feature_id, evidence) -> UniProtFeature:
    from ....server_management.shared_endpoint_models import UniProtFeature

    return UniProtFeature(type=type_, start=start, end=end, description=description, feature_id=feature_id,
                          evidence=evidence)


def parse_variants(variant_classifier, uniprot_feature: "UniProtFeature") -> List[AnnotatedVariant]:
    """Parse a VARIANT or MUTAGEN note like 'Y->A;S: ...' into one variant per substitution.
    Only single-residue substitutions at a single position are supported."""
    type_ = uniprot_feature.type
    description = uniprot_feature.description
    start = uniprot_feature.start
    end = uniprot_feature.end

    uniprot_variant_types = ("VARIANT", "MUTAGEN")
    if type_ not in uniprot_variant_types or not description or start != end:
        return []

    from biotrainer_core.data_classes import AnnotatedVariant, Variant, Mutation, VariantSourceAnnotation
    from .variant_classifier import VariantClassifier

    assert variant_classifier is not None, f"Invalid variant classifier: {variant_classifier}"

    v_classifier: VariantClassifier = variant_classifier
    m = _SUBSTITUTION.match(description)
    if not m or len(m.group(1)) != 1:
        return []
    source = VariantSourceAnnotation.from_uniprot(type_)
    effect_annotation = v_classifier.classify_effect_annotation(source_annotation=source, description=description)
    replacements = [r for r in re.split(r"\s*[,;]\s*", m.group(2)) if len(r) == 1]
    return [
        AnnotatedVariant(
            variant=Variant(mutations=[Mutation(wt=m.group(1), position=start, mt=mt)]),
            comment=description,
            source_annotation=source,
            effect_annotation=effect_annotation,
        )
        for mt in replacements
    ]


def sequence_hash(sequence: str) -> str:
    """Return the normalized sequence hash used by UniProt lookup and import."""
    return hashlib.sha256(sequence.strip().upper().encode()).hexdigest()


def _taxid(record) -> Optional[int]:
    for tax_id in record.taxonomy_id or []:
        try:
            return int(tax_id)
        except ValueError:
            continue
    return None


def _position(position) -> Optional[int]:
    try:
        return int(position)
    except (TypeError, ValueError):
        return None


def download_swissprot(url: str, target: Path) -> None:
    """Stream a Swiss-Prot flat file to disk, replacing the target only on success."""
    temporary_path = target.with_suffix(target.suffix + ".tmp")
    temporary_path.unlink(missing_ok=True)
    try:
        logger.info("Downloading biocentral UniProt Swiss-Prot data from %s", url)
        with httpx.stream("GET", url, timeout=600.0, follow_redirects=True) as response:
            response.raise_for_status()
            total = int(response.headers.get("content-length", 0)) or None
            with open(temporary_path, "wb") as output, tqdm(
                total=total, unit="B", unit_scale=True
            ) as progress:
                for chunk in response.iter_bytes(chunk_size=1 << 20):
                    output.write(chunk)
                    progress.update(len(chunk))
        temporary_path.replace(target)
    except Exception:
        temporary_path.unlink(missing_ok=True)
        raise


def import_swissprot_file(source_path: Path, database_path: Path, release: str) -> int:
    """Create a UniProt SQLite database from a Swiss-Prot `.dat` or `.dat.gz` file."""
    database_path.parent.mkdir(parents=True, exist_ok=True)
    connection = sqlite3.connect(database_path)
    count = 0
    opener = gzip.open if source_path.suffix == ".gz" else open
    try:
        connection.executescript(UNIPROT_SCHEMA)
        with opener(source_path, "rt", encoding="utf-8") as source:
            for record in tqdm(SwissProt.parse(source), desc="Importing Swiss-Prot", unit="entries"):
                accession = record.accessions[0]
                connection.execute(
                    "INSERT OR REPLACE INTO entry VALUES (?,?,?,?,?,?,?)",
                    (
                        accession,
                        record.entry_name,
                        record.description,
                        record.gene_name[0].get("Name") if record.gene_name else None,
                        record.organism,
                        _taxid(record),
                        record.sequence,
                    ),
                )
                connection.executemany(
                    "INSERT INTO accession_alias VALUES (?,?)",
                    [(alias, accession) for alias in record.accessions],
                )
                connection.execute(
                    "INSERT INTO sequence_hash VALUES (?,?)",
                    (sequence_hash(record.sequence), accession),
                )

                features = []
                for feature in record.features:
                    start, end = _position(feature.location.start), _position(feature.location.end)
                    if start is None or end is None:
                        continue
                    # Biopython locations are 0-based with an exclusive end.
                    features.append(
                        (
                            accession,
                            feature.type,
                            start + 1,
                            end,
                            feature.qualifiers.get("note"),
                            feature.id,
                            feature.qualifiers.get("evidence"),
                        )
                    )
                connection.executemany("INSERT INTO feature VALUES (?,?,?,?,?,?,?)", features)

                for comment in record.comments:
                    topic, _, text = comment.partition(": ")
                    connection.execute(
                        "INSERT INTO comment VALUES (?,?,?)", (accession, topic.strip(), text.strip())
                    )
                connection.executemany(
                    "INSERT INTO keyword VALUES (?,?)", [(accession, keyword) for keyword in record.keywords]
                )
                connection.executemany(
                    "INSERT INTO cross_reference VALUES (?,?,?,?)",
                    [(accession, xref[0], xref[1], "\t".join(xref[2:])) for xref in record.cross_references],
                )
                count += 1
                if count % 50000 == 0:
                    connection.commit()

        connection.executescript(UNIPROT_INDEXES)
        connection.execute("INSERT INTO meta VALUES ('release', ?)", (release,))
        connection.commit()
    finally:
        connection.close()
    return count


def stored_release(database_path: Path) -> str | None:
    """Read the release string stored in the meta table of an existing database, if any."""
    if not database_path.exists():
        return None
    try:
        with sqlite3.connect(f"file:{database_path}?mode=ro", uri=True) as connection:
            row = connection.execute("SELECT value FROM meta WHERE key = 'release'").fetchone()
    except sqlite3.Error:
        return None
    return row[0] if row else None


def initialize_uniprot_database(
    data_directory: Path | str,
    download_url: str,
    release: str = "unknown",
    force_rebuild: bool = False,
) -> bool:
    """Download, import and atomically install biocentral Swiss-Prot database; return whether init succeeded.

    An existing database is only reused when its stored release matches [release]. On a
    version mismatch, the whole database is rebuilt from scratch: the new database is built
    next to it and atomically replaced only on success, so a failed rebuild leaves the
    previous database untouched.
    """
    data_directory = Path(data_directory)
    data_directory.mkdir(parents=True, exist_ok=True)
    database_path = data_directory / Path(DEFAULT_UNIPROT_DB_PATH).name
    source_path = data_directory / "uniprot_sprot.dat.gz"
    temporary_database_path = database_path.with_suffix(database_path.suffix + ".tmp")

    if database_path.exists() and not force_rebuild:
        stored = stored_release(database_path)
        if release == "unknown" or stored == release:
            logger.info("%s exists with release %s, skipping UniProt initialization", database_path, stored)
            return True
        logger.info(
            "UniProt release mismatch: database has %s, requested %s; rebuilding from scratch",
            stored,
            release,
        )
    if not download_url:
        if database_path.exists():
            logger.error("Cannot rebuild UniProt database: UNIPROT_DOWNLOAD_URL is unset")
            return False
        logger.warning("UNIPROT_DOWNLOAD_URL is unset; skipping UniProt initialization")
        return True

    temporary_database_path.unlink(missing_ok=True)
    try:
        download_swissprot(download_url, source_path)
        count = import_swissprot_file(source_path, temporary_database_path, release)
        temporary_database_path.replace(database_path)
        logger.info("Imported %s UniProt entries into %s", count, database_path)
        return True
    except Exception:
        logger.exception("UniProt initialization failed")
        temporary_database_path.unlink(missing_ok=True)
        return False
    finally:
        source_path.unlink(missing_ok=True)


class UniProtStore:
    """Read-only lookup in the local Swiss-Prot SQLite database. No fallback to the UniProt API."""

    _variant_classifier = None

    def __init__(self, db_path: Optional[str] = None):
        from .variant_classifier import VariantClassifier
        env_db_path = os.getenv("UNIPROT_PATH", "") + "/uniprot_sprot.sqlite"
        self.db_path = Path(db_path or env_db_path or DEFAULT_UNIPROT_DB_PATH).absolute()
        self._variant_classifier = VariantClassifier.initialize()

    def verify_initialized(self) -> tuple[bool, UniProtLookupError | Exception | None]:
        if not self.db_path.exists():
            return False, UniProtLookupError(f"UniProt database not found at {self.db_path}")
        if not self._variant_classifier:
            return False, Exception("Variant classifier not initialized.")
        return True, None

    def _connect(self) -> sqlite3.Connection:
        init, error = self.verify_initialized()
        if not init:
            raise error
        return sqlite3.connect(f"file:{self.db_path}?mode=ro", uri=True)

    def lookup(self, seq_id: str, sequence: str) -> UniProtResult:
        """Find entries by accession (seq_id) first, then by sequence hash. Raises if nothing is found."""
        from ....server_management.shared_endpoint_models import UniProtMatchType, UniProtResult

        with self._connect() as con:
            accession = self._resolve_accession(con, seq_id)
            if accession is not None:
                accessions, matched_by = [accession], UniProtMatchType.ACCESSION
            else:
                rows = con.execute(
                    "SELECT accession FROM sequence_hash WHERE hash = ? ORDER BY accession",
                    (sequence_hash(sequence),),
                ).fetchall()
                accessions, matched_by = [r[0] for r in rows], UniProtMatchType.SEQUENCE_HASH
            if not accessions:
                raise UniProtLookupError(
                    f"No UniProt entry found for '{seq_id}' (neither by accession nor by sequence hash)"
                )
            entries = [self._load_entry(con, acc, self._variant_classifier) for acc in accessions]
            release = con.execute("SELECT value FROM meta WHERE key = 'release'").fetchone()
        return UniProtResult(release=release[0] if release else None, matched_by=matched_by, entries=entries)

    @staticmethod
    def _resolve_accession(con: sqlite3.Connection, seq_id: str) -> Optional[str]:
        row = con.execute("SELECT accession FROM accession_alias WHERE alias = ?", (seq_id.strip(),)).fetchone()
        return row[0] if row else None

    @staticmethod
    def _load_entry(con: sqlite3.Connection, accession: str, variant_classifier) -> UniProtEntry:
        from ....server_management.shared_endpoint_models import (
            UniProtComment,
            UniProtCrossReference,
            UniProtEntry,
        )
        row = con.execute(
            "SELECT entry_name, protein_name, gene_name, organism, taxonomy_id, sequence "
            "FROM entry WHERE accession = ?",
            (accession,),
        ).fetchone()
        if row is None:
            raise UniProtLookupError(f"Inconsistent UniProt database: missing entry {accession}")
        secondary: List[str] = [
            r[0]
            for r in con.execute(
                "SELECT alias FROM accession_alias WHERE accession = ? AND alias != ? ORDER BY alias",
                (accession, accession),
            )
        ]
        feature_rows = con.execute(
            "SELECT type, start, end, description, feature_id, evidence FROM feature "
            "WHERE accession = ? ORDER BY start, end",
            (accession,),
        ).fetchall()
        features = [_make_feature(*row) for row in feature_rows]
        variants = [v for feature in features for v in parse_variants(variant_classifier=variant_classifier,
                                                                      uniprot_feature=feature)]
        xrefs = [
            UniProtCrossReference(database=db, identifier=i, properties=p.split("\t") if p else [])
            for db, i, p in con.execute(
                "SELECT database, identifier, properties FROM cross_reference WHERE accession = ?",
                (accession,),
            )
        ]
        comments = [
            UniProtComment(topic=t, text=x)
            for t, x in con.execute("SELECT topic, text FROM comment WHERE accession = ?", (accession,))
        ]
        keywords = [r[0] for r in con.execute("SELECT keyword FROM keyword WHERE accession = ?", (accession,))]
        return UniProtEntry(
            accession=accession,
            secondary_accessions=secondary,
            entry_name=row[0],
            protein_name=row[1],
            gene_name=row[2],
            organism=row[3],
            taxonomy_id=row[4],
            sequence=row[5],
            features=features,
            variants=variants,
            comments=comments,
            keywords=keywords,
            cross_references=xrefs,
        )
