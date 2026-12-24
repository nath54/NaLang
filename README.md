# NaLang

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Godot Engine](https://img.shields.io/badge/Godot-4.7.2-478cbf?logo=godotengine&logoColor=white)](https://godotengine.org)

NaLang is a cross-platform language-learning application built with Godot 4. It combines
structured language courses with vocabulary sheets, exercises, adaptive quizzes, and
per-word progress tracking.

## Features

- **Structured courses** — grammar, conjugation, vocabulary, culture, and pronunciation
  lessons stored as BBCode documents and organized into curricula and units.
- **Complete learning paths** — `fr→de`, `en→fr`, `fr→es`, `fr→en`, `fr→kr`, `fr→cn`,
  `fr→jp`, and `fr→it` are complete with curricula, exercises, and handcrafted lesson sheets.
- **In-progress `de→fr` path** — 42 handcrafted lessons across 7 units so far (beginner,
  grammar, verbs/tenses, pronouns/comparisons, everyday life, advanced grammar, compound
  tenses/reported speech).
- **Enriched `fr→it` path** — 85 handcrafted lessons across 14 units plus 6 bilingual
  dialogues, covering foundations, advanced grammar, pronunciation, thematic vocabulary,
  culture, and revision.
- **Lesson practice** — exercises after each lesson, optional quick quiz, and lesson-sheet
  validation whose mastered words feed vocabulary statistics.
- **Vocabulary sheets** — built-in sheets, frequency-ranked dictionary sheets, and custom
  sheets with any number of languages per element.
- **Two quiz modes** — flip cards (self-assessment) or typed translations with fuzzy
  matching and partial credit.
- **Adaptive selection** — questions are weighted by element importance and estimated
  knowledge, with a configurable exploration factor.
- **Progress and statistics** — answer history, mastery curves, global statistics, and
  focused progression views for lessons, sheets, and individual words.
- **Bilingual conversations** — side-by-side dialogue examples with alternating alignment.
- **Localized UI** — French, English, German, Spanish, Chinese, Japanese, and Korean UI
  translations in `res/i18n/ui.csv`.
- **Mobile and desktop UI** — light/dark themes, touch scrolling support, keyboard-friendly
  exercise flow, and a responsive layout.
- **HTML5 / GitHub Pages** — a Web export preset and automated deployment workflow.
- **Offline by default** — user settings, custom sheets, and tracking are stored locally and
  can be exported/imported as a ZIP backup.
- **Dictionary data** — WikDict source dictionaries and processed frequency-ranked packs for
  all six en/fr/de directions, plus dictionary sheets for `en→fr`, `fr→en`, `fr→de`, and
  `de→fr`.

## Languages

**UI locales:** `fr`, `en`, `de`, `es`, `cn`, `jp`, `kr`.

**Learning languages:** French, English, German, Spanish, Chinese/Mandarin, Japanese,
Korean, and Italian.

### Course coverage

| Pair | Lessons | Units | Status |
| --- | ---: | ---: | --- |
| `fr→de` | 68 | 10 | Complete |
| `en→fr` | 80 | 44 | Complete |
| `fr→es` | 46 | 8 | Complete |
| `fr→en` | 55 | 9 | Complete |
| `fr→kr` | 59 | 8 | Complete |
| `fr→cn` | 67 | 8 | Complete |
| `fr→jp` | 69 | 8 | Complete |
| `de→fr` | 42 | 7 | In progress |
| `fr→it` | 85 | 14 | Complete |

Every listed lesson currently has a course text, an exercise bank, and a handcrafted lesson
sheet. `de→fr` will continue to expand in later content packs. See
`docs/dev/CONTENT_GUIDE.md` for the full authoring rules, inventory, and expansion plan.

The app supports arbitrary source/target pairs: sheets containing both `<src>` and `<dst>`
work in quizzes as soon as matching course/sheet content exists.

## Requirements

- **Godot 4.7.2** (GL Compatibility renderer).
- For Android exports: Android SDK Platform 37, Build-Tools 37.0.0, JDK 17, and the Godot
  Android build template installed in `android/`.
- For Web exports: the Godot 4.7.2 Web export templates installed in the editor
  (Editor → Manage Export Templates).
- Python 3.9+ for data-maintenance scripts (optional).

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

The project ships a dependency-free headless GDScript test runner and a pytest suite:

```bash
# GDScript tests (Lib math, tracking, quiz selection, course progress, UI helpers)
godot --headless --path . res://tests/test_runner.tscn

# Python tests (data integrity, BBCode, dictionary packs, content coverage)
python -m pytest tests -q

# Lint
pip install "gdtoolkit==4.*"
gdlint global pages tests

# All standard checks
make check

# Stronger local pre-push check: standard checks + headless boot + real Web export
make check-webapp GODOT="D:/path/to/Godot_v4.7.2-stable_win64.exe"
```

CI runs the standard checks on every push and pull request
(`.github/workflows/ci.yml`). On a fresh clone, let Godot import the project once before the
boot smoke test:

```bash
godot --headless --editor --quit-after 5000 --path .
```

## Web export and GitHub Pages

The **Web** export preset writes an HTML5 build to `build/web/index.html`. It uses
single-threaded export (`variant/thread_support=false`) so it works on static hosts such as
GitHub Pages without COOP/COEP headers, and enables the touch virtual keyboard for mobile
browsers.

```bash
# Local HTML5 export (requires the Godot Web export templates)
godot --headless --path . --export-release "Web" build/web/index.html

# Export every preset (Windows, Linux, Android APK/AAB, Web)
python tools/export_all.py --godot "D:/path/to/Godot_v4.7.2-stable_win64.exe"
```

Pushing to `main` runs `.github/workflows/pages.yml`. The workflow has a lightweight gate:
it rebuilds the Web app only when the commit message matches the Web trigger regex
(`[web]`, `web:`, `web(scope):`, or a scoped conventional commit such as `fix(web): …`), or
when the workflow is started manually with `workflow_dispatch`. It then exports the Web build
and publishes it to the `gh-pages` branch while preserving `privacy.html`.

GitHub Pages should be configured as **Settings → Pages → Build and deployment → Deploy from
a branch → `gh-pages` / `(root)`**. The app is then available at
<https://nath54.github.io/NaLang/> and the privacy policy at
<https://nath54.github.io/NaLang/privacy.html>.

Before pushing risky app or Web changes, run:

```bash
python tools/check_webapp.py --godot "D:/path/to/Godot_v4.7.2-stable_win64.exe"
```

This validates tests, lint, headless boot, and a real Web export bundle.

## Project structure

```text
global/                 Autoloads and domain modules
  Global.gd             Shared state, UI translation, settings facade
  Lib.gd                Compatibility facade for domain modules
  Tracking.gd           Answer history, derived state, scoring config
  CourseProgress.gd     Course lesson mastery state
  modules/              BackupLib, CurriculumLib, DiscussionLib, ExerciseLib,
                        FicheLib, FileLib, I18nLib, MasteryLib, ProgressionLib,
                        QuizLib, SettingsLib, StatsLib, TextLib, UiLib
pages/                  UI scenes and scripts
  menu_principal/
    Discussions/        Bilingual dialogue viewer
    Exercices/          Exercise sessions for lessons
    FichesCustom/       Sheet list, viewer, editor
    MoreDataAndTools/   Additional tools/data screens
    NotionsImportantes/ Course browser and lessons
    Parametres/         Settings, language pair, UI locale, imports, licenses
    Progression/        Lesson/sheet/word progression views
    Quiz/               Quiz setup, cards, typed answers, results
    Statistiques/       Global statistics dashboard
    Welcoming/          First-run/welcome flow
data/
  fiches/               Vocabulary sheets and lesson sheets (JSON, schema v2)
  cours/                BBCode courses, one directory per language pair
  curriculum/           Lesson roadmaps (JSON, one per language pair)
  exercises/            Exercise banks aligned with the curricula
  discussions/          Bilingual dialogues (JSON)
  dictionary/           WikDict source data and processed dictionary packs
  templates/            Authoring templates (not loaded by the game)
  prompt_cours.txt      Prompt used for course authoring
  prompt_discussion.txt Prompt used for dialogue authoring
  language-codes.json   ISO language codes for BBCode validation
  verify_errors.py      BBCode tag validator
res/
  AppTheme.tres         Light app theme + reusable type variations
  DarkAppTheme.tres     Dark theme with the same variation names
  Fonts/                Font fallback resources + Noto Sans CJK (SIL OFL)
  Theme/                Shared StyleBox resources
  i18n/ui.csv           UI translations (English keys → locales)
  licenses/             Third-party license texts bundled with the app
  Flags/, icons/        Language flags and icons
  Merriweather/         Main UI font (SIL OFL)
tools/                  Python maintenance, content, export, and release scripts
tests/                  Headless GDScript tests + pytest suite
.github/workflows/      CI and GitHub Pages deployment
Makefile                Local check/export targets
docs/dev/               Roadmap, content guide, and codebase inventory
```

### Dictionary data

`data/dictionary/wikdict/` contains WikDict SQLite dictionaries for `en-fr`, `fr-en`,
`fr-de`, `de-fr`, `en-de`, and `de-en` (WikDict `2_2026-11`, CC BY-SA 4.0). See
`data/dictionary/wikdict/README.md` for attribution, source links, checksums, and license
text.

`data/dictionary/processed/` contains frequency-ranked packs: six `.jsonl.gz` pair
dictionaries, three per-language frequency tables, and an `index.json` manifest. Entries are
sorted from level 1 (most frequent) to level 20 (least frequent seen), with level 21 for
unseen words. Frequency counts come from 1M-sentence Leipzig news corpora per language
(CC BY 4.0). See `data/dictionary/processed/README.md` for schemas and rebuild instructions.

The raw SQLite files are build inputs; the app currently uses the processed dictionary sheets
and does not query the SQLite files at runtime.

## Theme variations

Scenes reuse theme type variations defined in `res/AppTheme.tres` and
`res/DarkAppTheme.tres` instead of embedding duplicated `StyleBoxFlat` resources:

- `CardButton` — large card button for sheets/discussions
- `WhiteCard` / `WordChip` — white card panels
- `PurpleCard` / `PurpleCardPanel` — purple cards
- `ListRow` — dark list row
- `DiscussionBubble` — rounded dialogue bubble
- `CoursePanel` — soft lavender course panel
- `PopupCard` — modal/popup panel
- `SelectionPanel` — large rounded selection modal

Any new theme must define the same variation names so runtime theme switching stays
consistent.

## Data formats

### Vocabulary sheets (schema v2)

```json
{
  "schema": 2,
  "id": "animaux",
  "name": { "fr": "Les animaux", "en": "Animals", "es": "Los animales" },
  "langs": ["fr", "en", "es"],
  "elements": {
    "<element-id>": {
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
- Legacy sheets with array-based `elements` are normalized at load time.

### Lesson sheets

Lesson sheets live in `data/fiches/<src>_<dst>/<theme>/lesson_<src>_<dst>_<lesson_id>.json`. Each curriculum
lesson references its sheet in the `sheet` field. They use schema v2 plus `lesson` and
`curriculum` metadata and remain handcrafted, not generated. See
`docs/dev/CONTENT_GUIDE.md` for the curation rules.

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

### User settings and backup

`global/modules/SettingsLib.gd` owns `user://settings.json` for `lang_src`, `lang_dst`,
`ui_locale`, and `ui_theme`. The settings page exposes language, locale, and theme selectors;
changes persist immediately. Reset functionality removes `settings.json`,
`custom_fiches/`, and `tracking/`, restores defaults, and quits.

`global/modules/BackupLib.gd` exports/imports `settings.json`, `custom_fiches/`, and
`tracking/` as a ZIP archive with a manifest, validates paths on import, replaces user data,
and reloads settings/translations/theme.

### UI translations

Static scene text (`Label`, `Button`, `RichTextLabel`, placeholders) is translated through
`Global.translate_ui()` when a scene becomes current and whenever the UI locale changes.
Dynamic strings in scripts are wrapped with `tr()`.

## Progress tracking

`global/Tracking.gd` stores data under `user://tracking/`:

- `history/<sheet_id>.jsonl` — append-only answer log
- `state/<sheet_id>/<src>_<dst>.json` — derived scores, attempt counts, recent answers
- `config.json` — scoring and question-selection parameters

Scores use a moving average (`old_weight`, `new_weight`) over the last `last_n` answers.
Question selection combines element importance and `1 - knowledge`, controlled by `alpha`,
`beta`, and `explore`. Lesson validation records answers on the lesson sheet so mastered
lesson words count in vocabulary and lesson mastery statistics.

## Maintenance tools

```bash
# Content coverage report for all pairs
python tools/content_coverage_report.py
python tools/content_coverage_report.py --pair fr_es --verbose

# Migrate legacy sheets to schema v2
python tools/migrate_fiches.py

# Recompute importance from word frequency (requires wordfreq)
pip install wordfreq
python tools/compute_importance.py --dry-run

# Validate BBCode tags in courses
python data/verify_errors.py

# Export every preset including Web and write build/SHA256SUMS-<version>.txt
python tools/export_all.py --godot "D:/path/to/Godot_v4.7.2-stable_win64.exe"

# Publish the current version as a GitHub release
python tools/publish_release.py --dry-run
python tools/publish_release.py
```

## Localization

- UI strings are keyed by their English source text in `res/i18n/ui.csv`; other columns hold
  translations. Keys must stay ASCII (Godot's optimized translation hashes non-ASCII keys
  differently on Android).
- `I18nLib.load_translations()` reads the CSV at runtime when available (editor) and falls
  back to generated `Translation` resources in exports.
- `TranslationServer.set_locale()` follows `Global.ui_locale`, persisted in
  `user://settings.json`.
- To add a locale, add a column to `ui.csv`, add the locale code to
  `Global.SUPPORTED_UI_LOCALES`, and add it to the selector in the language settings screen.
- Make sure `res/i18n/ui.csv` is included in export presets (included by the current presets).
- Dynamic strings use `tr()`; static scene text is handled by `Global.translate_ui()`.

## Privacy

Privacy policy: <https://nath54.github.io/NaLang/privacy.html>

## Contributing

- Keep GDScript identifiers in English and wrap user-facing strings with `tr()`.
- Run `make check` (and `make check-webapp` for Web-affecting changes) before opening a PR.
- Update `res/i18n/ui.csv` for any new UI string.
- Add course content under `data/cours/<src>_<dst>/` using the existing BBCode conventions.
- Keep every path under `data/` ASCII, without spaces or apostrophes (`tools/ascii_paths.py`
  can rename files and update curricula).
- Keep lesson sheets handcrafted and scoped to lesson content; do not reintroduce automatic
  sheet generation.
- See `docs/dev/TODO.md`, `docs/dev/CONTENT_GUIDE.md`, and
  `docs/dev/CODEBASE_INVENTORY.md` for current plans and implementation notes.

## License

Released under the **MIT License** — see [LICENSE](LICENSE).

## Credits

- Main font: **Merriweather**, SIL Open Font License (`res/Merriweather/OFL.txt`).
- CJK fallback font: **Noto Sans CJK**, SIL Open Font License
  (`res/Fonts/NotoSansCJK-LICENSE.txt`).
- Language flags: see `res/Flags/` (verify and credit the original icon set before
  redistribution).
- Dictionary data: WikDict / Wiktionary contributors (CC BY-SA 4.0); frequency corpus:
  Leipzig Corpora Collection (CC BY 4.0).
- Built with [Godot Engine](https://godotengine.org).
