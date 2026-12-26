"""Integrity tests for the shipped JSON content under data/."""

from __future__ import annotations

import json
import re
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parent.parent
DATA = ROOT / "data"

PAIRS = [("fr", "de"), ("en", "fr"), ("fr", "es"), ("fr", "en"), ("fr", "kr"), ("fr", "cn"), ("fr", "jp"), ("de", "fr"), ("fr", "it")]
FICHE_FILES = sorted((DATA / "fiches").rglob("*.json"))
LESSON_SHEET_FILES = sorted((DATA / "fiches").rglob("lesson_*.json"))
PAIR_VOCAB_SHEETS = sorted(
    path
    for pattern in (
        "100_verbes_fr_*.json",
        "100_noms_fr_*.json",
        "100_adjectifs_fr_*.json",
    )
    for path in (DATA / "fiches").rglob(pattern)
)
COURSE_FILES = sorted(
    path
    for src, dst in PAIRS
    for path in (DATA / "cours" / f"{src}_{dst}").rglob("*.txt")
)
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
        word_langs = [key for key in element if key not in {"importance", "frequency", "difficulty"}]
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


@pytest.mark.parametrize("path", FICHE_FILES, ids=lambda p: p.name)
def test_difficulty_score_schema(path: Path) -> None:
    fiche = _load(path)
    for element_id, element in fiche["elements"].items():
        if "difficulty" not in element:
            continue
        difficulty = element["difficulty"]
        if difficulty == "unknown":
            continue
        assert type(difficulty) is int, (
            f"{path.name}/{element_id}: difficulty must be an integer or unknown"
        )
        assert 0 <= difficulty <= 100, (
            f"{path.name}/{element_id}: difficulty out of range ({difficulty})"
        )


@pytest.mark.parametrize("path", LESSON_SHEET_FILES, ids=lambda p: p.name)
def test_lesson_sheet_schema(path: Path) -> None:
    fiche = _load(path)

    lesson = fiche.get("lesson")
    assert isinstance(lesson, str) and lesson, f"{path.name}: missing lesson id"
    pair = fiche.get("curriculum")
    assert pair in {f"{src}_{dst}" for src, dst in PAIRS}, f"{path.name}: wrong curriculum"
    src, dst = pair.split("_")
    assert path.name == f"lesson_{pair}_{lesson}.json", f"{path.name}: filename/lesson mismatch"
    assert len(fiche["elements"]) >= 8, f"{path.name}: fewer than 8 elements"
    for element_id, element in fiche["elements"].items():
        assert element.get(src), f"{path.name}/{element_id}: missing {src}"
        assert element.get(dst), f"{path.name}/{element_id}: missing {dst}"


@pytest.mark.parametrize("path", LESSON_SHEET_FILES, ids=lambda p: p.name)
def test_lesson_sheet_target_name(path: Path) -> None:
    fiche = _load(path)
    src, dst = fiche["curriculum"].split("_")
    names = fiche["name"]
    assert names.get(src), f"{path.name}: missing source name"
    assert names.get(dst), f"{path.name}: missing target name"
    assert names[dst] != names[src], f"{path.name}: target name is still the source title"


@pytest.mark.parametrize("path", LESSON_SHEET_FILES, ids=lambda p: p.name)
def test_lesson_sheet_prompts_are_unambiguous(path: Path) -> None:
    fiche = _load(path)
    src, dst = fiche["curriculum"].split("_")
    by_source: dict[str, set[str]] = {}
    for element in fiche["elements"].values():
        for source_word, target_word in zip(element.get(src, []), element.get(dst, [])):
            by_source.setdefault(source_word, set()).add(target_word)
    ambiguous = {
        source_word: sorted(target_word)
        for source_word, target_word in by_source.items()
        if len(target_word) > 1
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
    ids=lambda p: p.relative_to(DATA / "cours").as_posix(),
)
def test_every_course_has_matching_exercise(path: Path) -> None:
    pair = path.relative_to(DATA / "cours").parts[0]
    relative = path.relative_to(DATA / "cours" / pair).with_suffix(".json")
    exercise = DATA / "exercises" / pair / relative
    assert exercise.exists(), f"{path.relative_to(DATA)}: missing {exercise.relative_to(DATA)}"


