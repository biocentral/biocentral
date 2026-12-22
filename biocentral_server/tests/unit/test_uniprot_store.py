import importlib.util
import sqlite3
from pathlib import Path
from unittest.mock import Mock

import pytest
from biotrainer_core.data_classes import VariantEffect, VariantEffectAnnotation, VariantSource

from biocentral_server.server_management.databases.uniprot_store.uniprot_store import (
    UNIPROT_INDEXES,
    UNIPROT_SCHEMA,
    UniProtLookupError,
    UniProtStore,
    import_swissprot_file,
    initialize_uniprot_database,
    parse_variants,
    sequence_hash,
    stored_release,
)
from biocentral_server.server_management.databases.uniprot_store.variant_classifier import VariantClassifier
from biocentral_server.server_management.shared_endpoint_models import UniProtFeature, UniProtMatchType


@pytest.fixture(autouse=True)
def _fake_classifier(monkeypatch):
    """Keep the tests offline: VariantClassifier.initialize() builds a laya Router, which downloads
    the classifier model. Replace it with a mock that derives the effect from the description text."""
    fake = Mock()
    fake.classify_effect_annotation.side_effect = lambda source_annotation, description: VariantEffectAnnotation(
        effect=VariantEffect.detrimental if "loss" in description else VariantEffect.unknown,
        score=0.9,
    )
    monkeypatch.setattr(VariantClassifier, "initialize", classmethod(lambda cls: fake))
    return fake


@pytest.fixture()
def store(tmp_path):
    db = tmp_path / "u.sqlite"
    con = sqlite3.connect(db)
    con.executescript(UNIPROT_SCHEMA + UNIPROT_INDEXES)
    seq = "MKTAYIAKQR"
    for acc in ("P00001", "P00002"):  # identical sequence under two accessions
        con.execute("INSERT INTO entry VALUES (?,?,?,?,?,?,?)", (acc, f"{acc}_X", "Prot", "G", "Org", 9606, seq))
        con.execute("INSERT INTO accession_alias VALUES (?,?)", (acc, acc))
        con.execute("INSERT INTO sequence_hash VALUES (?,?)", (sequence_hash(seq), acc))
    con.execute("INSERT INTO accession_alias VALUES ('Q99999','P00001')")
    con.execute("INSERT INTO feature VALUES ('P00001','HELIX',2,5,NULL,NULL,NULL)")
    con.execute("INSERT INTO feature VALUES ('P00001','VARIANT',3,3,'G -> A (in dbSNP:rs1)','VAR_1','ECO:1')")
    con.execute("INSERT INTO feature VALUES ('P00001','MUTAGEN',4,4,'K -> A: loss of activity',NULL,NULL)")
    con.execute("INSERT INTO comment VALUES ('P00001','FUNCTION','Does stuff.')")
    con.execute("INSERT INTO keyword VALUES ('P00001','Metal-binding')")
    con.execute("INSERT INTO cross_reference VALUES ('P00001','PDB','1ABC','X-ray\t2.0 A')")
    con.execute("INSERT INTO meta VALUES ('release','2025_01')")
    con.commit()
    con.close()
    return UniProtStore(str(db))


def test_lookup_by_accession_and_secondary(store):
    for seq_id in ("P00001", "Q99999"):
        r = store.lookup(seq_id, "WHATEVER")
        assert r.matched_by == UniProtMatchType.ACCESSION
        assert [e.accession for e in r.entries] == ["P00001"]
    entry = r.entries[0]
    feats = {f.type: f for f in entry.features}
    assert feats["HELIX"].type == "HELIX"
    assert feats["VARIANT"].feature_id == "VAR_1"
    variants = {v.source_annotation.source: v for v in entry.variants}
    natural = variants[VariantSource.observed]
    assert natural.variant.to_string() == "G3A"
    assert natural.source_annotation.score == 1.0
    experimental = variants[VariantSource.experimental]
    assert experimental.variant.to_string() == "K4A"
    assert experimental.comment == "K -> A: loss of activity"
    assert experimental.effect_annotation.effect == VariantEffect.detrimental
    assert experimental.effect_annotation.score == 0.9
    assert entry.comments[0].topic == "FUNCTION" and entry.keywords == ["Metal-binding"]
    assert entry.cross_references[0].properties == ["X-ray", "2.0 A"]
    assert r.release == "2025_01"


def test_hash_maps_to_multiple_accessions(store):
    r = store.lookup("my_protein", "mktayiakqr")
    assert r.matched_by == UniProtMatchType.SEQUENCE_HASH
    assert [e.accession for e in r.entries] == ["P00001", "P00002"]


def test_not_found_fails(store):
    with pytest.raises(UniProtLookupError):
        store.lookup("nope", "AAAA")


