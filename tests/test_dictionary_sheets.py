"""Integrity tests for the static dictionary sheets."""

from __future__ import annotations

import json
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parent.parent
FICHES = ROOT / "data" / "fiches"
PAIRS = ["en_fr", "fr_en", "fr_de", "de_fr"]
CHUNKS = range(1, 11)
MAX_ELEMENTS = 1000


def _load(path: Path) -> dict:
    with path.open(encoding="utf-8") as f:
        return json.load(f)


def _path(pair: str, chunk: int) -> Path:
    return FICHES / f"dictionary_{pair}_{chunk:02d}.json"


@pytest.mark.parametrize("pair", PAIRS)
@pytest.mark.parametrize("chunk", CHUNKS)
def test_dictionary_sheet_schema(pair: str, chunk: int) -> None:
    path = _path(pair, chunk)
    assert path.exists(), f"missing {path.name}"
    sheet = _load(path)

    assert sheet["schema"] == 2
    assert sheet["id"] == f"dictionary_{pair}_{chunk:02d}"
    assert sheet["langs"] == pair.split("_")
    assert sheet["is_dictionary"] is True
    assert sheet["dictionary_pair"] == pair
    assert sheet["dictionary_chunk"] == chunk
    assert sheet["source"] == "WikDict"
    assert sheet["source_license"] == "CC BY-SA 4.0"

    src, dst = sheet["langs"]
    elements = sheet["elements"]
    assert 1 <= len(elements) <= MAX_ELEMENTS, f"{path.name}: too many elements"
    assert sheet["dictionary_rank_start"] == (chunk - 1) * MAX_ELEMENTS + 1
    assert sheet["dictionary_rank_end"] == sheet["dictionary_rank_start"] + len(elements) - 1

    for element_id, element in elements.items():
        assert element_id.startswith("entry_")
        assert isinstance(element["importance"], dict)
        assert element[src] and all(isinstance(word, str) and word for word in element[src])
        assert element[dst] and all(isinstance(word, str) and word for word in element[dst])


def test_dictionary_sheets_are_complete() -> None:
    paths = sorted(FICHES.glob("dictionary_*.json"))
    assert len(paths) == len(PAIRS) * len(CHUNKS) == 40

    ids = set()
    total = 0
    for path in paths:
        sheet = _load(path)
        assert sheet["id"] not in ids, f"duplicate id {sheet['id']}"
        ids.add(sheet["id"])
        total += len(sheet["elements"])

    assert total == 40_000
