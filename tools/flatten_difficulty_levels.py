#!/usr/bin/env python3
"""Flatten difficulty spikes with a tiny phoneme-complexity based pass.

The manually annotated sheets mostly use even difficulty values, which creates
visible spikes in the histogram returned by ``tools/analyse_difficulty_levels.py``.
This tool keeps the manually assigned base difficulty as the bucket and, for
each difficulty value:

1. builds an approximate phoneme transcription of the source word (no external
   dependency; French, English and German have lightweight grapheme-to-phoneme
   rules and other scripts use a generic fallback);
2. sorts the entries in the bucket from simpler to harder pronunciation;
3. shifts the simpler quartile by -1, keeps the middle half unchanged and
   shifts the harder quartile by +1.

The 25 / 50 / 25 split is deliberate: the annotations use mostly even values,
so a 1/3 split would simply move the spikes onto odd values. With a 25 / 50 /
25 split, values at an even score and the interpolated odd neighbours receive
balanced counts, producing a smooth histogram across the whole scale.

Entries that share the same multilingual correspondence are moved together so
that duplicate entries keep the same difficulty. Entries without an integer
difficulty are ignored.

Usage:
    python tools/flatten_difficulty_levels.py [data/fiches] [--dry-run]

By default the script updates the JSON files in place. Use ``--dry-run`` to
only display what would change.
"""

from __future__ import annotations

import argparse
import json
import re
import unicodedata
from collections import Counter, defaultdict
from pathlib import Path
from typing import Any

META_KEYS = {"importance", "frequency", "difficulty"}

# ---------------------------------------------------------------------------
# Lightweight grapheme-to-phoneme helpers
# ---------------------------------------------------------------------------

FR_PATTERNS: dict[str, str] = {
    "eau": "o",
    "oeu": "ø",
    "oin": "wɛ̃",
    "ain": "ɛ̃",
    "ein": "ɛ̃",
    "aim": "ɛ̃",
    "eim": "ɛ̃",
    "ill": "ij",
    "tion": "sjɔ̃",
    "sion": "zjɔ̃",
    "ph": "f",
    "gn": "ɲ",
    "ch": "ʃ",
    "qu": "k",
    "gu": "g",
    "th": "t",
    "ou": "u",
    "au": "o",
    "oi": "wa",
    "ai": "e",
    "ei": "e",
    "ay": "e",
    "ey": "e",
    "eu": "ø",
    "œu": "ø",
    "an": "ɑ̃",
    "am": "ɑ̃",
    "en": "ɑ̃",
    "em": "ɑ̃",
    "on": "ɔ̃",
    "om": "ɔ̃",
    "in": "ɛ̃",
    "im": "ɛ̃",
    "un": "œ̃",
    "um": "œ̃",
    "yn": "ɛ̃",
    "ym": "ɛ̃",
}

EN_PATTERNS: dict[str, str] = {
    "ough": "ɔf",
    "augh": "ɔ",
    "tion": "ʃən",
    "sion": "ʒən",
    "igh": "aɪ",
    "tch": "tʃ",
    "dge": "dʒ",
    "sch": "sk",
    "th": "θ",
    "sh": "ʃ",
    "ch": "tʃ",
    "ph": "f",
    "wh": "w",
    "ng": "ŋ",
    "ck": "k",
    "qu": "kw",
    "oo": "uː",
    "ee": "iː",
    "ea": "iː",
    "ai": "eɪ",
    "ay": "eɪ",
    "oa": "oʊ",
    "ow": "aʊ",
    "ou": "aʊ",
    "oi": "ɔɪ",
    "oy": "ɔɪ",
    "ar": "ɑr",
    "er": "ər",
    "ir": "ɜr",
    "or": "ɔr",
    "ur": "ɜr",
    "kn": "n",
    "wr": "r",
}

DE_PATTERNS: dict[str, str] = {
    "tsch": "tʃ",
    "sch": "ʃ",
    "ch": "x",
    "ck": "k",
    "qu": "kv",
    "eu": "ɔʏ",
    "äu": "ɔʏ",
    "ei": "aɪ",
    "ai": "aɪ",
    "au": "aʊ",
    "ie": "iː",
    "ß": "s",
    "tz": "ts",
    "pf": "pf",
    "ng": "ŋ",
}

