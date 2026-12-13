#!/usr/bin/env python3
"""Build frequency-ranked dictionary packs from the WikDict SQLite sources.

The raw WikDict files are build inputs. This script:

1. extracts every source-language headword from all six dictionary pairs;
2. counts those headwords in the Leipzig news corpora;
3. assigns 20 frequency levels to seen headwords, plus level 21 for unseen ones;
4. writes one compressed JSONL dictionary per language pair, plus per-language
   frequency tables and a small manifest.

Tie-breaking for equal frequencies:
- shorter headword first;
- then a deterministic pseudo-random order derived from a fixed seed.

Multi-word headwords are matched as exact token n-grams. A multi-word headword
that never occurs in the corpus is put in level 21, like an unseen single word.
"""

from __future__ import annotations

import argparse
import collections
import gzip
import hashlib
import io
import json
import re
import sqlite3
import sys
import time
from pathlib import Path
from typing import Iterable

PROJECT_ROOT = Path(__file__).resolve().parents[1]
WIKDICT_DIR = PROJECT_ROOT / "data" / "dictionary" / "wikdict"
OUTPUT_DIR = PROJECT_ROOT / "data" / "dictionary" / "processed"
DEFAULT_TEMP_DIR = Path("D:/nalang_tmp")

PAIRS = [
    # id, sqlite file, source lang, target lang, WikDict source prefix
    ("en_fr", "en-fr.sqlite3", "en", "fr", "eng"),
    ("fr_en", "fr-en.sqlite3", "fr", "en", "fra"),
    ("fr_de", "fr-de.sqlite3", "fr", "de", "fra"),
    ("de_fr", "de-fr.sqlite3", "de", "fr", "deu"),
    ("en_de", "en-de.sqlite3", "en", "de", "eng"),
    ("de_en", "de-en.sqlite3", "de", "en", "deu"),
]

CORPORA = {
    "en": {
        "name": "Leipzig Corpora Collection: English news 2020, 1M sentences",
        "url": "https://downloads.wortschatz-leipzig.de/corpora/eng_news_2020_1M.tar.gz",
        "relative": Path("eng_news_2020_1M") / "eng_news_2020_1M-sentences.txt",
        "license": "CC BY 4.0",
        "attribution": "Leipzig Corpora Collection, Universität Leipzig",
    },
    "fr": {
        "name": "Leipzig Corpora Collection: French news 2020, 1M sentences",
        "url": "https://downloads.wortschatz-leipzig.de/corpora/fra_news_2020_1M.tar.gz",
        "relative": Path("fra_news_2020_1M") / "fra_news_2020_1M-sentences.txt",
        "license": "CC BY 4.0",
        "attribution": "Leipzig Corpora Collection, Universität Leipzig",
    },
    "de": {
        "name": "Leipzig Corpora Collection: German news 2020, 1M sentences",
        "url": "https://downloads.wortschatz-leipzig.de/corpora/deu_news_2020_1M.tar.gz",
        "relative": Path("deu_news_2020_1M") / "deu_news_2020_1M-sentences.txt",
        "license": "CC BY 4.0",
        "attribution": "Leipzig Corpora Collection, Universität Leipzig",
    },
}

TOKEN_RE = re.compile(r"[^\W_]+", re.UNICODE)
# Headwords containing symbols such as $, #, %, +, etc. are kept in the
# dictionary but are not matched against the corpus: stripping those symbols
# would collapse them onto unrelated common words.
HEADWORD_RE = re.compile(r"^[\w\s'’.-]+$", re.UNICODE)
SEED = "nalang-frequency-v1"
LEVEL_COUNT = 20
UNSEEN_LEVEL = LEVEL_COUNT + 1


def log(message: str) -> None:
    print(message, flush=True)


def tokenize(text: str) -> list[str]:
    """Lowercase and split into letter-only tokens.

    Apostrophes and hyphens split tokens, so French elisions and English
    contractions are counted both as full phrases and as their component words.
    """
    return TOKEN_RE.findall(text.lower().replace("\u2019", "'"))


