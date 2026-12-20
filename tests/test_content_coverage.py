from __future__ import annotations

import json
from pathlib import Path

from tools.content_coverage_report import build_pair_report, build_report


def _write(path: Path, content: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(content, encoding="utf-8")


def test_report_detects_complete_and_legacy_pairs(tmp_path: Path) -> None:
    data = tmp_path / "data"
    _write(data / "cours" / "fr_de" / "Unit" / "Lesson.txt", "lesson")
    _write(data / "exercises" / "fr_de" / "Unit" / "Lesson.json", "{}")
    _write(data / "fiches" / "lesson_fr_de_l_lesson.json", "{}")
    _write(
        data / "curriculum" / "fr_de.json",
        json.dumps({
            "schema": 1,
            "src": "fr",
            "dst": "de",
            "units": [{
                "id": "u1",
                "title": "Unit",
                "lessons": [{
                    "id": "l_lesson",
                    "title": "Lesson",
                    "course": "Unit/Lesson.txt",
                    "exercises": "Unit/Lesson.json",
                    "sheet": "lesson_fr_de_l_lesson.json",
                }],
            }],
        }),
    )
    _write(data / "cours" / "fr_es" / "Grammar" / "Legacy.txt", "legacy")

    fr_de = build_pair_report(data, "fr_de")
    assert fr_de.status == "complete"
    assert fr_de.curriculum_lessons == 1
    assert fr_de.missing_total == 0

    fr_es = build_pair_report(data, "fr_es")
    assert fr_es.status == "legacy"
    assert fr_es.course_files == ["Grammar/Legacy.txt"]
    assert fr_es.unreferenced_courses == ["Grammar/Legacy.txt"]

    pairs = {report.pair for report in build_report(tmp_path)}
    assert {"fr_de", "fr_es"} <= pairs


def test_report_detects_missing_curriculum_assets(tmp_path: Path) -> None:
    data = tmp_path / "data"
    _write(data / "cours" / "en_fr" / "Lesson.txt", "lesson")
    _write(
        data / "curriculum" / "en_fr.json",
        json.dumps({
            "schema": 1,
            "src": "en",
            "dst": "fr",
            "units": [{
                "id": "u1",
                "title": "Unit",
                "lessons": [{
                    "id": "l_lesson",
                    "title": "Lesson",
                    "course": "Lesson.txt",
                    "exercises": "Lesson.json",
                    "sheet": "lesson_en_fr_l_lesson.json",
                }],
            }],
        }),
    )

    report = build_pair_report(data, "en_fr")
    assert report.status == "in-progress"
    assert report.missing_exercises == ["Lesson.json"]
    assert report.missing_sheets == ["lesson_en_fr_l_lesson.json"]
    assert report.missing_courses == []
    assert report.unreferenced_courses == []


def test_report_current_repository_has_no_russian_pair() -> None:
    pairs = {report.pair for report in build_report()}
    assert "fr_de" in pairs
    assert "en_fr" in pairs
    assert not any(pair.startswith("ru_") or pair.endswith("_ru") for pair in pairs)
