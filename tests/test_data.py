"""Integrity tests for the shipped JSON content under data/."""

from __future__ import annotations

import json
import re
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parent.parent
DATA = ROOT / "data"

FICHE_FILES = sorted((DATA / "fiches").glob("*.json"))
LESSON_SHEET_FILES = sorted((DATA / "fiches").glob("lesson_fr_de_*.json"))
COURSE_FILES = sorted((DATA / "cours" / "fr_de").rglob("*.txt"))
DISCUSSION_FILES = sorted((DATA / "discussions").glob("*.json"))
CURRICULUM_FILES = sorted((DATA / "curriculum").glob("*.json"))
EXERCISE_FILES = sorted((DATA / "exercises").rglob("*.json"))

KNOWN_BBCODE_TAGS = {
    "b",
    "i",
    "u",
    "s",
    "code",
    "center",
    "indent",
    "left",
    "right",
    "fill",
    "url",
    "img",
    "font",
    "table",
    "cell",
    "ul",
    "ol",
    "p",
    "br",
    "hr",
    "quote",
    "bgcolor",
    "fgcolor",
    "font_size",
    "color",
    "wave",
    "tornado",
    "shake",
    "fade",
    "rainbow",
    "pulse",
    "char",
    "lang",
}


def _load(path: Path) -> dict:
    with path.open(encoding="utf-8") as f:
        return json.load(f)


@pytest.mark.parametrize("path", FICHE_FILES, ids=lambda p: p.name)
def test_fiche_schema(path: Path) -> None:
    fiche = _load(path)

    assert fiche.get("schema") == 2, f"{path.name}: expected schema 2"
    assert isinstance(fiche.get("id"), str) and fiche["id"], f"{path.name}: missing id"
    assert isinstance(fiche.get("name"), dict), f"{path.name}: 'name' must be a dict"
    assert isinstance(fiche.get("langs"), list), f"{path.name}: 'langs' must be a list"
    assert isinstance(fiche.get("elements"), dict), f"{path.name}: 'elements' must be a dict"
    assert fiche["elements"], f"{path.name}: no elements"

    langs = set(fiche["langs"])
    for element_id, element in fiche["elements"].items():
        assert isinstance(element, dict), f"{path.name}/{element_id}: element must be a dict"
        importance = element.get("importance")
        assert isinstance(importance, (dict, int, float)), (
            f"{path.name}/{element_id}: bad importance {importance!r}"
        )
        word_langs = [key for key in element if key not in {"importance", "frequency"}]
        assert word_langs, f"{path.name}/{element_id}: no words"
        assert all(isinstance(element[key], list) for key in word_langs), (
            f"{path.name}/{element_id}: words must be lists"
        )
        assert any(element[key] for key in word_langs), (
            f"{path.name}/{element_id}: all word lists are empty"
        )
        assert any(key in langs for key in word_langs), (
            f"{path.name}/{element_id}: no word in a declared lang {sorted(langs)}"
        )


@pytest.mark.parametrize("path", LESSON_SHEET_FILES, ids=lambda p: p.name)
def test_lesson_sheet_schema(path: Path) -> None:
    fiche = _load(path)

    lesson = fiche.get("lesson")
    assert isinstance(lesson, str) and lesson, f"{path.name}: missing lesson id"
    assert path.name == f"lesson_fr_de_{lesson}.json", f"{path.name}: filename/lesson mismatch"
    assert fiche.get("curriculum") == "fr_de", f"{path.name}: wrong curriculum"
    assert len(fiche["elements"]) >= 8, f"{path.name}: fewer than 8 elements"
    for element_id, element in fiche["elements"].items():
        assert element.get("fr"), f"{path.name}/{element_id}: missing fr"
        assert element.get("de"), f"{path.name}/{element_id}: missing de"


@pytest.mark.parametrize("path", LESSON_SHEET_FILES, ids=lambda p: p.name)
def test_lesson_sheet_german_name(path: Path) -> None:
    fiche = _load(path)
    names = fiche["name"]
    assert names.get("fr"), f"{path.name}: missing French name"
    assert names.get("de"), f"{path.name}: missing German name"
    assert names["de"] != names["fr"], f"{path.name}: German name is still French"