def headword_tokens(word: str) -> tuple[str, ...]:
    if not HEADWORD_RE.match(word):
        return ()
    return tuple(tokenize(word))


def parse_pos(lexentry: str | None) -> str:
    if not lexentry:
        return "unknown"
    parts = lexentry.split("__")
    if len(parts) >= 2 and parts[1]:
        return parts[1]
    return "unknown"


def iter_translations(raw: str | None) -> list[str]:
    if not raw:
        return []
    result: list[str] = []
    seen: set[str] = set()
    for part in raw.split("|"):
        value = part.strip()
        if not value or value in seen:
            continue
        seen.add(value)
        result.append(value)
    return result


def collect_headwords() -> dict[str, set[tuple[str, ...]]]:
    """Collect all source-language headwords from all pairs."""
    by_lang: dict[str, set[tuple[str, ...]]] = {lang: set() for lang in CORPORA}
    for _pair_id, sqlite_name, source_lang, _target_lang, _prefix in PAIRS:
        path = WIKDICT_DIR / sqlite_name
        if not path.exists():
            raise FileNotFoundError(f"Missing WikDict source: {path}")
        con = sqlite3.connect(path)
        try:
            cur = con.cursor()
            for (written_rep,) in cur.execute(
                "SELECT DISTINCT written_rep FROM translation "
                "WHERE written_rep IS NOT NULL AND written_rep != ''"
            ):
                key = headword_tokens(str(written_rep))
                if key:
                    by_lang[source_lang].add(key)
        finally:
            con.close()
    return by_lang


class PhraseTrie:
    """Tiny trie used to count exact multi-word headword occurrences."""

    __slots__ = ("root", "max_len")

    def __init__(self) -> None:
        self.root: dict[str, dict] = {}
        self.max_len = 0

    def add(self, tokens: tuple[str, ...]) -> None:
        node = self.root
        for token in tokens:
            node = node.setdefault(token, {})
        node["$"] = True
        self.max_len = max(self.max_len, len(tokens))

    def count(self, tokens: list[str], counts: collections.Counter) -> None:
        root = self.root
        max_len = self.max_len
        n = len(tokens)
        for i in range(n):
            node = root.get(tokens[i])
            if node is None:
                continue
            j = i + 1
            while node is not None and j < n and (j - i) <= max_len:
                node = node.get(tokens[j])
                if node is None:
                    break
                j += 1
                if "$" in node:
                    counts[tuple(tokens[i:j])] += 1


def compute_language_frequencies(
    lang: str, headwords: set[tuple[str, ...]], corpus_dir: Path
) -> dict:
    corpus_info = CORPORA[lang]
    corpus_path = corpus_dir / corpus_info["relative"]
    if not corpus_path.exists():
        raise FileNotFoundError(
            f"Missing corpus for {lang}: {corpus_path}\n"
            "Download and extract the Leipzig 1M news corpus first."
        )

    single_tokens = {key[0] for key in headwords if len(key) == 1}
    phrases = {key for key in headwords if len(key) > 1}

    trie = PhraseTrie()
    for phrase in phrases:
        trie.add(phrase)

    unigram_counts: collections.Counter[str] = collections.Counter()
    phrase_counts: collections.Counter[tuple[str, ...]] = collections.Counter()
    total_tokens = 0
    total_lines = 0

    log(f"  reading {corpus_path} ...")
    with corpus_path.open("r", encoding="utf-8", errors="replace") as f:
        for line in f:
            total_lines += 1
            if "\t" in line:
                text = line.split("\t", 1)[1]
            else:
                text = line
            tokens = tokenize(text)
            total_tokens += len(tokens)
            unigram_counts.update(tokens)
            if trie.max_len:
                trie.count(tokens, phrase_counts)
            if total_lines % 250_000 == 0:
                log(f"    {total_lines:,} sentences, {total_tokens:,} tokens")

    frequencies: dict[tuple[str, ...], int] = {}
    for key in headwords:
        if len(key) == 1:
            frequencies[key] = int(unigram_counts.get(key[0], 0))
        else:
            frequencies[key] = int(phrase_counts.get(key, 0))

    return {
        "frequencies": frequencies,
        "total_tokens": total_tokens,
        "total_sentences": total_lines,
        "unique_unigrams": len(unigram_counts),
        "single_headwords": len(single_tokens),
        "multiword_headwords": len(phrases),
        "matched_multiword_headwords": sum(
            1 for key in phrases if frequencies.get(key, 0) > 0
        ),
    }