@pytest.mark.parametrize("pair", PAIRS, ids=lambda p: f"{p[0]}_{p[1]}")
def test_all_courses_are_referenced_by_curriculum(pair: tuple[str, str]) -> None:
    src, dst = pair
    curriculum = _load(DATA / "curriculum" / f"{src}_{dst}.json")
    referenced = {
        lesson["course"]
        for unit in curriculum["units"]
        for lesson in unit["lessons"]
    }
    course_root = DATA / "cours" / f"{src}_{dst}"
    missing = [
        path.relative_to(course_root).as_posix()
        for path in course_root.rglob("*.txt")
        if path.relative_to(course_root).as_posix() not in referenced
    ]
    assert not missing, f"courses missing from {src}_{dst} curriculum: {missing}"


@pytest.mark.parametrize("path", CURRICULUM_FILES, ids=lambda p: p.name)
def test_curriculum_lesson_difficulty(path: Path) -> None:
    curriculum = _load(path)
    lessons = [
        lesson
        for unit in curriculum["units"]
        for lesson in unit["lessons"]
    ]
    assert lessons, f"{path.name}: no lessons"
    values = []
    for lesson in lessons:
        difficulty = lesson.get("difficulty")
        if difficulty == "unknown":
            continue
        assert type(difficulty) is int, (
            f"{path.name}/{lesson.get('id')}: lesson difficulty must be an integer or unknown"
        )
        assert 0 <= difficulty <= 100, (
            f"{path.name}/{lesson.get('id')}: lesson difficulty out of range ({difficulty})"
        )
        values.append(difficulty)
    assert values, f"{path.name}: no scored lesson difficulty"
    assert min(values) <= 15, f"{path.name}: no A1 lesson difficulty"
    assert max(values) >= 31, f"{path.name}: no B1+ lesson difficulty"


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
            fiches_root = DATA / "fiches"
            assert (fiches_root / sheet).exists() or any(
                candidate.name == Path(sheet).name
                for candidate in fiches_root.rglob(Path(sheet).name)
            ), f"{path.name}/{lesson['id']}: missing sheet {sheet}"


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


def test_fiche_filenames_are_unique() -> None:
    seen: dict[str, str] = {}
    for path in FICHE_FILES:
        previous = seen.get(path.name)
        assert previous is None, (
            f"duplicate fiche filename {path.name!r}: {previous} and {path}"
        )
        seen[path.name] = path.relative_to(DATA).as_posix()


def test_data_paths_are_portable() -> None:
    """Every shipped path must be ASCII, without spaces or apostrophes."""
    for path in DATA.rglob("*"):
        relative = path.relative_to(DATA).as_posix()
        assert relative.isascii(), f"non-ASCII path: {relative}"
        assert " " not in relative, f"space in path: {relative}"
        assert "'" not in relative, f"apostrophe in path: {relative}"

@pytest.mark.parametrize("path", PAIR_VOCAB_SHEETS, ids=lambda p: p.name)
def test_pair_vocab_sheets_have_no_duplicates(path: Path) -> None:
    fiche = _load(path)
    langs = fiche.get("langs")
    assert isinstance(langs, list) and len(langs) == 2, (
        f"{path.name}: expected exactly two languages"
    )
    elements = fiche.get("elements", {})
    assert len(elements) == 100, f"{path.name}: expected 100 words"
    seen_by_lang: dict[str, dict[str, str]] = {lang: {} for lang in langs}
    for element_id, element in elements.items():
        for lang in langs:
            words = element.get(lang)
            assert isinstance(words, list) and len(words) == 1, (
                f"{path.name}/{element_id}: expected one {lang} word"
            )
            word = words[0]
            assert isinstance(word, str) and word.strip(), (
                f"{path.name}/{element_id}: empty {lang} word"
            )
            previous = seen_by_lang[lang].get(word)
            assert previous is None, (
                f"{path.name}: duplicate {lang} word {word!r} in "
                f"{previous} and {element_id}"
            )
            seen_by_lang[lang][word] = element_id