FR_VOWEL_MAP: dict[str, str] = {
    "a": "a",
    "à": "a",
    "â": "a",
    "ä": "a",
    "e": "e",
    "é": "e",
    "è": "e",
    "ê": "e",
    "ë": "e",
    "i": "i",
    "î": "i",
    "ï": "i",
    "o": "o",
    "ô": "o",
    "ö": "o",
    "u": "u",
    "ù": "u",
    "û": "u",
    "ü": "y",
    "y": "i",
    "ÿ": "i",
    "œ": "ø",
    "æ": "e",
}

VOWEL_CHARS = set("aeiouyàáâäãåéèêëíìîïóòôöõúùûüýÿɑɛɔøœə")


def _clean_word(text: str) -> str:
    """Keep a readable word form, dropping grammatical notes in parentheses."""
    text = unicodedata.normalize("NFC", text.lower())
    text = re.sub(r"\([^)]*\)", " ", text)
    text = text.replace("’", "'").replace("ʻ", "'")
    # Take the first alternative when a label contains several slash-separated forms.
    text = re.split(r"\s+/\s+", text, maxsplit=1)[0]
    chars = []
    for char in text:
        if char.isalpha() or char in " '-":
            chars.append(char)
        else:
            chars.append(" ")
    return " ".join("".join(chars).split())


def _normalise_signature_word(text: str) -> str:
    """Normalise a word for duplicate-correspondence grouping."""
    text = unicodedata.normalize("NFKD", text.lower())
    text = "".join(c for c in text if not unicodedata.combining(c))
    text = "".join(c if c.isalnum() else " " for c in text)
    return " ".join(text.split())


def _strip_silent_french_endings(word: str) -> str:
    if len(word) > 4 and word.endswith("ent"):
        word = word[:-3]
    for suffix in ("s", "t", "d", "x", "z", "p"):
        if len(word) > 2 and word.endswith(suffix):
            word = word[:-1]
            break
    if len(word) > 2 and word.endswith("e"):
        word = word[:-1]
    return word


def _strip_silent_english_endings(word: str) -> str:
    if len(word) > 3 and word.endswith("e"):
        word = word[:-1]
    return word


def _scan_patterns(
    word: str,
    patterns: dict[str, str],
    lang: str,
) -> list[str]:
    ordered_patterns = sorted(patterns.items(), key=lambda item: (-len(item[0]), item[0]))
    tokens: list[str] = []
    index = 0
    length = len(word)
    while index < length:
        char = word[index]
        if not char.isalpha():
            index += 1
            continue

        matched = False
        for pattern, token in ordered_patterns:
            if word.startswith(pattern, index):
                # Context-sensitive French digraphs.
                if lang == "fr" and pattern == "gu":
                    next_index = index + len(pattern)
                    if next_index < length and word[next_index] not in "eiyéèêë":
                        continue
                tokens.append(token)
                index += len(pattern)
                matched = True
                break
        if matched:
            continue

        next_char = word[index + 1] if index + 1 < length else ""
        previous_char = word[index - 1] if index > 0 else ""

        if lang == "fr":
            if char in FR_VOWEL_MAP:
                token = FR_VOWEL_MAP[char]
            elif char == "c":
                token = "s" if next_char in "eiyéèêë" else "k"
            elif char == "g":
                token = "ʒ" if next_char in "eiyéèêë" else "g"
            elif char == "s":
                token = "z" if previous_char in VOWEL_CHARS and next_char in VOWEL_CHARS else "s"
            elif char == "x":
                token = "ks"
            elif char == "h":
                token = ""
            elif char == "j":
                token = "ʒ"
            elif char == "r":
                token = "ʁ"
            elif char == "w":
                token = "w"
            else:
                token = char
        elif lang == "en":
            if char in FR_VOWEL_MAP:
                token = FR_VOWEL_MAP[char]
            elif char == "c":
                token = "s" if next_char in "eiy" else "k"
            elif char == "g":
                token = "dʒ" if next_char in "eiy" else "g"
            elif char == "x":
                token = "ks"
            elif char == "q":
                token = "k"
            elif char == "j":
                token = "dʒ"
            elif char == "h":
                token = "h"
            elif char == "y":
                token = "i"
            else:
                token = char
        elif lang == "de":
            if char in FR_VOWEL_MAP:
                token = FR_VOWEL_MAP[char]
            elif char == "c":
                token = "k"
            elif char == "g":
                token = "g"
            elif char == "j":
                token = "j"
            elif char == "s":
                token = "z" if index == 0 or previous_char in VOWEL_CHARS else "s"
            elif char == "v":
                token = "f"
            elif char == "w":
                token = "v"
            elif char == "z":
                token = "ts"
            elif char == "x":
                token = "ks"
            elif char == "r":
                token = "ʁ"
            else:
                token = char
        else:
            # Generic fallback (Latin or non-Latin scripts): one token per letter.
            token = char

        if token:
            tokens.append(token)
        index += 1
    return tokens