def test_swissprot_import_uses_shared_schema_and_parses_entry(tmp_path):
    source = tmp_path / "sample.dat"
    source.write_text(
        """ID   TEST_HUMAN              Reviewed;          10 AA.
AC   P00001; Q99999;
DE   RecName: Full=Test protein;
GN   Name=T;
OS   Homo sapiens (Human).
OX   NCBI_TaxID=9606;
CC   -!- FUNCTION: Does stuff. {ECO:0000269|PubMed:1}.
KW   Metal-binding.
DR   GO; GO:0001234; F:foo; IEA:UniProtKB.
FT   VARIANT         3
FT                   /note="G -> A (in dbSNP:rs1)"
FT                   /evidence="ECO:0000269|PubMed:1"
FT                   /id="VAR_000001"
FT   MUTAGEN         4..5
FT                   /note="AA->CD: loss of activity"
SQ   SEQUENCE   10 AA;  1000 MW;  0 CRC64;
     MKTGAAAAAA
//
""",
        encoding="utf-8",
    )
    database = tmp_path / "imported.sqlite"

    assert import_swissprot_file(source, database, "2025_01") == 1

    result = UniProtStore(str(database)).lookup("Q99999", "unmatched")
    entry = result.entries[0]
    assert result.release == "2025_01"
    assert entry.sequence == "MKTGAAAAAA"
    assert [v.variant.to_string() for v in entry.variants] == ["G3A"]
    assert entry.variants[0].source_annotation.source == VariantSource.observed
    assert entry.features[0].feature_id == "VAR_000001"
    assert entry.comments[0].topic == "FUNCTION"
    assert entry.keywords == ["Metal-binding"]


def _load_init_server():
    init_script = Path(__file__).parents[2] / "storage" / "server-init" / "init_server.py"
    spec = importlib.util.spec_from_file_location("init_server", init_script)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def test_init_server_loads_shared_store_module(tmp_path, monkeypatch):
    module = _load_init_server()
    monkeypatch.setattr(module, "UNIPROT_PATH", tmp_path)
    monkeypatch.setattr(module, "UNIPROT_DOWNLOAD_URL", "")
    monkeypatch.setattr(module, "UNIPROT_RELEASE_URL", "")

    assert module.init_uniprot() == 0
    assert tmp_path.is_dir()


def test_init_server_parses_downloaded_release_file(tmp_path, monkeypatch):
    module = _load_init_server()
    monkeypatch.setattr(module, "UNIPROT_PATH", tmp_path)
    monkeypatch.setattr(module, "UNIPROT_RELEASE_URL", "https://example.com/bc_reldate.txt")

    def fake_download(url, output_path):
        output_path.write_text(
            "# Swissprot_Release_Biocentral_Release\nswissprot_2026_04_biocentral_1\n", encoding="utf-8"
        )
        return True

    monkeypatch.setattr(module, "download_file", fake_download)
    assert module._resolve_release() == "swissprot_2026_04_biocentral_1"


def _make_db_with_release(path: Path, release: str) -> None:
    con = sqlite3.connect(path)
    con.executescript(UNIPROT_SCHEMA)
    con.execute("INSERT INTO meta VALUES ('release',?)", (release,))
    con.commit()
    con.close()


def test_stored_release_reads_meta_table(tmp_path):
    db = tmp_path / "uniprot_sprot.sqlite"
    _make_db_with_release(db, "swissprot_2026_04_biocentral_1")
    assert stored_release(db) == "swissprot_2026_04_biocentral_1"
    assert stored_release(tmp_path / "missing.sqlite") is None


def test_existing_database_with_matching_release_is_reused(tmp_path):
    _make_db_with_release(tmp_path / "uniprot_sprot.sqlite", "swissprot_2026_04_biocentral_1")
    assert (
        initialize_uniprot_database(tmp_path, download_url="", release="swissprot_2026_04_biocentral_1")
        is True
    )


def test_release_mismatch_without_download_url_fails(tmp_path):
    _make_db_with_release(tmp_path / "uniprot_sprot.sqlite", "swissprot_2026_04_biocentral_1")
    assert (
        initialize_uniprot_database(tmp_path, download_url="", release="swissprot_2026_04_biocentral_2")
        is False
    )


def test_multi_substitution_note_is_split_into_variants(_fake_classifier):
    for note in ("Y->A;S: loss of activity", "Y->A,S: loss of activity"):
        feature = UniProtFeature(type="MUTAGEN", start=7, end=7, description=note)
        variants = parse_variants(variant_classifier=_fake_classifier, uniprot_feature=feature)
        assert [v.variant.to_string() for v in variants] == ["Y7A", "Y7S"]
        assert all(v.comment == note and v.source_annotation.source == VariantSource.experimental for v in variants)
        assert all(v.effect_annotation.effect == VariantEffect.detrimental for v in variants)
    assert parse_variants(
        variant_classifier=_fake_classifier,
        uniprot_feature=UniProtFeature(type="MUTAGEN", start=7, end=8, description="YY->AA: x"),
    ) == []
    assert parse_variants(
        variant_classifier=_fake_classifier,
        uniprot_feature=UniProtFeature(type="HELIX", start=7, end=7, description="Y->A"),
    ) == []
