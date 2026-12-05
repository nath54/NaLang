"""Tests for the sheet migration tool (tools/migrate_fiches.py)."""

from __future__ import annotations

import json
from pathlib import Path

import pytest

from tools.migrate_fiches import (
    DEFAULT_IMPORTANCE,
    SCHEMA_VERSION,
    _normalize_importance,
    migrate,
)


def _write_sheet(tmp_path: Path, data: dict) -> Path:
    path = tmp_path / "animaux.json"
    path.write_text(json.dumps(data, ensure_ascii=False), encoding="utf-8")
    return path


def test_normalize_importance_keeps_dict() -> None:
    assert _normalize_importance({"importance": {"default": 0.5, "es": 0.9}}) == {
        "default": 0.5,
        "es": 0.9,
    }


def test_normalize_importance_converts_number() -> None:
    assert _normalize_importance({"importance": 0.3}) == {"default": 0.3}


def test_normalize_importance_defaults_when_missing() -> None:
    assert _normalize_importance({}) == {"default": DEFAULT_IMPORTANCE}


def test_migrate_v1_sheet(tmp_path: Path) -> None:
    path = _write_sheet(
        tmp_path,
        {
            "name": {"fr": "Les animaux", "en": "Animals"},
            "langs": ["fr", "en"],
            "elements": [
                {"fr": ["chat"], "en": ["cat"]},
                {"fr": ["chien"], "en": ["dog"], "importance": 0.8},
            ],
        },
    )

    assert migrate(path) is True

    migrated = json.loads(path.read_text(encoding="utf-8"))
    assert migrated["schema"] == SCHEMA_VERSION
    assert migrated["id"] == "animaux"
    assert migrated["name"] == {"fr": "Les animaux", "en": "Animals"}
    assert migrated["langs"] == ["fr", "en"]
    assert isinstance(migrated["elements"], dict)
    assert len(migrated["elements"]) == 2

    elements = list(migrated["elements"].values())
    assert elements[0]["fr"] == ["chat"]
    assert elements[0]["importance"] == {"default": DEFAULT_IMPORTANCE}
    assert elements[1]["en"] == ["dog"]
    assert elements[1]["importance"] == {"default": 0.8}


def test_migrate_is_idempotent(tmp_path: Path) -> None:
    path = _write_sheet(
        tmp_path,
        {"elements": [{"fr": ["chat"], "en": ["cat"]}]},
    )

    assert migrate(path) is True
    first_ids = set(json.loads(path.read_text(encoding="utf-8"))["elements"].keys())

    assert migrate(path) is False
    second_ids = set(json.loads(path.read_text(encoding="utf-8"))["elements"].keys())

    assert first_ids == second_ids


def test_migrate_rejects_invalid_elements(tmp_path: Path) -> None:
    path = _write_sheet(tmp_path, {"elements": "not-a-list"})
    with pytest.raises(ValueError):
        migrate(path)