def phonemes(word: str, lang: str = "") -> list[str]:
    """Return an approximate phoneme list for *word* in *lang*.

    This is intentionally self-contained and deterministic: it is meant to rank
    words by pronunciation complexity, not to provide a linguistically perfect
    IPA transcription.
    """
    cleaned = _clean_word(word)
    if not cleaned:
        return []

    lang = (lang or "").lower()
    tokens: list[str] = []
    for part in cleaned.split():
        if lang == "fr":
            part = _strip_silent_french_endings(part)
            part_tokens = _scan_patterns(part, FR_PATTERNS, "fr")
            # Final -er/-ez/-et are normally pronounced /e/ in French.
            if len(part) > 2 and part[-2:] in {"er", "ez", "et"}:
                part_tokens = _scan_patterns(part[:-2], FR_PATTERNS, "fr") + ["e"]
        elif lang == "en":
            part = _strip_silent_english_endings(part)
            part_tokens = _scan_patterns(part, EN_PATTERNS, "en")
        elif lang == "de":
            part_tokens = _scan_patterns(part, DE_PATTERNS, "de")
        else:
            part_tokens = _scan_patterns(part, {}, "")
        tokens.extend(part_tokens)
    return tokens


def _is_vowel_token(token: str) -> bool:
    return any(char in VOWEL_CHARS for char in token)


def word_complexity(word: str, lang: str = "") -> tuple[int, int, int, int, int, int]:
    """Return a sortable complexity tuple for a word's pronunciation.

    Order: number of phonemes, consonant phonemes, longest consonant cluster,
    diacritics/ligatures in the spelling, separators (spaces/hyphens/apostrophes)
    and spelling length.
    """
    tokens = phonemes(word, lang)
    consonant_flags = [not _is_vowel_token(token) for token in tokens]
    consonant_count = sum(consonant_flags)
    max_cluster = 0
    current_cluster = 0
    for flag in consonant_flags:
        if flag:
            current_cluster += 1
            if current_cluster > max_cluster:
                max_cluster = current_cluster
        else:
            current_cluster = 0
    normalized = unicodedata.normalize("NFC", word.lower())
    diacritics = sum(1 for char in normalized if ord(char) > 127)
    separators = sum(normalized.count(char) for char in (" ", "-", "'"))
    cleaned = _clean_word(word)
    return (
        len(tokens),
        consonant_count,
        max_cluster,
        diacritics,
        separators,
        len(cleaned),
    )


# ---------------------------------------------------------------------------
# File processing
# ---------------------------------------------------------------------------


def _get_source_form(element: dict[str, Any], langs: list[str]) -> tuple[str, str]:
    for lang in langs:
        values = element.get(lang)
        if isinstance(values, list) and values:
            return str(values[0]), lang
    for lang in sorted(element):
        if lang in META_KEYS:
            continue
        values = element.get(lang)
        if isinstance(values, list) and values:
            return str(values[0]), lang
    return "", ""


def _element_signature(element: dict[str, Any]) -> str:
    parts = []
    for lang in sorted(element):
        if lang in META_KEYS:
            continue
        values = element.get(lang)
        if not isinstance(values, list):
            continue
        normalised = sorted(
            _normalise_signature_word(str(value))
            for value in values
        )
        parts.append(f"{lang}=" + "/".join(normalised))
    return "|".join(parts)


def _iter_json_files(root: Path):
    for path in sorted(root.rglob("*.json")):
        yield path


def _load_sheets(root: Path):
    for path in _iter_json_files(root):
        try:
            with path.open("r", encoding="utf-8") as handle:
                data = json.load(handle)
        except (OSError, json.JSONDecodeError):
            continue
        if not isinstance(data, dict) or not isinstance(data.get("elements"), dict):
            continue
        yield path, data


def _difficulty_counts(root: Path) -> dict[int, int]:
    counts = {value: 0 for value in range(101)}
    for _path, data in _load_sheets(root):
        for element in data["elements"].values():
            if not isinstance(element, dict):
                continue
            difficulty = element.get("difficulty")
            if type(difficulty) is int and 0 <= difficulty <= 100:
                counts[difficulty] += 1
    return counts


def _print_histogram(counts: dict[int, int], title: str) -> None:
    print(title)
    for value in range(101):
        if counts[value]:
            print(f"Difficulty {value:3d} = {counts[value]}")


