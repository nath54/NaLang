# Content guide

This document describes the shipped learning content and the rules for lesson
vocabulary sheets, exercises and curricula.

## Current course coverage

| Pair | Lessons | Units | Exercises | Handcrafted lesson sheets |
| --- | ---: | ---: | --- | --- |
| `fr→de` | 68 | 10 | All lessons | Yes, all 68 |
| `en→fr` | 80 | 43 | All lessons | Yes, all 80 |

### Existing content inventory

The application currently has two complete learning paths and five legacy course-only
pairs:

| Pair | Course texts | Curriculum | Exercises | Lesson sheets | Status |
| --- | ---: | --- | --- | --- | --- |
| `fr→de` | 68 | 10 units / 68 lessons | 68 lessons | 68 handcrafted | Complete |
| `en→fr` | 80 | 44 units / 80 lessons | 80 lessons | 80 handcrafted | Complete |
| `fr→es` | 46 | 8 units / 46 lessons | 46 lessons | 46 handcrafted | Complete |
| `fr→en` | 55 | 9 units / 55 lessons | 55 lessons | 55 handcrafted | Complete |
| `fr→kr` | 59 | 8 units / 59 lessons | 59 lessons | 59 handcrafted | Complete |
| `fr→cn` | 67 | 8 units / 67 lessons | 67 lessons | 67 handcrafted | Complete |
| `fr→jp` | 69 | 8 units / 69 lessons | 69 lessons | 69 handcrafted | Complete |
| `de→fr` | 42 | 7 units / 42 lessons | 42 lessons | 42 handcrafted | In progress |
| `fr→it` | 85 | 14 units / 85 lessons | 85 lessons | 85 handcrafted | Complete |

`fr→es` (46 lessons), `fr→en` (55 lessons) and `fr→kr` (59 lessons) are now complete
with beginner units, curricula, exercise banks and handcrafted sheets. `fr→cn` (67 lessons) is now complete with a beginner unit, curricula, exercise banks and
handcrafted sheets. `fr→jp` (69 lessons) is now complete with a beginner unit, curricula, exercise banks and
handcrafted sheets. All seven legacy course pairs now have complete curricula, exercise
banks and lesson sheets. A handcrafted `de→fr` path is in progress with 42 lessons (beginner, grammar, verbs/tenses, pronouns/comparisons, everyday-life, advanced-grammar and compound-tenses/reported-speech units); more units will be added in later packs. The handcrafted `fr→it` path is complete with 85 lessons across 14 units and 6 bilingual dialogues, covering foundations, grammar, pronunciation, vocabulary, culture, practical situations, and revisions.

`ru` data has been removed from the source content.

## Handcrafted lesson sheets

Lesson sheets are stored in
`data/fiches/<src>_<dst>/<theme>/lesson_<src>_<dst>_<lesson_id>.json` and must
remain handcrafted. Do not reintroduce an automatic sheet generator.

Rules:

- Include only elements actually taught by the lesson: target vocabulary, table cells,
  key forms and expressions explicitly presented as learning targets.
- Do not include incidental words from example sentences unless they are taught as
  vocabulary.
- For declension/conjugation tables, use one element per cell. Put the grammatical
  context on the source-language prompt side, e.g.
  - `fr→de`: `article défini masculin (nominatif)` → `der`
  - `en→fr`: `je (parler)` → `parle`
- Keep source prompts unambiguous within a sheet: one source prompt must map to one
  clear answer.
- Keep schema v2 and include the `lesson` and `curriculum` metadata.
- `tools/build_en_fr_content.py` must only rebuild curriculum/exercises and preserve
  handcrafted sheets.
- Missing `fr→de` exercises can be regenerated with `tools/generate_missing_exercises.py`.

## Curriculum and exercises

- Curriculum manifests live in `data/curriculum/<src>_<dst>.json`.
- Courses live in `data/cours/<src>_<dst>/`.
- Exercises live in `data/exercises/<src>_<dst>/`.
- Fiches are organized under `data/fiches/` by language pair, then theme:
  - lesson sheets: `data/fiches/<src>_<dst>/<theme>/lesson_<src>_<dst>_*.json`
    where `<theme>` matches the top-level course folder in lower case
    (`debutant`, `grammaire`, `conjugaison`, `vocabulaire`, etc.);
  - dictionaries: `data/fiches/<src>_<dst>/dictionnaire/dictionary_*.json`;
  - paired vocabulary: `data/fiches/<src>_<dst>/vocabulaire/100_*.json`;
  - shared legacy sheets: `data/fiches/multilingue/<theme>/<name>.json`.
- Discovery is recursive for both `data/fiches/` and `user://custom_fiches/`.
  Fiche filenames must be unique within each root, so the app exposes stable
  flat aliases (`<root>/<filename>.json`) and resolves them to real nested
  paths via its startup index. Existing flat `sheet` references therefore
  remain valid; the `sheet` field in a curriculum lesson is also accepted as a
  path relative to `data/fiches/` (for example
  `fr_de/debutant/lesson_fr_de_l_debutant_alphabet.json`).
