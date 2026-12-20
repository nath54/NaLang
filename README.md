# NaLang

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Godot Engine](https://img.shields.io/badge/Godot-4.7.2-478cbf?logo=godotengine&logoColor=white)](https://godotengine.org)

NaLang is a cross-platform language-learning application built with Godot 4. It combines
hierarchical grammar and vocabulary courses with customizable flashcards and adaptive quizzes,
and tracks per-word knowledge so practice focuses where it matters.

## Features

- **Structured courses** — browse grammar, conjugation, vocabulary, culture, and writing
  lessons organized as a tree of BBCode documents.
- **Beginner fr→de path** — six foundational lessons (alphabet, greetings, pronouns, essential
  verbs, numbers, simple sentences, noun gender) placed before the grammar roadmap, with
  matching exercises and early-vocabulary sheets.
- **English→French path** — six beginner lessons in English (alphabet and pronunciation,
  greetings, pronouns and essential verbs, numbers and age, simple sentences and questions,
  gender and articles), plus a grammar core covering gender, plural forms, articles,
  adjectives, pronouns, present-tense verbs, past tenses, the future, negation and questions,
  prepositions/conjunctions, the plus-que-parfait, conditional and subjunctive moods,
  expressions of quantity, idioms/proverbs, liaison and rhythm, adverbs, dates and time,
  the passive voice, indirect speech, the gerund/present participle, indefinite pronouns,
  the future perfect, the past conditional, the past subjunctive, past participles,
  relative clauses, infinitive constructions, possessive/demonstrative adjectives,
  time/place prepositions, the pronouns y/en, pronoun order, c'est vs il est, savoir vs
  connaître, temps/fois and duration nouns, bon vs bien, advanced negation,
  interrogative words, the literary tenses (passé simple, passé antérieur,
  imparfait du subjonctif), faux amis, informal/spoken French, writing conventions,
  francophone variants, and specialized vocabulary, plus thematic vocabulary for food,
  shopping, travel, work, family, health, weather, hobbies, technology, and
  politeness/everyday expressions. Every lesson has matching exercises and a lesson sheet.
- **Complete fr→de roadmap** — 68 lessons across 10 units, from beginner basics to advanced
  conjugation, grammar, quantities, proverbs, and pronunciation. Every lesson has exercises
  and a generated vocabulary sheet.
- **Built-in vocabulary** — themed sheets including early fr/de sets for greetings, numbers,
  essential verbs, everyday objects, food, adjectives, and grammar words.
- **Custom vocabulary sheets** — create, edit, and delete personal sheets with any number of
  languages per element.
- **Two quiz modes** — flip cards (self-assessment) or type the translation (fuzzy matching
  with partial credit).
- **Adaptive selection** — questions are weighted by each element's importance and the
  learner's estimated knowledge, with a configurable exploration factor.
- **Progress tracking** — every answer is appended to a JSONL history; derived state can be
  rebuilt from it, and scores use a configurable moving average.
- **Bilingual conversations** — side-by-side dialogue examples with alternating alignment.
- **Localized UI** — French and English out of the box, with a CSV-based translation system
  designed for adding more locales.
- **Offline dictionary source data** — WikDict SQLite dictionaries for English↔French,
  French↔German, and English↔German are bundled as source data for the future dictionary
  and translation features. They are licensed CC BY-SA 4.0 and attributed in the in-app
  licenses page.
- **Frequency-ranked dictionary packs** — processed JSONL dictionaries for all six
  directions, sorted into 20 frequency levels plus a level 21 for unseen words. Levels
  are computed from 1M-sentence Leipzig news corpora per language.
- **Dictionary sheets** — the 10,000 most frequent entries of en→fr, fr→en,
  fr→de and de→fr are shipped as ordinary sheet files, split into parts of at
  most 1,000 elements. Duplicate lemmas are disambiguated with their part of
  speech in parentheses, e.g. `de (préposition)`. No runtime virtual-sheet layer
  is needed.
- **In-app licenses page** — accessible from Settings, with third-party attribution,
  the CC BY-SA 4.0 notice, and the full license text.
- **Persistent preferences** — learning language pair, UI locale, and quiz settings are stored
  in `user://settings.json`.

## Languages

**UI locales:** French (`fr`) and English (`en`). Translations live in `res/i18n/ui.csv`.

**Learning languages:** Spanish, English, German, Chinese/Mandarin, Japanese, and Korean.

**Source language:** the app is built around a source/target pair
(`current_lang_src` → `current_lang_dst`). Complete courses with curricula, exercises and
handcrafted lesson sheets currently exist for `fr→de` (68 lessons), `en→fr` (80 lessons),
`fr→es` (46 lessons), `fr→en` (55 lessons) and `fr→kr` (59 lessons), including beginner
units for the newer paths. `fr→cn` now has a 67-lesson curriculum (including a beginner unit), exercise banks and
67 handcrafted lesson sheets. `fr→jp` now has a 69-lesson curriculum (including a beginner unit), exercise banks and
69 handcrafted lesson sheets. All seven legacy course pairs now have complete curricula,
exercise banks and lesson sheets. A handcrafted `de→fr` path is in progress (36 lessons: beginner unit,
grammar unit, verbs/tenses unit, pronouns/comparisons unit, everyday-life unit and advanced-grammar unit) and will be expanded in later packs. Sheets
support arbitrary language pairs, so quizzes work for other source languages as soon as
matching sheets exist. Adding a new source language requires:

1. course content under `data/cours/<src>_<dst>/`;
2. sheets containing both `<src>` and `<dst>`;
3. optionally, UI translations for that source language in `res/i18n/ui.csv`.

**en→fr roadmap:** `data/curriculum/en_fr.json` currently contains 80 lessons in forty-three units:
`u0_debutant` (alphabet, greetings, pronouns and essential verbs, numbers, simple sentences,
gender), `u1_bases` (gender, plural, definite/indefinite/partitive articles),
`u2_noms_adjectifs` (adjective agreement, placement, comparatives, superlatives),
`u3_pronoms` (subject/stress, object, possessive, reflexive, relative, and demonstrative
pronouns), `u4_verbes_present` (regular -er/-ir/-re verbs, irregular verbs, imperative,
and pronominal verbs), `u5_temps_passes` (passé composé and imparfait),
`u6_futur` (futur proche and futur simple), `u7_phrases` (negation, questions, word
order, prepositions, and conjunctions), `u8_temps_avances` (passé récent and
plus-que-parfait), `u9_modes` (conditionnel and subjonctif),
`u10_quantites_idiomes` (quantity expressions, idioms, and proverbs),
`u11_prononciation` (liaison, elision, nasal vowels, and rhythm),
`u12_adverbes_nombres` (adverbs, numbers, dates, and time),
`u13_voix_discours` (passive voice and indirect speech),
`u14_formes_verbales` (gerund and present participle), `u15_vie_quotidienne` (food,
shopping, clothes, and payment), `u16_voyages` (transport, tickets, hotels, and
directions), `u17_travail_famille` (jobs, the workplace, family, and relationships),
`u18_sante` (the body, symptoms, doctor visits, and emergencies), `u19_meteo` (weather,
seasons, and forecasts), `u20_loisirs` (sports, arts, and outdoor activities), and
`u21_technologie` (devices, the internet, and social media), `u22_pronoms_indefinis`
(indefinite pronouns), `u23_futur_anterieur` (the future perfect), `u24_subjonctif_passe`
(the past subjunctive), `u25_propositions_relatives` (relative clauses),
`u26_politesse` (polite basics, requests, and everyday expressions), `u27_infinitif`
(infinitive constructions), `u28_determinants` (possessive and demonstrative adjectives),
`u29_temps_lieux` (duration/time prepositions and countries/cities),
`u30_conditionnel_passe` (the past conditional), `u31_participe_passe` (the past
participle), `u32_pronoms_avances` (y/en and pronoun order), `u33_distinctions`
(c'est vs il est, savoir vs connaître, bon vs bien), `u34_temps_negation` (temps/fois
and advanced negation), `u35_interrogatifs` (quel, lequel, qu'est-ce qui/que, si),
`u36_passe_simple` (the literary past tense), `u37_passe_anterieur` (the literary
prior-past tense), `u38_imparfait_subjonctif` (the literary imperfect subjunctive),
`u39_faux_amis` (false friends), `u40_francais_familier` (informal and spoken French),
`u41_conventions_ecriture` (punctuation, guillemets, and correspondence),
`u42_variantes_francophones` (Belgian, Swiss, Quebec, and African French), and
`u43_vocabulaire_specialise` (education, housing, banking, environment, politics, and media).
Each lesson has exercises in `data/exercises/en_fr/` and a handcrafted
`lesson_en_fr_<lesson_id>.json` sheet with `en` and `fr` elements, tightly scoped to the
lesson’s target vocabulary/grammar. After the exercises, the user validates the lesson
sheet; validated words count in the statistics page. The existing base sheets (greetings,
numbers, essential verbs, everyday objects, food, adjectives, grammar words) already
include English and French, so they are usable in en→fr quizzes. See
`docs/dev/CONTENT_GUIDE.md` for the content rules and coverage summary.

**fr→de roadmap:** `data/curriculum/fr_de.json` now contains 68 lessons in 10 units, starting
with `u0_debutant` in `data/cours/fr_de/Debutant/`. The beginner unit introduces noun gender
with a controlled vocabulary before the Genres/Articles lessons. Later units cover advanced
conjugation (`u7_conjugaison_avancee`), advanced grammar (`u8_grammaire_avancee`), and
expressions/pronunciation (`u9_expressions_et_prononciation`). Seven early-vocabulary sheets
are included in `data/fiches/` (greetings, numbers, essential verbs, everyday objects, food,
adjectives, grammar words).

Every fr→de lesson has exercises in `data/exercises/fr_de/` and its own
handcrafted `lesson_fr_de_<lesson_id>.json` sheet, tightly scoped to the lesson's target
vocabulary/grammar. After the exercises, the user validates the lesson sheet; the answers are
recorded as normal vocabulary tracking, so mastered lesson words contribute to the statistics
page. In the quiz sheet selector, **Select sheets of attempted lessons** adds all lesson sheets
for which at least one exercise has been attempted.

See `docs/dev/TODO.md` for the localization roadmap.

## Requirements

- **Godot 4.7.2** (GL Compatibility renderer).
- For Android exports: Android SDK Platform 37, Build-Tools 37.0.0, JDK 17, and the
  Godot Android build template installed in `android/`.
- For Web exports: the Godot 4.7.2 Web export templates installed in the editor
  (Editor → Manage Export Templates).
- Python 3.9+ for the data-maintenance scripts (optional).

## Running

```bash
# From the project root, with the Godot 4.7.2 binary on your PATH:
godot --path .

# Headless smoke test:
godot --headless --path . --quit
```

Or import the project in the Godot editor and press **Play**. The main scene is
`res://pages/menu_principal/MainMenu.tscn`.

## Testing

The project ships a dependency-free headless test runner and a pytest suite:

```bash
# GDScript tests (Lib math, tracking, quiz selection, course progress)
godot --headless --path . res://tests/test_runner.tscn

# Python tests (BBCode validator, sheet migration, shipped JSON data)
python -m pytest tests -q

# Lint
pip install "gdtoolkit==4.*"
gdlint global pages tests

# Everything at once
make check

# Local pre-push webapp check: tests + headless boot + real Web export
make check-webapp GODOT="D:/path/to/Godot_v4.7.2-stable_win64.exe"
```

CI runs the same checks on every push and pull request (`.github/workflows/ci.yml`).

On a fresh clone, let Godot import the project once (open the editor, or run
`godot --headless --editor --quit-after 5000 --path .`) before the boot smoke test.
The GDScript tests themselves do not need imported textures or fonts.

## Web export and GitHub Pages

The **Web** export preset writes an HTML5 build to `build/web/index.html`. It uses
`variant/thread_support=false`, so the game runs on static hosts such as GitHub Pages
without requiring COOP/COEP headers.

```bash
# Local HTML5 export (requires the Godot Web export templates)
godot --headless --path . --export-release "Web" build/web/index.html
```

Pushing to `main` also runs `.github/workflows/pages.yml`: it exports the Web build and
publishes it to the `gh-pages` branch while preserving `privacy.html`. In the repository
settings, set **Pages → Build and deployment → Source** to **Deploy from a branch**,
branch **gh-pages**, folder **/(root)**. The app is then available at
<https://nath54.github.io/NaLang/> and the privacy policy remains at
<https://nath54.github.io/NaLang/privacy.html>.

```bash
# Export every preset (Windows, Linux, Android APK/AAB and Web)
python tools/export_all.py --godot "D:/path/to/Godot_v4.7.2-stable_win64.exe"
```

## Project structure

```
global/                 Autoloads and domain modules
  Global.gd             Shared state and constants (settings/i18n facade)
  Lib.gd                Compatibility facade for the domain modules
  modules/              FileLib, FicheLib, DiscussionLib, CurriculumLib,
                        MasteryLib, QuizLib, TextLib, I18nLib, SettingsLib,
                        BackupLib
  Tracking.gd           Answer history, derived state, scoring config
  CourseProgress.gd     Course lesson mastery state
pages/                  UI scenes and scripts
  menu_principal/
    FichesCustom/       Sheet list, viewer, editor
    Quiz/               Quiz setup, cards, typed answers, results
    Discussions/        Bilingual dialogue viewer
    NotionsImportantes/ Course browser
    Parametres/         Settings, language pair and UI locale selection,
                        licenses page
data/
  fiches/               Vocabulary sheets and lesson sheets (JSON, schema v2)
  cours/                BBCode courses, one directory per language pair
  curriculum/           Lesson roadmaps (JSON, one per language pair)
  exercises/            Exercise banks (JSON, aligned with the curriculum)
  discussions/          Bilingual dialogues (JSON)
  dictionary/           Third-party dictionary source data (WikDict SQLite)
                        and processed frequency-ranked dictionary packs
  templates/            Authoring templates (not loaded by the game)
  prompt_cours.txt      Prompt used to generate course content
  prompt_discussion.txt Prompt used to generate dialogues
  language-codes.json   ISO language codes for BBCode validation
  verify_errors.py      BBCode tag validator
res/
  AppTheme.tres         Light app theme + reusable type variations
  DarkAppTheme.tres     Dark theme with the same variation names
  Theme/                Shared StyleBox resources
  i18n/ui.csv           UI translations (English source strings → locales)
  licenses/             Third-party license texts bundled with the app
  Flags/, icons/        Language flags and icons
  Merriweather/         UI font (SIL OFL)
tools/                  Python maintenance scripts (incl. ascii_paths.py)
tests/                  Headless GDScript tests + pytest suite
.github/workflows/      CI (lint, pytest, headless Godot tests) and Pages deployment
Makefile                Local check targets
docs/dev/               Technical roadmap, content guide and codebase inventory
```

### Dictionary data

The `data/dictionary/wikdict/` directory contains WikDict SQLite dictionaries for
`en-fr`, `fr-en`, `fr-de`, `de-fr`, `en-de`, and `de-en`. They come from the WikDict
`2_2026-11` release and are licensed CC BY-SA 4.0. See
`data/dictionary/wikdict/README.md` for attribution, source links, checksums, and the
full license text.

The `data/dictionary/processed/` directory contains the generated frequency-ranked
dictionary packs: six `.jsonl.gz` pair dictionaries, three per-language frequency
tables, and an `index.json` manifest. Each source-language headword is assigned to
level 1 (most frequent) through level 20 (least frequent seen), or level 21 when it
never occurs in the corpus. Equal frequencies are ordered by shorter word first, then
a deterministic pseudo-random SHA-256 tie-break. Frequency counts come from 1M-sentence
Leipzig news corpora per language (CC BY 4.0). See
`data/dictionary/processed/README.md` for the schema and rebuild instructions.
The raw SQLite files are build inputs; the current app does not query them at runtime.

## Theme variations

Scenes no longer embed `StyleBoxFlat` resources. Reusable styles are defined as theme
type variations in `res/AppTheme.tres` and `res/DarkAppTheme.tres`, then applied with
`theme_type_variation`:

- `CardButton` — large white card button (fiches, discussions)
- `WhiteCard` / `WordChip` — white card panels
- `PurpleCard` / `PurpleCardPanel` — purple cards (elements, language selection)
- `ListRow` — dark list row
- `DiscussionBubble` — rounded dialogue bubble
- `CoursePanel` — soft lavender course panel
- `PopupCard` — modal/popup panel
- `SelectionPanel` — large rounded selection modal

Any new theme must define the same variation names to switch cleanly at runtime.

## Data formats

### Vocabulary sheets (schema v2)

```json
{
  "schema": 2,
  "id": "animaux",
  "name": { "fr": "Les animaux", "en": "Animals", "es": "Los animales" },
  "langs": ["fr", "en", "es"],
  "elements": {
    "<uuid>": {
      "importance": { "default": 0.5, "es": 0.8 },
      "frequency": { "es": 5.1 },
      "fr": ["mammifère"],
      "en": ["mammal"],
      "es": ["mamífero"]
    }
  }
}
```

- `id` is stable and used by progress tracking.
- `elements` maps stable element IDs to per-language word arrays.
- `importance` and `frequency` can be numbers or per-language dictionaries.
- Legacy sheets (`elements` as an array) are normalized at load time.

### Lesson sheets

Each fr→de curriculum lesson has a matching sheet in `data/fiches/lesson_fr_de_<id>.json`.
The curriculum lesson stores the filename in its `sheet` field. Lesson sheets use the same
schema v2 and add `lesson` and `curriculum` metadata. They are handcrafted, not generated; see
`docs/dev/CONTENT_GUIDE.md` for the curation rules.

Missing fr→de exercises can be generated deterministically with:

```bash
python tools/generate_missing_exercises.py          # dry run
python tools/generate_missing_exercises.py --apply  # write exercises and curriculum
```

### Conversations

```json
{
  "name": { "fr": "Se présenter", "en": "Introducing yourself" },
  "langs": ["fr", "en"],
  "discussion": {
    "fr": ["Bonjour !", "Je m'appelle..."],
    "en": ["Hello!", "My name is..."]
  }
}
```

### User settings

`global/modules/SettingsLib.gd` owns `user://settings.json` and exposes
`check_setting(key, value?)`, `get_setting(key)` and `set_setting(key, value)` for
`lang_src`, `lang_dst`, `ui_locale` and `ui_theme` (plus `get_*` / `set_*` convenience
helpers). `reset_user_data_and_quit()` removes `settings.json`, `custom_fiches/` and
`tracking/`, restores the default settings and quits the app. The settings page also
exposes the interface language and theme selectors; changes are persisted immediately
and the theme is applied to the scene-tree root.

### User data backup

The settings page can export/import `user://settings.json`, `user://custom_fiches/` and
`user://tracking/` as a ZIP archive:

```
NaLangBackup/
  manifest.json
  settings.json
  custom_fiches/...
  tracking/...
```

`global/modules/BackupLib.gd` writes the manifest, validates paths on import, replaces
the current user data and reloads settings, translations and the theme.

### UI translations

Static `Label`, `Button`, `RichTextLabel` and placeholder texts authored in `.tscn` files
are passed through `tr()` when a scene becomes current and whenever the UI locale
changes. This keeps scene text translated on startup/mobile, where Godot's automatic
translation is not always triggered.

## Progress tracking

`global/Tracking.gd` stores data under `user://tracking/`:

- `history/<sheet_id>.jsonl` — append-only answer log;
- `state/<sheet_id>/<src>_<dst>.json` — derived scores, attempt counts, and recent answers;
- `config.json` — scoring and question-selection parameters.

Scores use a moving average (`old_weight`, `new_weight`) over the last `last_n` answers.
Question selection combines element importance and `1 - knowledge`, controlled by `alpha`,
`beta`, and `explore`.

## Maintenance tools

```bash
# Migrate legacy sheets to schema v2
python tools/migrate_fiches.py

# Recompute importance from word frequency (requires wordfreq)
pip install wordfreq
python tools/compute_importance.py --dry-run

# Validate BBCode tags in generated courses
python data/verify_errors.py

# Export every preset (including Web) and write build/SHA256SUMS-<version>.txt
python tools/export_all.py --godot "D:/path/to/Godot_v4.7.2-stable_win64.exe"

# Publish the release and upload build artifacts to GitHub
python tools/publish_release.py --dry-run
python tools/publish_release.py
```

## Localization

- UI strings are keyed by their English source text in `res/i18n/ui.csv`; the other columns
  provide the translations. Keys must stay ASCII (Godot's optimized translation hashes
  non-ASCII keys differently on Android).
- `I18nLib.load_translations()` reads the CSV at runtime when it is available (editor) and
  falls back to the generated `Translation` resources in exports.
- `TranslationServer.set_locale()` is driven by `Global.ui_locale`, persisted in
  `user://settings.json`.
- To add a locale, add a column to `ui.csv`, add the locale code to
  `Global.SUPPORTED_UI_LOCALES`, and add it to the selector in the language settings screen.
- Make sure `res/i18n/ui.csv` is included in export presets (the default "Export all
  resources" mode includes it).
- Dynamic strings in scripts are wrapped with `tr()`.
- Static scene text (`Label`, `Button`, `RichTextLabel`, placeholder text) is translated by
  `Global.translate_ui()` when a scene becomes current and whenever the UI locale changes.

## Privacy

Privacy policy: https://nath54.github.io/NaLang/privacy.html

## Contributing

- Keep GDScript identifiers in English, and make user-facing strings translatable via `tr()`.
- Run `make check` (or the individual commands from the Testing section) before opening a PR.
- Update `res/i18n/ui.csv` for any new UI string.
- Add course content under `data/cours/<src>_<dst>/` using the existing BBCode conventions.
- Keep every path under `data/` ASCII, without spaces or apostrophes (`tools/ascii_paths.py`
  can rename existing files and update the curriculum).
- See `docs/dev/TODO.md` for known gaps and planned work.

## License

Released under the **MIT License** — see [LICENSE](LICENSE).

## Credits

- Font: **Merriweather** as the main font, SIL Open Font License (`res/Merriweather/OFL.txt`).
- CJK fallback font: **Noto Sans CJK**, SIL Open Font License (`res/Fonts/NotoSansCJK-LICENSE.txt`).
- Language flags: see `res/Flags/` (verify and credit the original icon set before
  redistribution).
- Built with [Godot Engine](https://godotengine.org).
