"""Integrity tests for the generated frequency-ranked dictionary packs."""

from __future__ import annotations

import gzip
import hashlib
import json
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parent.parent
PROCESSED = ROOT / "data" / "dictionary" / "processed"
INDEX_PATH = PROCESSED / "index.json"
PAIR_IDS = ["en_fr", "fr_en", "fr_de", "de_fr", "en_de", "de_en"]
LANGUAGES = ["en", "fr", "de"]


def _load_index() -> dict:
    with INDEX_PATH.open(encoding="utf-8") as f:
        return json.load(f)


def _sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def _iter_jsonl_gz(path: Path):
    with gzip.open(path, "rt", encoding="utf-8") as f:
        for line in f:
            if line.strip():
                yield json.loads(line)


def test_index_schema() -> None:
    index = _load_index()

    assert index["schema"] == 1
    assert index["levels"] == 20
    assert index["unseen_level"] == 21
    assert index["source_license"] == "CC BY-SA 4.0"
    assert index["frequency_seed"]
    assert set(index["corpora"]) == set(LANGUAGES)
    for lang in LANGUAGES:
        corpus = index["corpora"][lang]
        assert corpus["license"] == "CC BY 4.0"
        assert corpus["sentences"] > 0
        assert corpus["tokens"] > 0
        assert corpus["attribution"]


def test_index_files_and_checksums() -> None:
    index = _load_index()

    assert [pair["id"] for pair in index["pairs"]] == PAIR_IDS
    for pair in index["pairs"]:
        path = PROCESSED / pair["file"]
        assert path.exists(), f"missing {path}"
        assert path.stat().st_size == pair["size"]
        assert _sha256(path) == pair["sha256"], f"checksum mismatch: {path}"
        assert pair["entries"] > 0
        assert sum(pair["levels"].values()) == pair["entries"]
        assert set(pair["levels"]) == {str(level) for level in range(1, 22)}

    for lang in LANGUAGES:
        freq = index["frequencies"][lang]
        path = PROCESSED / freq["file"]
        assert path.exists(), f"missing {path}"
        assert path.stat().st_size == freq["size"]
        assert _sha256(path) == freq["sha256"], f"checksum mismatch: {path}"
        assert freq["entries"] > 0


@pytest.mark.parametrize("lang", LANGUAGES)
def test_frequency_tables_are_sorted_and_valid(lang: str) -> None:
    index = _load_index()
    path = PROCESSED / index["frequencies"][lang]["file"]

    previous_key = None
    seen_unseen = False
    count = 0
    for row in _iter_jsonl_gz(path):
        count += 1
        assert isinstance(row["word"], str) and row["word"]
        assert isinstance(row["tokens"], list) and row["tokens"]
        assert isinstance(row["frequency"], int) and row["frequency"] >= 0
        assert 1 <= row["level"] <= 21

        if row["level"] == 21:
            seen_unseen = True
            assert row["frequency"] == 0
            assert row["rank"] is None
        else:
            assert not seen_unseen, "seen word after unseen word"
            assert row["frequency"] > 0
            assert isinstance(row["rank"], int) and row["rank"] > 0

        key = (
            row["level"],
            row["rank"] if row["rank"] is not None else 10**18,
        )
        if previous_key is not None:
            assert key >= previous_key, f"{lang}: rows are not sorted at {row['word']}"
        previous_key = key

    assert count == index["frequencies"][lang]["entries"]


@pytest.mark.parametrize("pair_id", PAIR_IDS)
def test_pair_entries_have_required_fields(pair_id: str) -> None:
    index = _load_index()
    pair = next(item for item in index["pairs"] if item["id"] == pair_id)
    path = PROCESSED / pair["file"]

    previous_key = None
    count = 0
    for row in _iter_jsonl_gz(path):
        count += 1
        assert isinstance(row["lemma"], str) and row["lemma"]
        assert isinstance(row["pos"], str) and row["pos"]
        assert isinstance(row["normalized"], str)
        assert isinstance(row["frequency"], int) and row["frequency"] >= 0
        assert 1 <= row["level"] <= 21
        assert isinstance(row["translations"], list)
        assert isinstance(row["senses"], list)
        assert row["translations"], f"{pair_id}/{row['lemma']}: no translations"

        if row["level"] == 21:
            assert row["frequency"] == 0
            assert row["rank"] is None
        else:
            assert row["frequency"] > 0
            assert isinstance(row["rank"], int) and row["rank"] > 0

        key = (
            row["level"],
            row["rank"] if row["rank"] is not None else 10**18,
        )
        if previous_key is not None:
            assert key >= previous_key, f"{pair_id}: rows are not sorted"
        previous_key = key

        if count >= 500:
            break

    assert count == min(500, pair["entries"])