- Keep every path under `data/` ASCII, without spaces or apostrophes.
- `data/verify_errors.py` validates BBCode tags in course texts.

## Validation

Run before committing content changes:

```bash
pytest -q
python data/verify_errors.py
python -m pytest tests/test_data.py
godot --headless --path . res://tests/test_runner.tscn
```

The data tests validate schema, curriculum references, exercise files and unique
lesson-sheet prompts.

## Adding a new language pair

1. Add course texts under `data/cours/<src>_<dst>/`.
2. Add matching exercises under `data/exercises/<src>_<dst>/`.
3. Add a curriculum manifest under `data/curriculum/<src>_<dst>.json`.
4. Add a sheet for each lesson, or reuse/create compatible sheets with both languages.
5. Add UI translations if the source language needs a new UI locale.
6. Validate BBCode, data tests and Godot headless tests.
7. Document the pair's actual availability in README and in the app where relevant.

## Content expansion plan

Writing all remaining content is a large effort. Work should be done in small,
validatable packs rather than in one large pass.

### Definition of done for a language pair

A pair is considered complete when:

1. Its `data/curriculum/<src>_<dst>.json` manifest lists all units and lessons.
2. Every lesson has an audited course text in `data/cours/<src>_<dst>/`.
3. Every lesson has a valid exercise bank in `data/exercises/<src>_<dst>/`.
4. Every lesson has a handcrafted sheet in
   `data/fiches/<src>_<dst>/<theme>/lesson_<src>_<dst>_*.json`.
5. `pytest`, `data/verify_errors.py`, Godot headless tests and `gdlint` pass.
6. The pair is documented in README and visible in the app.

### Phase 0 — Content tooling and audit

- [x] Add a lightweight content coverage report script showing, per pair, missing
      curriculum entries, course texts, exercises and lesson sheets:
      `python tools/content_coverage_report.py` (use `--pair fr_es --verbose` for details).
- [ ] Make sure data tests report failures per pair and per lesson.
- [ ] Keep the handcrafted lesson-sheet rules in this guide as the authoring reference.
- [ ] Decide the order of legacy pairs with the maintainer before starting bulk work.

### Phase 1 — Finish existing legacy pairs

Recommended order (adjustable): complete the smallest legacy pair first to establish
the workflow, then continue by priority.

1. `fr→es` — complete (46 lessons including beginner unit)
2. `fr→en` — 49 lessons
3. `fr→kr` — 53 lessons
4. `fr→cn` — 61 lessons
5. `fr→jp` — 63 lessons

For each pair, work in packs:

- **Pack A — audit and structure:** review legacy texts, fix BBCode/consistency issues,
  group lessons into units and create the curriculum manifest.
- **Pack B — beginner unit:** complete `u0_debutant` (6 lessons) with exercises and
  handcrafted sheets so the pair is usable immediately.
- **Pack C — core grammar and vocabulary:** add exercises/sheets lesson by lesson,
  usually 5–10 lessons per batch, validating after every pack.
- **Pack D — advanced lessons:** finish the remaining lessons and audit the whole pair.

Progress:

- `fr→es`: Pack A done — legacy 40 lessons structured in 7 units with 40 exercise
  banks; malformed BBCode fixed in `Prepositions.txt`, `Alphabet.txt` and
  `Sons_Specifiques.txt`; negation example corrected in `Negation.txt`.
- `fr→es`: Pack B done — `u0_debutant` added with 6 lessons, 6 exercise banks and
  6 handcrafted sheets (46 lessons total in 8 units).
- `fr→es`: all 46 handcrafted lesson sheets complete; pair finished.
- `fr→en`: Pack A done — legacy 49 lessons structured in 8 units with 49 exercise banks;
  malformed BBCode fixed in six legacy texts; `Faux_Amis.txt` Russian typo fixed.
- `fr→en`: Pack B done — `u0_debutant` added with 6 lessons, 6 exercise banks and
  6 handcrafted sheets (55 lessons total in 9 units).
- `fr→en`: all 55 handcrafted lesson sheets complete; pair finished.
- `fr→kr`: Pack A done — legacy 53 lessons structured in 7 units with 53 exercise banks;
  malformed BBCode fixed in six legacy texts.
- `fr→kr`: Pack B done — `u0_debutant` added with 6 lessons, 6 exercise banks and
  6 handcrafted sheets (59 lessons total in 8 units).
- `fr→kr`: all 59 handcrafted lesson sheets complete; pair finished.
- `fr→cn`: Pack A done — legacy 61 lessons structured in 7 units with 61 exercise banks;
  malformed BBCode fixed in nine legacy texts.
- `fr→cn`: Pack B done — `u0_debutant` added with 6 lessons, 6 exercise banks and
  6 handcrafted sheets (67 lessons total in 8 units).
- `fr→cn`: all 67 handcrafted lesson sheets complete; pair finished.
- `fr→jp`: Pack A done — legacy 63 lessons structured in 8 units with 63 exercise banks;
  malformed BBCode fixed in eleven legacy texts.
- `fr→jp`: Pack B done — `u0_debutant` added with 6 lessons, 6 exercise banks and
  6 handcrafted sheets (69 lessons total in 8 units).