@pytest.mark.parametrize("path", LESSON_SHEET_FILES, ids=lambda p: p.name)
def test_lesson_sheet_prompts_are_unambiguous(path: Path) -> None:
    fiche = _load(path)
    by_french: dict[str, set[str]] = {}
    for element in fiche["elements"].values():
        for french, german in zip(element.get("fr", []), element.get("de", [])):
            by_french.setdefault(french, set()).add(german)
    ambiguous = {
        french: sorted(german)
        for french, german in by_french.items()
        if len(german) > 1
    }
    assert not ambiguous, f"{path.name}: ambiguous prompts {ambiguous}"


@pytest.mark.parametrize("path", COURSE_FILES, ids=lambda p: str(p.relative_to(DATA)))
def test_course_text_bbcode_tags(path: Path) -> None:
    text = path.read_text(encoding="utf-8")
    unknown: set[str] = set()
    for match in re.finditer(r"\[([^\]]*)\]", text):
        tag = match.group(1)
        base = tag.split("=", 1)[0].split(" ", 1)[0]
        if base.startswith("/"):
            base = base[1:]
        if base not in KNOWN_BBCODE_TAGS:
            unknown.add(match.group(0))
    assert not unknown, f"{path.name}: malformed BBCode tags {sorted(unknown)}"


@pytest.mark.parametrize("path", DISCUSSION_FILES, ids=lambda p: p.name)
def test_discussion_schema(path: Path) -> None:
    discussion = _load(path)

    assert isinstance(discussion.get("name"), dict), f"{path.name}: 'name' must be a dict"
    assert isinstance(discussion.get("langs"), list), f"{path.name}: 'langs' must be a list"
    assert isinstance(discussion.get("discussion"), dict), (
        f"{path.name}: 'discussion' must be a dict"
    )

    lines = discussion["discussion"]
    for lang in discussion["langs"]:
        assert isinstance(lines.get(lang), list), f"{path.name}: missing lines for {lang}"
        assert all(isinstance(line, str) for line in lines[lang]), (
            f"{path.name}: non-string line for {lang}"
        )
        assert lines[lang], f"{path.name}: no lines for {lang}"


@pytest.mark.parametrize(
    "path",
    COURSE_FILES,
    ids=lambda p: p.relative_to(DATA / "cours" / "fr_de").as_posix(),
)
def test_every_course_has_matching_exercise(path: Path) -> None:
    relative = path.relative_to(DATA / "cours" / "fr_de").with_suffix(".json")
    exercise = DATA / "exercises" / "fr_de" / relative
    assert exercise.exists(), f"{path.relative_to(DATA)}: missing {exercise.relative_to(DATA)}"


def test_all_courses_are_referenced_by_curriculum() -> None:
    curriculum = _load(DATA / "curriculum" / "fr_de.json")
    referenced = {
        lesson["course"]
        for unit in curriculum["units"]
        for lesson in unit["lessons"]
    }
    missing = [
        path.relative_to(DATA / "cours" / "fr_de").as_posix()
        for path in COURSE_FILES
        if path.relative_to(DATA / "cours" / "fr_de").as_posix() not in referenced
    ]
    assert not missing, f"courses missing from curriculum: {missing}"


