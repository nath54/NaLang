#!/usr/bin/env python3
"""Build small static vocabulary sheets from the processed dictionaries.

Only four directions are exposed as sheets: en->fr, fr->en, fr->de and
de->fr. For each direction we keep the 10,000 most frequent entries and split
them into sheets of at most 1,000 elements. Lemmas with several parts of speech
are suffixed with the POS in parentheses so every source word is unique. The
result is written as ordinary NaLang sheet JSON files under data/fiches/, so no
runtime virtual-sheet logic is needed.
"""

from __future__ import annotations

import argparse
import collections
import gzip
import hashlib
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PROCESSED = ROOT / "data" / "dictionary" / "processed"
INDEX_PATH = PROCESSED / "index.json"
FICHES_DIR = ROOT / "data" / "fiches"

PAIR_IDS = ["en_fr", "fr_en", "fr_de", "de_fr"]
MAX_ENTRIES = 10_000
CHUNK_SIZE = 1_000
DEFAULT_IMPORTANCE = 0.5

LABELS = {
    "en": "Dictionary {src} → {dst} — part {chunk} ({start}–{end})",
    "fr": "Dictionnaire {src} → {dst} — partie {chunk} ({start}–{end})",
    "de": "Wörterbuch {src} → {dst} — Teil {chunk} ({start}–{end})",
}

UNKNOWN_POS = {
    "en": "unknown",
    "fr": "inconnu",
    "de": "unbekannt",
}

# WikDict stores POS values in the source language. A few French values are
# abbreviated; expand the common ones so the parentheses stay readable.
FRENCH_POS = {
    "adj": "adjectif",
    "adv": "adverbe",
    "nompr": "nom propre",
    "verb": "verbe",
}


def load_index() -> dict:
    with INDEX_PATH.open(encoding="utf-8") as f:
        return json.load(f)


def iter_entries(path: Path):
    with gzip.open(path, "rt", encoding="utf-8") as f:
        for line in f:
            if line.strip():
                yield json.loads(line)


def element_id(lemma: str, pos: str) -> str:
    digest = hashlib.sha256((lemma + "\x01" + pos).encode("utf-8")).hexdigest()
    return "entry_" + digest[:20]


def collect_elements(pair: dict) -> list[tuple[str, str, str, list[str]]]:
    """Return up to MAX_ENTRIES unique entries in frequency order.

    Each tuple is (element_id, lemma, pos, translations). Translations are
    merged when the same lemma/POS pair appears more than once.
    """
    path = PROCESSED / pair["file"]
    elements: dict[str, tuple[str, str, list[str]]] = {}
    order: list[str] = []

    for entry in iter_entries(path):
        level = int(entry.get("level", 0))
        if level > 20:
            break

        lemma = str(entry.get("lemma", "")).strip()
        pos = str(entry.get("pos", ""))
        raw_translations = entry.get("translations", [])
        translations: list[str] = []
        if isinstance(raw_translations, list):
            for value in raw_translations:
                value = str(value).strip()
                if value and value not in translations:
                    translations.append(value)
        if not lemma or not translations:
            continue

        key = element_id(lemma, pos)
        if key in elements:
            existing = elements[key]
            for value in translations:
                if value not in existing[2]:
                    existing[2].append(value)
            continue

        elements[key] = (lemma, pos, translations)
        order.append(key)
        if len(order) >= MAX_ENTRIES:
            break

    return [(key, *elements[key]) for key in order]


def pos_label(pos: str, lang: str) -> str:
    if not pos:
        return UNKNOWN_POS.get(lang, "unknown")
    if pos == "unknown":
        return UNKNOWN_POS.get(lang, "unknown")
    if lang == "fr":
        pos = FRENCH_POS.get(pos, pos)
    return pos.replace("_", " ").strip()


def source_word(lemma: str, pos: str, lang: str, count: int) -> str:
    if count <= 1:
        return lemma
    label = pos_label(pos, lang)
    return f"{lemma} ({label})"


def sheet_name(src: str, dst: str, chunk: int, start: int, end: int) -> dict:
    values = {
        "src": src.upper(),
        "dst": dst.upper(),
        "chunk": chunk,
        "start": start,
        "end": end,
    }
    names: dict[str, str] = {}
    for lang in (src, dst):
        template = LABELS.get(lang, LABELS["en"])
        names[lang] = template.format(**values)
    return names


def build_sheet(
    pair_id: str,
    src: str,
    dst: str,
    chunk: int,
    chunk_elements: list[tuple[str, str, str, list[str]]],
    lemma_counts: collections.Counter,
    start: int,
    end: int,
) -> dict:
    elements = {}
    for key, lemma, pos, translations in chunk_elements:
        element = {
            "importance": {"default": DEFAULT_IMPORTANCE},
            src: [source_word(lemma, pos, src, lemma_counts[lemma])],
            dst: list(translations),
        }
        elements[key] = element

    return {
        "schema": 2,
        "id": f"dictionary_{pair_id}_{chunk:02d}",
        "name": sheet_name(src, dst, chunk, start, end),
        "langs": [src, dst],
        "elements": elements,
        "is_dictionary": True,
        "dictionary_pair": pair_id,
        "dictionary_chunk": chunk,
        "dictionary_rank_start": start,
        "dictionary_rank_end": end,
        "source": "WikDict",
        "source_license": "CC BY-SA 4.0",
    }


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--apply",
        action="store_true",
        help="write the sheet files (default: dry run)",
    )
    args = parser.parse_args()

    index = load_index()
    pairs = {pair["id"]: pair for pair in index["pairs"]}

    total_files = 0
    total_elements = 0
    for pair_id in PAIR_IDS:
        pair = pairs.get(pair_id)
        if pair is None:
            raise SystemExit(f"Missing pair in index: {pair_id}")

        src = pair["source_lang"]
        dst = pair["target_lang"]
        elements = collect_elements(pair)
        total_elements += len(elements)
        lemma_counts = collections.Counter(lemma for _, lemma, _, _ in elements)

        for offset in range(0, len(elements), CHUNK_SIZE):
            chunk_elements = elements[offset : offset + CHUNK_SIZE]
            chunk = offset // CHUNK_SIZE + 1
            start = offset + 1
            end = offset + len(chunk_elements)
            sheet = build_sheet(
                pair_id,
                src,
                dst,
                chunk,
                chunk_elements,
                lemma_counts,
                start,
                end,
            )
            path = FICHES_DIR / pair_id / "dictionnaire" / f"{sheet['id']}.json"
            print(
                f"{path.name}: {len(chunk_elements)} elements "
                f"({start}-{end})"
            )
            total_files += 1
            if args.apply:
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_text(
                    json.dumps(sheet, ensure_ascii=False, indent="\t") + "\n",
                    encoding="utf-8",
                )

    print(
        f"{total_files} files, {total_elements} elements "
        f"({'written' if args.apply else 'dry run'})"
    )


if __name__ == "__main__":
    main()
