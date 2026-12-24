#!/usr/bin/env python3
"""Report learning-content coverage for every language pair.

Reads the repository data directories without modifying anything:

- data/cours/<src>_<dst>/            course texts
- data/curriculum/<src>_<dst>.json   curriculum manifests
- data/exercises/<src>_<dst>/        exercise banks
- data/fiches/lesson_<src>_<dst>_*.json  handcrafted lesson sheets

Usage:
    python tools/content_coverage_report.py
    python tools/content_coverage_report.py --pair fr_es --verbose
    python tools/content_coverage_report.py --json
    python tools/content_coverage_report.py --strict
"""

from __future__ import annotations

import argparse
import json
import sys
from dataclasses import dataclass, field
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


@dataclass
class PairReport:
    pair: str
    course_files: list[str] = field(default_factory=list)
    curriculum_lessons: int = 0
    exercise_files: int = 0
    lesson_sheet_files: int = 0
    status: str = "missing"
    missing_courses: list[str] = field(default_factory=list)
    missing_exercises: list[str] = field(default_factory=list)
    missing_sheets: list[str] = field(default_factory=list)
    unreferenced_courses: list[str] = field(default_factory=list)

    @property
    def missing_total(self) -> int:
        return (
            len(self.missing_courses)
            + len(self.missing_exercises)
            + len(self.missing_sheets)
            + len(self.unreferenced_courses)
        )

    def to_dict(self) -> dict:
        return {
            "pair": self.pair,
            "status": self.status,
            "course_files": len(self.course_files),
            "curriculum_lessons": self.curriculum_lessons,
            "exercise_files": self.exercise_files,
            "lesson_sheet_files": self.lesson_sheet_files,
            "missing_courses": self.missing_courses,
            "missing_exercises": self.missing_exercises,
            "missing_sheets": self.missing_sheets,
            "unreferenced_courses": self.unreferenced_courses,
            "missing_total": self.missing_total,
        }


def _load_json(path: Path) -> dict:
    if not path.is_file():
        return {}
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
    except json.JSONDecodeError:
        return {}
    return data if isinstance(data, dict) else {}


def _discover_pairs(data_root: Path) -> list[str]:
    pairs: set[str] = set()
    cours_root = data_root / "cours"
    if cours_root.is_dir():
        for child in cours_root.iterdir():
            if child.is_dir() and "_" in child.name:
                pairs.add(child.name)
    curriculum_root = data_root / "curriculum"
    if curriculum_root.is_dir():
        for path in curriculum_root.glob("*.json"):
            if "_" in path.stem:
                pairs.add(path.stem)
    exercise_root = data_root / "exercises"
    if exercise_root.is_dir():
        for child in exercise_root.iterdir():
            if child.is_dir() and "_" in child.name:
                pairs.add(child.name)
    return sorted(pairs)


def build_pair_report(data_root: Path, pair: str) -> PairReport:
    report = PairReport(pair=pair)
    course_root = data_root / "cours" / pair
    exercise_root = data_root / "exercises" / pair
    curriculum_path = data_root / "curriculum" / f"{pair}.json"
    fiches_root = data_root / "fiches"

    if course_root.is_dir():
        report.course_files = sorted(
            path.relative_to(course_root).as_posix()
            for path in course_root.rglob("*.txt")
        )
    if exercise_root.is_dir():
        report.exercise_files = len(list(exercise_root.rglob("*.json")))
    if fiches_root.is_dir():
        report.lesson_sheet_files = len(
            list(fiches_root.rglob(f"lesson_{pair}_*.json"))
        )

    curriculum = _load_json(curriculum_path)
    units = curriculum.get("units", [])
    if not isinstance(units, list):
        units = []
    lessons: list[dict] = []
    for unit in units:
        if not isinstance(unit, dict):
            continue
        raw_lessons = unit.get("lessons", [])
        if isinstance(raw_lessons, list):
            for lesson in raw_lessons:
                if isinstance(lesson, dict):
                    lessons.append(lesson)

    report.curriculum_lessons = len(lessons)
    referenced_courses: set[str] = set()
    for lesson in lessons:
        lesson_id = str(lesson.get("id", "?"))
        course = str(lesson.get("course", ""))
        if course:
            referenced_courses.add(course)
            if not (course_root / course).is_file():
                report.missing_courses.append(course)

        exercise = str(lesson.get("exercises", ""))
        if not exercise:
            report.missing_exercises.append(f"{lesson_id} (no exercise path)")
        elif not (exercise_root / exercise).is_file():
            report.missing_exercises.append(exercise)

        sheet = str(lesson.get("sheet", ""))
        if not sheet:
            report.missing_sheets.append(f"{lesson_id} (no sheet)")
        elif not (fiches_root / sheet).is_file() and not any(
            candidate.name == Path(sheet).name
            for candidate in fiches_root.rglob(Path(sheet).name)
        ):
            report.missing_sheets.append(sheet)

    report.unreferenced_courses = sorted(
        course for course in report.course_files if course not in referenced_courses
    )

    if report.course_files and not curriculum:
        report.status = "legacy"
    elif not report.course_files and not curriculum:
        report.status = "missing"
    elif report.missing_total == 0:
        report.status = "complete"
    else:
        report.status = "in-progress"
    return report


def build_report(root: Path = ROOT) -> list[PairReport]:
    data_root = root / "data"
    return [
        build_pair_report(data_root, pair)
        for pair in _discover_pairs(data_root)
    ]


def print_table(reports: list[PairReport], verbose: bool) -> None:
    headers = [
        "Pair",
        "Status",
        "Courses",
        "Curriculum",
        "Exercises",
        "Sheets",
        "Missing",
    ]
    rows = []
    for report in reports:
        rows.append([
            report.pair,
            report.status,
            str(len(report.course_files)),
            str(report.curriculum_lessons),
            str(report.exercise_files),
            str(report.lesson_sheet_files),
            str(report.missing_total),
        ])
    widths = [len(header) for header in headers]
    for row in rows:
        for index, value in enumerate(row):
            widths[index] = max(widths[index], len(value))
    line_format = "  ".join(f"{{:<{width}}}" for width in widths)
    print(line_format.format(*headers))
    print("  ".join("-" * width for width in widths))
    for row in rows:
        print(line_format.format(*row))
    if not verbose:
        return
    for report in reports:
        if report.missing_total == 0:
            continue
        print(f"\n[{report.pair}]")
        sections = [
            ("Unreferenced courses", report.unreferenced_courses),
            ("Missing courses", report.missing_courses),
            ("Missing exercises", report.missing_exercises),
            ("Missing sheets", report.missing_sheets),
        ]
        for title, values in sections:
            if not values:
                continue
            print(f"  {title} ({len(values)}):")
            for value in values[:20]:
                print(f"    - {value}")
            if len(values) > 20:
                print(f"    ... and {len(values) - 20} more")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--pair", help="only report one pair, e.g. fr_es")
    parser.add_argument("--json", action="store_true", help="output JSON")
    parser.add_argument(
        "--verbose",
        action="store_true",
        help="list missing/unreferenced items per pair",
    )
    parser.add_argument(
        "--strict",
        action="store_true",
        help="return exit code 1 when any reported pair is not complete",
    )
    args = parser.parse_args()

    reports = build_report()
    if args.pair:
        reports = [report for report in reports if report.pair == args.pair]
        if not reports:
            print(f"Pair not found: {args.pair}", file=sys.stderr)
            return 2

    if args.json:
        print(json.dumps([report.to_dict() for report in reports], indent=2))
    else:
        print_table(reports, args.verbose)

    if args.strict and any(report.status != "complete" for report in reports):
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
