#!/usr/bin/env python3
"""Build the fr -> ja curriculum and exercise banks from existing course texts."""

from __future__ import annotations

import argparse
import copy
import json
import re
from pathlib import Path

try:
    from fr_jp_debutant_content import BEGINNER_LESSONS, BEGINNER_UNIT
    from fr_jp_manual_pairs import MANUAL_PAIRS
except ModuleNotFoundError:  # when run as ``python -m tools.build_fr_jp_content``
    from tools.fr_jp_debutant_content import BEGINNER_LESSONS, BEGINNER_UNIT
    from tools.fr_jp_manual_pairs import MANUAL_PAIRS

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "data"
COURSES = DATA / "cours" / "fr_jp"
EXERCISES = DATA / "exercises" / "fr_jp"
CURRICULUM = DATA / "curriculum" / "fr_jp.json"

MAX_EXERCISES_PER_LESSON = 12

UNITS = [
    ("Debutant", BEGINNER_UNIT["id"], BEGINNER_UNIT["title"], BEGINNER_UNIT["description"]),
    ("Adjectifs", "u1_adjectifs", "Adjectifs japonais", "Adjectifs en i, en na et conjugaison."),
    ("Ecriture", "u2_ecriture", "Écriture", "Hiragana, katakana, kanji, radicaux, JLPT et romaji."),
    ("Prononciation", "u3_prononciation", "Prononciation", "Sons de base, sons combinés, sons longs et accent tonique."),
    ("Grammaire", "u4_grammaire", "Grammaire", "Particules, structure de base, formes avancées et temps."),
    ("Parties_du_Discours", "u5_parties_du_discours", "Parties du discours", "Adjectifs, adverbes, compteurs, noms, pronoms et verbes."),
    ("Verbes_et_Temps", "u6_verbes_et_temps", "Verbes et temps", "Aspects, conjugaisons, formes verbales et modalités."),
    ("Culture", "u7_culture", "Culture japonaise", "Étiquette, fêtes traditionnelles et histoire de la langue."),
    ("Expressions_Idiomatiques", "u8_expressions_idiomatiques", "Expressions idiomatiques", "Expressions courantes, proverbes et yojijukugo."),
]


BEGINNER_LESSON_ROWS = [
    (
        BEGINNER_UNIT["id"],
        lesson["id"],
        lesson["title"],
        lesson["course"],
    )
    for lesson in BEGINNER_LESSONS
]
BEGINNER_EXERCISES = {
    lesson["id"]: {
        "schema": 1,
        "lesson": lesson["id"],
        "src": "fr",
        "dst": "jp",
        "title": f"{lesson['title']} — exercices",
        "subtopics": lesson["subtopics"],
    }
    for lesson in BEGINNER_LESSONS
}


def discover_lessons() -> list[tuple[str, str, str, str]]:
    rows: list[tuple[str, str, str, str]] = list(BEGINNER_LESSON_ROWS)
    for folder, unit_id, _title, _desc in UNITS:
        if folder == "Debutant":
            continue
        root = COURSES / folder
        if not root.is_dir():
            continue
        for path in sorted(root.rglob("*.txt")):
            relative = path.relative_to(COURSES).as_posix()
            slug = relative[:-4].lower().replace("/", "_").replace(" ", "_").replace("-", "_")
            lesson_id = f"l_jp_{slug}"
            title = path.stem.replace("_", " ").strip()
            rows.append((unit_id, lesson_id, title, relative))
    return rows


def strip_bbcode(text: str) -> str:
    return re.sub(r"\[/?[^\]]+\]", "", text).replace("\u00a0", " ")


def clean_text(text: str) -> str:
    cleaned = strip_bbcode(text)
    cleaned = re.sub(r"\s+", " ", cleaned).strip()
    cleaned = re.sub(r"^(?:Ex\s*:|Exemple\s*:|Example\s*:)\s*", "", cleaned, flags=re.IGNORECASE)
    cleaned = re.sub(r"^[•\-–—]\s*", "", cleaned)
    cleaned = re.sub(r"^\d+(?:\.\d+)*\s*[-–—]\s*", "", cleaned)
    cleaned = re.sub(r"\s*-\s*(COD|COI|sujet|objet)\s*$", "", cleaned, flags=re.IGNORECASE)
    cleaned = re.sub(r"\s*\.?\s*\([^()]*\)\s*$", "", cleaned)
    return cleaned.strip().strip(" .,;:")


def valid_pair(source: str, target: str) -> tuple[str, str] | None:
    source = clean_text(source)
    target = clean_text(target)
    if not source or not target:
        return None
    if source.lower() == target.lower():
        return None
    if len(source) < 2 or len(target) < 1:
        return None
    if len(source) > 180 or len(target) > 180:
        return None
    for text in (source, target):
        if any(token in text for token in ("__________", "=>", "->", "→")):
            return None
        if "prononciation" in text.lower():
            return None
        if "exemple" in text.lower():
            return None
        if text.lower() in {"ex", "ex :", "ex:"}:
            return None
        if text.startswith("[") or text.endswith("]"):
            return None
    if source.count("(") != source.count(")") or target.count("(") != target.count(")"):
        return None
    return source, target