@pytest.mark.parametrize("path", CURRICULUM_FILES, ids=lambda p: p.name)
def test_curriculum_references_existing_files(path: Path) -> None:
    curriculum = _load(path)
    src = curriculum["src"]
    dst = curriculum["dst"]
    pair = f"{src}_{dst}"

    lessons = [
        lesson
        for unit in curriculum["units"]
        for lesson in unit["lessons"]
    ]
    lesson_ids = {lesson["id"] for lesson in lessons}
    assert lesson_ids, f"{path.name}: no lessons"

    for lesson in lessons:
        assert lesson.get("id"), f"{path.name}: lesson without id"
        assert lesson.get("title"), f"{path.name}/{lesson['id']}: missing title"
        for key, base in (("course", "cours"), ("exercises", "exercises")):
            assert lesson.get(key), f"{path.name}/{lesson['id']}: missing {key}"
            assert "\\" not in lesson[key], (
                f"{path.name}/{lesson['id']}: {key} must use forward slashes"
            )
            target = DATA / base / pair / lesson[key]
            assert target.exists(), f"{path.name}/{lesson['id']}: missing {target}"
        for prerequisite in lesson.get("prerequisites", []):
            assert prerequisite in lesson_ids, (
                f"{path.name}/{lesson['id']}: unknown prerequisite {prerequisite}"
            )
        sheet = lesson.get("sheet")
        if sheet:
            assert "\\" not in sheet, (
                f"{path.name}/{lesson['id']}: sheet must use forward slashes"
            )
            assert (DATA / "fiches" / sheet).exists(), (
                f"{path.name}/{lesson['id']}: missing sheet {sheet}"
            )


@pytest.mark.parametrize("path", EXERCISE_FILES, ids=lambda p: str(p.relative_to(DATA)))
def test_exercise_schema(path: Path) -> None:
    exercise_file = _load(path)

    assert exercise_file.get("lesson"), f"{path.name}: missing lesson id"
    assert exercise_file.get("title"), f"{path.name}: missing title"
    assert isinstance(exercise_file.get("subtopics"), list), (
        f"{path.name}: 'subtopics' must be a list"
    )

    seen_ids: set[str] = set()
    for subtopic in exercise_file["subtopics"]:
        assert subtopic.get("id"), f"{path.name}: subtopic without id"
        assert isinstance(subtopic.get("exercises"), list), (
            f"{path.name}/{subtopic['id']}: 'exercises' must be a list"
        )
        assert subtopic["exercises"], f"{path.name}/{subtopic['id']}: no exercises"

        for exercise in subtopic["exercises"]:
            assert exercise.get("id"), f"{path.name}: exercise without id"
            assert exercise["id"] not in seen_ids, (
                f"{path.name}: duplicate exercise id {exercise['id']}"
            )
            seen_ids.add(exercise["id"])
            assert exercise.get("type") in {"mcq", "cloze", "typing"}, (
                f"{path.name}/{exercise['id']}: unknown type {exercise.get('type')!r}"
            )
            assert isinstance(exercise.get("prompt"), str) and exercise["prompt"], (
                f"{path.name}/{exercise['id']}: missing prompt"
            )
            if exercise["type"] == "cloze":
                translation = exercise.get("translation")
                assert isinstance(translation, str) and translation.strip(), (
                    f"{path.name}/{exercise['id']}: cloze without translation"
                )
                if translation != exercise["prompt"]:
                    assert "___" not in translation, (
                        f"{path.name}/{exercise['id']}: displayed translation must be complete"
                    )

            answer = exercise.get("answer")
            if exercise["type"] == "mcq":
                choices = exercise.get("choices")
                assert isinstance(choices, list) and choices, (
                    f"{path.name}/{exercise['id']}: mcq without choices"
                )
                assert isinstance(answer, int), (
                    f"{path.name}/{exercise['id']}: mcq answer must be an int"
                )
                assert 0 <= answer < len(choices), (
                    f"{path.name}/{exercise['id']}: mcq answer out of range"
                )
            else:
                assert isinstance(answer, list) and answer, (
                    f"{path.name}/{exercise['id']}: answer must be a non-empty list"
                )
                assert all(isinstance(item, str) for item in answer), (
                    f"{path.name}/{exercise['id']}: answer items must be strings"
                )


def test_data_paths_are_portable() -> None:
    """Every shipped path must be ASCII, without spaces or apostrophes."""
    for path in DATA.rglob("*"):
        relative = path.relative_to(DATA).as_posix()
        assert relative.isascii(), f"non-ASCII path: {relative}"
        assert " " not in relative, f"space in path: {relative}"
        assert "'" not in relative, f"apostrophe in path: {relative}"
