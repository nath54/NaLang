"""Tests for the BBCode course validator (data/verify_errors.py)."""

from __future__ import annotations

from pathlib import Path

import pytest

from data.verify_errors import (
    Error,
    ErrorDetection,
    TagError,
    exploration_and_detection,
    is_integer,
)


def _course(tmp_path: Path, text: str) -> Path:
    path = tmp_path / "course.txt"
    path.write_text(text, encoding="utf-8")
    return path


def _errors(text: str, tmp_path: Path) -> list[Error]:
    detector = ErrorDetection(_course(tmp_path, text))
    assert detector.detect() is True
    return detector.error_list


def test_valid_bbcode_has_no_error(tmp_path: Path) -> None:
    detector = ErrorDetection(
        _course(
            tmp_path,
            "[b]gras[/b]\n[center]ok[/center]\n[color=#ff0000]rouge[/color]\n",
        )
    )
    assert detector.detect() is False
    assert detector.error_list == []


def test_unclosed_tag_is_reported(tmp_path: Path) -> None:
    errors = _errors("[b]gras", tmp_path)
    assert any(isinstance(error, TagError) for error in errors)
    assert any("non fermé" in error.msg for error in errors)


def test_mismatched_closing_tag_is_reported(tmp_path: Path) -> None:
    errors = _errors("[b]gras[/i]", tmp_path)
    assert any("dernier tag ouvert" in error.msg for error in errors)


def test_closing_tag_without_opening_is_reported(tmp_path: Path) -> None:
    errors = _errors("[/b]", tmp_path)
    assert any("pas de tags à fermer" in error.msg for error in errors)


@pytest.mark.parametrize("tag", ["[font_size=0]x[/font_size]", "[font_size=abc]x[/font_size]"])
def test_bad_integer_argument_is_reported(tmp_path: Path, tag: str) -> None:
    errors = _errors(tag, tmp_path)
    assert any("entier" in error.msg for error in errors)


def test_bad_color_argument_is_reported(tmp_path: Path) -> None:
    errors = _errors("[color=notacolor]x[/color]", tmp_path)
    assert any("couleur" in error.msg for error in errors)


def test_bad_hex_color_is_reported(tmp_path: Path) -> None:
    errors = _errors("[color=#gggggg]x[/color]", tmp_path)
    assert any("hexadécimal" in error.msg for error in errors)


def test_bad_language_code_is_reported(tmp_path: Path) -> None:
    errors = _errors("[lang=zz]bonjour[/lang]", tmp_path)
    assert any("code de langue" in error.msg for error in errors)


def test_valid_language_code_is_accepted(tmp_path: Path) -> None:
    detector = ErrorDetection(_course(tmp_path, "[lang=fr]bonjour[/lang]"))
    assert detector.detect() is False


@pytest.mark.parametrize(
    "text",
    [
        "[url=https://example.com]lien[/url]",
        "[hint=Cliquez pour continuer]indice[/hint]",
    ],
)
def test_text_arguments_are_accepted(tmp_path: Path, text: str) -> None:
    detector = ErrorDetection(_course(tmp_path, text))
    assert detector.detect() is False


def test_unknown_tag_is_ignored(tmp_path: Path) -> None:
    detector = ErrorDetection(_course(tmp_path, "[foo]x[/foo]"))
    assert detector.detect() is False


@pytest.mark.parametrize(
    ("value", "expected"),
    [("123", True), ("0", True), ("1a", False), ("-1", False), ("", True)],
)
def test_is_integer(value: str, expected: bool) -> None:
    assert is_integer(value) is expected


def test_exploration_detects_errors_recursively(tmp_path: Path) -> None:
    sub = tmp_path / "sub"
    sub.mkdir()
    (tmp_path / "good.txt").write_text("[b]ok[/b]", encoding="utf-8")
    (sub / "bad.txt").write_text("[b]oops", encoding="utf-8")
    assert exploration_and_detection(tmp_path) is True


def test_exploration_returns_false_when_clean(tmp_path: Path) -> None:
    (tmp_path / "good.txt").write_text("[b]ok[/b]", encoding="utf-8")
    assert exploration_and_detection(tmp_path) is False


def test_exploration_ignores_prompt_to_gen(tmp_path: Path) -> None:
    (tmp_path / "prompt_to_gen.txt").write_text("[b]oops", encoding="utf-8")
    assert exploration_and_detection(tmp_path) is False


def test_exploration_rejects_missing_directory(tmp_path: Path) -> None:
    with pytest.raises(FileNotFoundError):
        exploration_and_detection(tmp_path / "missing")