def tiebreak_key(word: str) -> bytes:
    return hashlib.sha256(f"{SEED}:{word}".encode("utf-8")).digest()


def assign_levels(
    frequencies: dict[tuple[str, ...], int]
) -> tuple[dict[tuple[str, ...], dict], list[dict]]:
    """Return per-headword metadata and a sorted frequency table."""
    seen: list[tuple[str, ...]] = [
        key for key, count in frequencies.items() if count > 0
    ]
    unseen: list[tuple[str, ...]] = [
        key for key, count in frequencies.items() if count <= 0
    ]

    seen.sort(
        key=lambda key: (
            -frequencies[key],
            len(" ".join(key)),
            tiebreak_key(" ".join(key)),
        )
    )

    total_seen = len(seen)
    metadata: dict[tuple[str, ...], dict] = {}
    table: list[dict] = []

    for index, key in enumerate(seen):
        rank = index + 1
        level = min(LEVEL_COUNT, ((rank - 1) * LEVEL_COUNT) // max(1, total_seen) + 1)
        normalized = " ".join(key)
        metadata[key] = {
            "frequency": frequencies[key],
            "rank": rank,
            "level": level,
            "normalized": normalized,
        }
        table.append(
            {
                "word": normalized,
                "tokens": list(key),
                "frequency": frequencies[key],
                "rank": rank,
                "level": level,
            }
        )

    for key in sorted(unseen, key=lambda item: (" ".join(item), tiebreak_key(" ".join(item)))):
        normalized = " ".join(key)
        metadata[key] = {
            "frequency": 0,
            "rank": None,
            "level": UNSEEN_LEVEL,
            "normalized": normalized,
        }
        table.append(
            {
                "word": normalized,
                "tokens": list(key),
                "frequency": 0,
                "rank": None,
                "level": UNSEEN_LEVEL,
            }
        )

    table.sort(
        key=lambda row: (
            row["level"],
            row["rank"] if row["rank"] is not None else 10**18,
            len(row["word"]),
            tiebreak_key(row["word"]),
        )
    )
    return metadata, table


def load_pair_entries(sqlite_name: str) -> dict[tuple[str, str], dict]:
    """Group WikDict rows by (written_rep, POS)."""
    path = WIKDICT_DIR / sqlite_name
    con = sqlite3.connect(path)
    entries: dict[tuple[str, str], dict] = {}
    try:
        cur = con.cursor()
        query = """
            SELECT lexentry, sense, written_rep, trans_list, score, is_good, importance
            FROM translation
            WHERE written_rep IS NOT NULL AND written_rep != ''
        """
        for lexentry, sense, written_rep, trans_list, score, is_good, importance in cur.execute(query):
            lemma = str(written_rep).strip()
            key = headword_tokens(lemma)
            pos = parse_pos(lexentry)
            group_key = (lemma, pos)
            entry = entries.setdefault(
                group_key,
                {
                    "lemma": lemma,
                    "pos": pos,
                    "tokens": key,
                    "senses": [],
                },
            )
            translations = iter_translations(trans_list)
            if not translations and not sense:
                continue
            entry["senses"].append(
                {
                    "definition": str(sense).strip() if sense else "",
                    "translations": translations,
                    "score": float(score) if score is not None else 0.0,
                    "is_good": int(is_good) if is_good is not None else 0,
                    "importance": float(importance) if importance is not None else 0.0,
                }
            )
    finally:
        con.close()

    for entry in entries.values():
        # Deduplicate identical senses, then sort the most important first.
        unique_senses: dict[tuple[str, tuple[str, ...]], dict] = {}
        for sense in entry["senses"]:
            sense_key = (sense["definition"], tuple(sense["translations"]))
            previous = unique_senses.get(sense_key)
            if previous is None or (
                sense["importance"],
                sense["score"],
            ) > (
                previous["importance"],
                previous["score"],
            ):
                unique_senses[sense_key] = sense
        entry["senses"] = sorted(
            unique_senses.values(),
            key=lambda item: (-item["importance"], -item["score"], item["definition"]),
        )

        translations: list[str] = []
        seen: set[str] = set()
        for sense in entry["senses"]:
            for translation in sense["translations"]:
                if translation not in seen:
                    seen.add(translation)
                    translations.append(translation)
        entry["translations"] = translations[:64]

    return entries


def write_jsonl_gz(path: Path, rows: Iterable[dict]) -> tuple[int, str]:
    path.parent.mkdir(parents=True, exist_ok=True)
    count = 0
    with path.open("wb") as raw:
        with gzip.GzipFile(fileobj=raw, mode="wb", compresslevel=9, mtime=0) as gz:
            with io.TextIOWrapper(gz, encoding="utf-8", newline="\n") as text:
                for row in rows:
                    line = json.dumps(row, ensure_ascii=False, separators=(",", ":")) + "\n"
                    text.write(line)
                    count += 1

    digest = hashlib.sha256()
    with path.open("rb") as raw:
        for chunk in iter(lambda: raw.read(1024 * 1024), b""):
            digest.update(chunk)
    return count, digest.hexdigest()


def build(args: argparse.Namespace) -> int:
    corpus_dir = Path(args.corpus_dir)
    output_dir = Path(args.output_dir)
    if not corpus_dir.exists():
        raise FileNotFoundError(f"Corpus directory does not exist: {corpus_dir}")

    started = time.time()
    log("Collecting dictionary headwords ...")
    headwords_by_lang = collect_headwords()
    for lang, words in headwords_by_lang.items():
        log(f"  {lang}: {len(words):,} headwords")

    language_data: dict[str, dict] = {}
    for lang in ("en", "fr", "de"):
        log(f"Computing {lang} frequencies ...")
        language_data[lang] = compute_language_frequencies(
            lang, headwords_by_lang[lang], corpus_dir
        )
        log(
            f"  {lang}: {language_data[lang]['total_tokens']:,} tokens, "
            f"{language_data[lang]['total_sentences']:,} sentences"
        )

    levels_by_lang: dict[str, dict] = {}
    tables_by_lang: dict[str, list[dict]] = {}
    for lang in ("en", "fr", "de"):
        metadata, table = assign_levels(language_data[lang]["frequencies"])
        levels_by_lang[lang] = metadata
        tables_by_lang[lang] = table
        counts = collections.Counter(row["level"] for row in table)
        log(f"  {lang} levels: " + ", ".join(f"L{i}={counts[i]}" for i in range(1, 22)))

    if not args.apply:
        log("Dry run. Use --apply to write processed dictionaries.")
        return 0

    output_dir.mkdir(parents=True, exist_ok=True)

    log("Writing per-language frequency tables ...")
    frequency_dir = output_dir / "frequencies"
    frequency_files: dict[str, dict] = {}
    for lang in ("en", "fr", "de"):
        path = frequency_dir / f"{lang}.jsonl.gz"
        count, checksum = write_jsonl_gz(path, tables_by_lang[lang])
        frequency_files[lang] = {
            "file": str(path.relative_to(output_dir)).replace("\\", "/"),
            "entries": count,
            "sha256": checksum,
            "size": path.stat().st_size,
        }
        log(f"  {path.name}: {count:,} entries, {path.stat().st_size:,} bytes")

    log("Writing per-pair dictionaries ...")
    pair_manifests: list[dict] = []
    for pair_id, sqlite_name, source_lang, target_lang, prefix in PAIRS:
        log(f"  {pair_id} ...")
        entries = load_pair_entries(sqlite_name)
        levels = levels_by_lang[source_lang]
        rows: list[dict] = []
        level_counts: collections.Counter[int] = collections.Counter()

        for (lemma, pos), entry in entries.items():
            key = entry["tokens"]
            meta = levels.get(key)
            if meta is None:
                meta = {
                    "frequency": 0,
                    "rank": None,
                    "level": UNSEEN_LEVEL,
                    "normalized": " ".join(key),
                }
            level_counts[meta["level"]] += 1
            rows.append(
                {
                    "lemma": lemma,
                    "pos": pos,
                    "normalized": meta["normalized"],
                    "frequency": meta["frequency"],
                    "rank": meta["rank"],
                    "level": meta["level"],
                    "translations": entry["translations"],
                    "senses": entry["senses"],
                }
            )

        rows.sort(
            key=lambda row: (
                row["level"],
                row["rank"] if row["rank"] is not None else 10**18,
                len(row["lemma"]),
                tiebreak_key(row["lemma"]),
                row["lemma"],
                row["pos"],
            )
        )

        path = output_dir / f"{pair_id}.jsonl.gz"
        count, checksum = write_jsonl_gz(path, rows)
        pair_manifests.append(
            {
                "id": pair_id,
                "source_lang": source_lang,
                "target_lang": target_lang,
                "wikdict_prefix": prefix,
                "file": str(path.relative_to(output_dir)).replace("\\", "/"),
                "entries": count,
                "sha256": checksum,
                "size": path.stat().st_size,
                "levels": {str(level): level_counts[level] for level in range(1, 22)},
            }
        )
        log(f"    {count:,} entries, {path.stat().st_size:,} bytes")

    manifest = {
        "schema": 1,
        "generated_at": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()),
        "source": "WikDict 2_2026-11 SQLite dictionaries",
        "source_license": "CC BY-SA 4.0",
        "attribution": "Wiktionary contributors via DBnary/WikDict",
        "frequency_seed": SEED,
        "levels": LEVEL_COUNT,
        "unseen_level": UNSEEN_LEVEL,
        "tie_break": "frequency desc, shorter word first, deterministic SHA-256 random tie-break",
        "multiword_policy": "exact token n-gram occurrence; unseen multi-word headwords go to level 21",
        "corpora": {
            lang: {
                "name": CORPORA[lang]["name"],
                "url": CORPORA[lang]["url"],
                "license": CORPORA[lang]["license"],
                "attribution": CORPORA[lang]["attribution"],
                "sentences": language_data[lang]["total_sentences"],
                "tokens": language_data[lang]["total_tokens"],
                "unique_unigrams": language_data[lang]["unique_unigrams"],
                "single_headwords": language_data[lang]["single_headwords"],
                "multiword_headwords": language_data[lang]["multiword_headwords"],
                "matched_multiword_headwords": language_data[lang]["matched_multiword_headwords"],
            }
            for lang in ("en", "fr", "de")
        },
        "frequencies": frequency_files,
        "pairs": pair_manifests,
    }
    manifest_path = output_dir / "index.json"
    manifest_path.write_text(
        json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )
    log(f"Wrote {manifest_path}")
    log(f"Done in {time.time() - started:.1f}s")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--corpus-dir",
        default=str(DEFAULT_TEMP_DIR / "corpora_extracted"),
        help="Directory containing extracted Leipzig sentences files.",
    )
    parser.add_argument(
        "--output-dir",
        default=str(OUTPUT_DIR),
        help="Directory for processed dictionary packs.",
    )
    parser.add_argument(
        "--apply",
        action="store_true",
        help="Write processed files. Without this, only report what would be done.",
    )
    args = parser.parse_args()
    try:
        return build(args)
    except Exception as exc:  # noqa: BLE001 - CLI error reporting
        print(f"ERROR: {exc}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
