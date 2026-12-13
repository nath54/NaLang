# WikDict dictionary data

This directory contains the WikDict SQLite dictionaries used as the broad,
community-maintained lexical base for NaLang.

## Source and edition

- Source: <https://www.wikdict.com/>
- Download: <https://download.wikdict.com/dictionaries/sqlite/2_2026-11/>
- Edition: `2_2026-11` (WikDict release dated 2026-11-26)
- Upstream data: Wiktionary contributors, extracted through DBnary/WikDict
- License: **Creative Commons Attribution-ShareAlike 4.0 International**
  (`CC BY-SA 4.0`)
- Full license text: [`LICENSE-CC-BY-SA-4.0.txt`](LICENSE-CC-BY-SA-4.0.txt)
  (the copy bundled with the app is in `res/licenses/CC-BY-SA-4.0.txt`)

## Files

| File | Direction |
|---|---|
| `en-fr.sqlite3` | English → French |
| `fr-en.sqlite3` | French → English |
| `fr-de.sqlite3` | French → German |
| `de-fr.sqlite3` | German → French |
| `en-de.sqlite3` | English → German |
| `de-en.sqlite3` | German → English |

Checksums are listed in [`SHA256SUMS.txt`](SHA256SUMS.txt).

The directory contains a `.gdignore` file so Godot does not scan or export the
large raw SQLite sources. The in-app licenses page reads the small license text
from `res/licenses/` instead.

## Attribution

The dictionary data is derived from Wiktionary:

> Dictionary data from Wiktionary contributors, extracted via DBnary and
> distributed by WikDict, is licensed under CC BY-SA 4.0.

When redistributing the data or a modified version of it, keep this attribution,
the license notice, and a link to the license. Modified dictionary databases
must be shared under CC BY-SA 4.0. The NaLang application code remains under its
own MIT license; the dictionary data is a separate work.

## Processed output

The frequency-ranked runtime dictionaries generated from these sources live in
[`../processed/`](../processed/). See that directory's `README.md` for the
schema, corpus method, and rebuild instructions.

## Notes

- These files are raw source data for the dictionary build pipeline. They are
  not parsed directly by the Godot runtime yet.
- The SQLite files contain translations and lookup data. For a learner-facing
  dictionary, combine them with the curated course sheets, add gender/articles
  and usage examples, and generate a compact runtime index.
- WikDict data is machine-generated and may contain incomplete or noisy entries.
  Curate the core vocabulary before shipping it as a learner dictionary.