def extract_pairs(course_path: Path) -> list[tuple[str, str]]:
    text = course_path.read_text(encoding="utf-8")
    pairs: list[tuple[str, str]] = []

    def add(target: str, source: str) -> None:
        pair = valid_pair(source, target)
        if pair is not None and pair not in pairs:
            pairs.append(pair)

    for match in re.finditer(
        r"\[color=#?(?:0000FF|blue)\](.*?)\[/color\]\s*"
        r"\[color=#?(?:008000|green)\][\(\[]?(.*?)[\)\]]?\[/color\]",
        text,
        re.DOTALL | re.IGNORECASE,
    ):
        add(match.group(1), match.group(2))

    for match in re.finditer(
        r"\[color=#?(?:0000FF|blue)\](.*?)\[/color\]",
        text,
        re.DOTALL | re.IGNORECASE,
    ):
        inner = strip_bbcode(match.group(1)).strip()
        inline = re.match(
            r"^(?:Ex\s*:\s*)?(.*?)\s*\(([^()]*)\)\s*$",
            inner,
            re.DOTALL | re.IGNORECASE,
        )
        if inline:
            add(inline.group(1), inline.group(2))

    for block in re.findall(r"\[code\](.*?)\[/code\]", text, re.DOTALL | re.IGNORECASE):
        for raw_line in block.splitlines():
            line = raw_line.strip()
            if not line:
                continue
            match = re.search(
                r"^(.*?)\[color=#?(?:008000|green)\][\(\[]?(.*?)[\)\]]?\[/color\]",
                line,
                re.DOTALL | re.IGNORECASE,
            )
            if match:
                add(match.group(1), match.group(2))
                continue
            if "=" in line and "[color" not in line:
                left, right = line.split("=", 1)
                add(left, right)
    return pairs


def lesson_pairs(lesson_id: str, course: str) -> list[tuple[str, str]]:
    if lesson_id in MANUAL_PAIRS:
        pairs = []
        for source, target in MANUAL_PAIRS[lesson_id]:
            pair = valid_pair(source, target)
            if pair is not None and pair not in pairs:
                pairs.append(pair)
        return pairs
    course_path = COURSES / course
    if not course_path.is_file():
        raise SystemExit(f"missing course: {course_path}")
    return extract_pairs(course_path)


def make_exercise_file(lesson_id: str, title: str, course: str) -> dict:
    if lesson_id in BEGINNER_EXERCISES:
        payload = copy.deepcopy(BEGINNER_EXERCISES[lesson_id])
        for subtopic_index, subtopic in enumerate(
            payload["subtopics"],
            start=1,
        ):
            for exercise_index, exercise in enumerate(
                subtopic["exercises"],
                start=1,
            ):
                exercise["id"] = (
                    f"{lesson_id}_s{subtopic_index:02d}_ex{exercise_index:02d}"
                )
        return payload
    pairs = lesson_pairs(lesson_id, course)
    if not pairs:
        raise SystemExit(f"{lesson_id}: no usable French/Japanese pairs")
    selected = pairs[:MAX_EXERCISES_PER_LESSON]
    exercises = []
    for index, (source, target) in enumerate(selected, start=1):
        exercises.append({
            "id": f"{lesson_id}_ex_{index:02d}",
            "type": "typing",
            "prompt": source,
            "answer": [target],
            "explanation": "Traduire en japonais.",
        })
    return {
        "schema": 1,
        "lesson": lesson_id,
        "src": "fr",
        "dst": "jp",
        "title": f"{title} — exercices",
        "subtopics": [{
            "id": f"{lesson_id}_sub_01",
            "title": "Traductions et exemples",
            "exercises": exercises,
        }],
    }


def build_curriculum(lessons: list[tuple[str, str, str, str]]) -> dict:
    units_by_id = {
        unit_id: {"id": unit_id, "title": title, "description": desc, "lessons": []}
        for _folder, unit_id, title, desc in UNITS
    }
    previous_lesson_id = ""
    for unit_id, lesson_id, title, course in lessons:
        lesson = {
            "id": lesson_id,
            "title": title,
            "course": course,
            "exercises": Path(course).with_suffix(".json").as_posix(),
            "prerequisites": [previous_lesson_id] if previous_lesson_id else [],
        }
        sheet_path = DATA / "fiches" / f"lesson_fr_jp_{lesson_id}.json"
        if sheet_path.is_file():
            lesson["sheet"] = sheet_path.name
        units_by_id[unit_id]["lessons"].append(lesson)
        previous_lesson_id = lesson_id
    return {
        "schema": 1,
        "src": "fr",
        "dst": "jp",
        "units": [units_by_id[unit_id] for _folder, unit_id, _title, _desc in UNITS],
    }


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true", help="write files")
    args = parser.parse_args()

    lessons = discover_lessons()
    exercise_files: dict[str, dict] = {}
    for _unit_id, lesson_id, title, course in lessons:
        exercise_files[lesson_id] = make_exercise_file(lesson_id, title, course)

    curriculum = build_curriculum(lessons)
    print(f"{len(lessons)} lessons in {len(UNITS)} units")
    for _unit_id, lesson_id, title, course in lessons:
        del title
        if lesson_id in BEGINNER_EXERCISES:
            count = sum(
                len(subtopic["exercises"])
                for subtopic in BEGINNER_EXERCISES[lesson_id]["subtopics"]
            )
            print(f"  {lesson_id}: manual beginner exercises ({count})")
            continue
        pairs = lesson_pairs(lesson_id, course)
        print(f"  {lesson_id}: {len(pairs)} pairs, {min(len(pairs), MAX_EXERCISES_PER_LESSON)} exercises")

    if not args.apply:
        print("\nDry run. Use --apply to write files.")
        return 0

    for _unit_id, lesson_id, title, course in lessons:
        del title
        path = EXERCISES / Path(course).with_suffix(".json")
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(
            json.dumps(exercise_files[lesson_id], ensure_ascii=False, indent="\t") + "\n",
            encoding="utf-8",
        )

    CURRICULUM.parent.mkdir(parents=True, exist_ok=True)
    CURRICULUM.write_text(
        json.dumps(curriculum, ensure_ascii=False, indent="\t") + "\n",
        encoding="utf-8",
    )
    print(f"\nwrote {CURRICULUM.relative_to(ROOT)} and {len(lessons)} exercise files")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