def flatten(root: Path, dry_run: bool = False, histogram: bool = False) -> None:
    """Apply the smoothing pass to every annotated element under *root*."""
    if not root.is_dir():
        raise SystemExit(f"Folder not found: {root}")

    before_counts = _difficulty_counts(root)
    records: list[dict[str, Any]] = []

    # Keep loaded sheet data in memory so we only rewrite changed files.
    sheets: dict[Path, dict[str, Any]] = {}
    for path, data in _load_sheets(root):
        sheets[path] = data
        langs = [str(lang) for lang in data.get("langs", [])]
        if not langs:
            # Fallback: infer language order from the first element.
            for element in data["elements"].values():
                if isinstance(element, dict):
                    langs = [key for key in element if key not in META_KEYS]
                    break
        for element_id, element in data["elements"].items():
            if not isinstance(element, dict):
                continue
            difficulty = element.get("difficulty")
            if type(difficulty) is not int or not (0 <= difficulty <= 100):
                continue
            word, lang = _get_source_form(element, langs)
            if not word:
                continue
            records.append(
                {
                    "path": path,
                    "element": element,
                    "element_id": element_id,
                    "difficulty": difficulty,
                    "signature": _element_signature(element),
                    "complexity": word_complexity(word, lang),
                    "word": word,
                }
            )

    buckets: dict[int, list[dict[str, Any]]] = defaultdict(list)
    for record in records:
        buckets[record["difficulty"]].append(record)

    class_counts = Counter()
    moved = Counter()
    changed_elements = 0
    changed_paths: set[Path] = set()

    for difficulty in sorted(buckets):
        bucket_records = buckets[difficulty]
        groups: dict[str, dict[str, Any]] = {}
        for record in bucket_records:
            signature = record["signature"]
            if signature not in groups:
                groups[signature] = {
                    "complexity": record["complexity"],
                    "signature": signature,
                    "records": [],
                }
            groups[signature]["records"].append(record)

        ordered_groups = sorted(
            groups.values(),
            key=lambda group: (group["complexity"], group["signature"]),
        )
        total = len(bucket_records)
        cumulative = 0
        for group in ordered_groups:
            weight = len(group["records"])
            midpoint = cumulative + weight / 2.0
            fraction = midpoint / total if total else 0.0
            if fraction < 0.25:
                delta = -1
            elif fraction > 0.75:
                delta = 1
            else:
                delta = 0
            cumulative += weight
            new_difficulty = max(0, min(100, difficulty + delta))
            class_counts[delta] += weight
            if new_difficulty == difficulty:
                continue
            for record in group["records"]:
                record["element"]["difficulty"] = new_difficulty
                moved[delta] += 1
                changed_elements += 1
                changed_paths.add(record["path"])

    if not dry_run:
        for path in sorted(changed_paths):
            data = sheets[path]
            with path.open("w", encoding="utf-8", newline="\n") as handle:
                handle.write(json.dumps(data, ensure_ascii=False, indent="\t"))
                handle.write("\n")

    # Recompute the projected counts in memory (also useful for dry runs).
    after_counts = {value: 0 for value in range(101)}
    for path, data in sheets.items():
        for element in data["elements"].values():
            if not isinstance(element, dict):
                continue
            difficulty = element.get("difficulty")
            if type(difficulty) is int and 0 <= difficulty <= 100:
                after_counts[difficulty] += 1

    print(f"Root: {root}")
    print(
        f"Elements classified: {sum(class_counts.values())} "
        f"(delta -1: {class_counts[-1]}, 0: {class_counts[0]}, +1: {class_counts[1]})"
    )
    print(f"Elements moved: {changed_elements}")
    print(f"Files {'would change' if dry_run else 'changed'}: {len(changed_paths)}")
    if dry_run:
        print("Dry run: no files written.")
    else:
        print("Difficulty distribution updated.")
    if histogram:
        _print_histogram(before_counts, "Before:")
        _print_histogram(after_counts, "After:")


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Flatten difficulty spikes using a phoneme-complexity ±1 pass.",
    )
    parser.add_argument(
        "root",
        nargs="?",
        default="data/fiches",
        help="Root folder containing fiche JSON files (default: data/fiches).",
    )
    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="Show what would change without writing files.",
    )
    parser.add_argument(
        "--histogram",
        action="store_true",
        help="Print the complete before/after difficulty histogram.",
    )
    args = parser.parse_args()
    flatten(Path(args.root), dry_run=args.dry_run, histogram=args.histogram)


if __name__ == "__main__":
    main()
