# Processed frequency-ranked dictionaries

These files are generated from the WikDict SQLite dictionaries in
`data/dictionary/wikdict/` and the Leipzig Corpora Collection news corpora.

## Files

| File | Contents |
|---|---|
| `index.json` | Build manifest: sources, licenses, corpus statistics, file checksums, per-level counts |
| `en_fr.jsonl.gz` | English → French entries |
| `fr_en.jsonl.gz` | French → English entries |
| `fr_de.jsonl.gz` | French → German entries |
| `de_fr.jsonl.gz` | German → French entries |
| `en_de.jsonl.gz` | English → German entries |
| `de_en.jsonl.gz` | German → English entries |
| `frequencies/en.jsonl.gz` | English headword frequency table |
| `frequencies/fr.jsonl.gz` | French headword frequency table |
| `frequencies/de.jsonl.gz` | German headword frequency table |

Each `.jsonl.gz` file is UTF-8 JSON Lines, one JSON object per line. The
manifest stores the SHA-256 of each compressed file.

## Frequency levels

- **Levels 1–20** contain headwords that occur in the corpus.
- **Level 1** contains the most frequent headwords.
- **Level 20** contains the least frequent headwords that were still seen.
- **Level 21** contains headwords that never occurred in the corpus.

The seen headwords are split into 20 approximately equal-sized levels, sorted
by frequency. Equal frequencies are ordered by:

1. shorter headword first;
2. deterministic pseudo-random SHA-256 order, using seed `nalang-frequency-v1`.

This makes the ordering reproducible while still giving tied words a
random-looking order.

## Entry schema

```json
{
  "lemma": "house",
  "pos": "Noun",
  "normalized": "house",
  "frequency": 9159,
  "rank": 217,
  "level": 1,
  "translations": ["maison", "chambre"],
  "senses": [
    {
      "definition": "human abode",
      "translations": ["maison", "chambre"],
      "score": 256.1,
      "is_good": 1,
      "importance": 5.73
    }
  ]
}
```

- `lemma` is the original WikDict headword.
- `pos` is parsed from the WikDict `lexentry` field.
- `normalized` is the tokenized lookup form.
- `frequency` is the corpus count.
- `rank` is the rank among seen source-language headwords; `null` for unseen.
- `level` is 1–20 for seen headwords, 21 for unseen.
- `translations` is the deduplicated translation list, capped at 64.
- `senses` preserves definitions and per-sense translations.

The frequency table schema is:

```json
{
  "word": "house",
  "tokens": ["house"],
  "frequency": 9159,
  "rank": 217,
  "level": 1
}
```

## Corpus method

The frequency counts come from 1,000,000 news sentences per language:

| Language | Corpus | Sentences | Tokens |
|---|---|---:|---:|
| English | Leipzig English news 2020, 1M | 1,000,000 | 20,286,960 |
| French | Leipzig French news 2020, 1M | 1,000,000 | 20,815,535 |
| German | Leipzig German news 2020, 1M | 1,000,000 | 15,579,011 |

Text is lowercased and tokenized into letter/digit sequences. Apostrophes and
hyphens split tokens, so `l'homme` contributes to both `l` and `homme`, and
`don't` contributes to both `don` and `t`.

Multi-word headwords are matched as exact token n-grams. A multi-word headword
that never occurs in the corpus goes to level 21. Headwords containing symbols
such as `$`, `#`, `%`, or `+` are kept in the dictionary but are not matched
against the corpus, because stripping those symbols would collapse them onto
unrelated common words.

## Licenses and attribution

- Dictionary data: WikDict 2_2026-11, derived from Wiktionary contributors via
  DBnary/WikDict, **CC BY-SA 4.0**.
- Frequency corpus: Leipzig Corpora Collection, Universität Leipzig,
  **CC BY 4.0**.
- The processed files are derived data. Keep the attribution and license
  notices when redistributing them.

## Virtual dictionary sheets

The app exposes levels 1–20 as virtual sheets, without creating a JSON file per
level. The path format is:

```text
dictionary://<pair_id>/<level>
```

Examples:

```text
dictionary://en_fr/1
dictionary://fr_de/20
```

`FicheLib` detects these paths and `DictionarySheetLib` builds the sheet on
demand by reading the requested level from the pair's `.jsonl.gz` file. The
sheet ID is stable, e.g. `dictionary_en_fr_level_1`, so quiz mastery tracking
works across sessions. Level 21 is not exposed as a sheet: it contains words
that never appeared in the frequency corpus.

The sheet elements use the pair's real language codes:

```json
{
  "entry_…": {
    "importance": {"default": 0.5},
    "en": ["house"],
    "fr": ["maison", "chambre"]
  }
}
```

Loading a level decompresses the whole pair file once, then parses only the
requested level. Loaded sheets are cached in `Global.loaded_fiches` like normal
sheets.

## Rebuilding

The corpora are kept outside the repository, on the D: drive by default:

```text
D:/nalang_tmp/corpora/
D:/nalang_tmp/corpora_extracted/
```

Download the three Leipzig corpora:

```bash
mkdir -p /d/nalang_tmp/corpora
cd /d/nalang_tmp/corpora
for lang in eng fra deu; do
  curl -L -o "${lang}_news_2020_1M.tar.gz" \
    "https://downloads.wortschatz-leipzig.de/corpora/${lang}_news_2020_1M.tar.gz"
done
```

Extract the sentence files:

```bash
mkdir -p /d/nalang_tmp/corpora_extracted
cd /d/nalang_tmp/corpora_extracted
for lang in eng fra deu; do
  tar xzf "/d/nalang_tmp/corpora/${lang}_news_2020_1M.tar.gz" \
    "${lang}_news_2020_1M/${lang}_news_2020_1M-sentences.txt"
done
```

Rebuild:

```bash
cd "C:/Users/Cerisara Nathan/Documents/GitHub/NaLang"
PYTHONIOENCODING=utf-8 python tools/build_frequency_dictionaries.py \
  --apply \
  --corpus-dir /d/nalang_tmp/corpora_extracted
```

The script uses roughly 1.1 GB of temporary disk space for the compressed and
extracted corpora, well below the 10 GB limit.