- `fr→jp`: all 69 handcrafted lesson sheets complete; all legacy pairs are now finished.
- `de→fr`: Pack B done — handcrafted `u0_debutant` added with 6 lessons, 6 exercise
  banks and 6 handcrafted lesson sheets.
- `de→fr`: Pack C1 done — handcrafted `u1_grammaire_bases` added with 6 lessons, 6 exercise
  banks and 6 handcrafted lesson sheets (12 lessons total).
- `de→fr`: Pack C2 done — handcrafted `u2_verbes_et_temps` added with 6 lessons, 6 exercise
  banks and 6 handcrafted lesson sheets (18 lessons total).
- `de→fr`: Pack C3 done — handcrafted `u3_pronoms_comparaisons` added with 6 lessons, 6 exercise
  banks and 6 handcrafted lesson sheets (24 lessons total).
- `de→fr`: Pack C4 done — handcrafted `u4_vie_quotidienne` added with 6 lessons, 6 exercise
  banks and 6 handcrafted lesson sheets (30 lessons total).
- `de→fr`: Pack C5 done — handcrafted `u5_grammaire_avancee` added with 6 lessons, 6 exercise
  banks and 6 handcrafted lesson sheets (36 lessons total).
- `de→fr`: Pack C6 done — handcrafted `u6_temps_composes_discours` added with 6 lessons, 6 exercise
  banks and 6 handcrafted lesson sheets (42 lessons total).
- `fr→it`: Pack B done — handcrafted `u0_debutant` and `u1_grammaire_bases` added with
  12 lessons, 12 exercise banks and 12 handcrafted lesson sheets.
- `fr→it`: Pack C1 done — handcrafted `u2_pronoms` added with 6 lessons, 6 exercise
  banks and 6 handcrafted lesson sheets (18 lessons total).
- `fr→it`: Pack C2 done — handcrafted `u3_temps` added with 6 lessons, 6 exercise
  banks and 6 handcrafted lesson sheets (24 lessons total).
- `fr→it`: Pack C3 done — handcrafted `u4_modes` added with 6 lessons, 6 exercise
  banks and 6 handcrafted lesson sheets (30 lessons total).
- `fr→it`: Pack C4 done — handcrafted `u5_grammaire_avancee` added with 6 lessons, 6 exercise
  banks and 6 handcrafted lesson sheets (36 lessons total).
- `fr→it`: Pack C5 done — handcrafted `u6_vie_quotidienne` added with 6 lessons, 6 exercise
  banks and 6 handcrafted lesson sheets (42 lessons total).
- `fr→it`: Pack C6 done — handcrafted `u7_prononciation_culture` added with 6 lessons, 6 exercise
  banks and 6 handcrafted lesson sheets (48 lessons total).
- `fr→it`: Pack C7 done — handcrafted `u8_grammaire_precisions` added with 6 lessons, 6 exercise
  banks and 6 handcrafted lesson sheets (54 lessons total).
- `fr→it`: Pack C8 done — handcrafted `u9_vie_pratique` added with 6 lessons, 6 exercise
  banks and 6 handcrafted lesson sheets (60 lessons total).
- `fr→it`: Pack C9 done — handcrafted `u10_grammaire_avancee_2` added with 6 lessons, 6 exercise
  banks and 6 handcrafted lesson sheets (66 lessons total).
- `fr→it`: Pack C10 done — handcrafted `u11_vocabulaire_thematique` added with 6 lessons, 6 exercise
  banks and 6 handcrafted lesson sheets (72 lessons total).
- `fr→it`: Pack C11 done — handcrafted `u12_culture_et_situations` added with 6 lessons, 6 exercise
  banks and 6 handcrafted lesson sheets (78 lessons total).
- `fr→it`: Pack C12 done — handcrafted `u13_revisions` added with 6 lessons, 6 exercise
  banks and 6 handcrafted lesson sheets (84 lessons total); 6 bilingual dialogues added.
- `fr→it`: pronunciation refinement — enriched alphabet, consonant and accent lessons,
  added the `-tré` compound-number rule and an advanced pronunciation lesson
  (85 lessons total).

### Phase 2 — Add new source-language pairs

Do not attempt all source/target combinations at once. Add a few high-value pairs,
each starting with a small beginner path and expanding in packs.

Suggested first candidates:

1. `en→es` — English source, Spanish target; six-lesson beginner unit first.
2. `en→de` — English source, German target; six-lesson beginner unit first.
3. Then choose additional pairs such as `es→en`, `de→en`, `es→fr` or `de→fr`
   based on demand.

For each new pair:

- create `data/cours/<src>_<dst>/`, `data/curriculum/<src>_<dst>.json` and
  `data/exercises/<src>_<dst>/`;
- adapt explanations, examples and prompts to the source language;
- create handcrafted lesson sheets scoped to each lesson;
- test the pair end-to-end in the app before expanding further units.

### Phase 3 — Continuous quality

- Release after each complete pair or meaningful batch of lessons.
- Keep the coverage inventory here up to date.
- Prefer fixing content in small commits with tests rather than large unreviewed batches.
