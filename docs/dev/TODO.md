# TODO — NaLang

> Last updated: 2026-12-20
>
> This is the current, prioritized roadmap. Completed release history is in git;
> finished implementation checklists are intentionally not kept here.

## Current state (0.9.9.3)

- `fr→de` and `en→fr` courses are complete with exercises and handcrafted lesson sheets.
- Lesson sheet validation is wired into quiz results and counts toward mastery statistics.
- Global statistics page and focused progression pages exist for lessons, sheets and words.
- Quiz supports typing/cards, keyboard-only flow, confusion detection and sheet review.
- Android touch scrolling is fixed on statistics, progression, sheet and course pages.
- Exports and GitHub releases are scripted through `tools/export_all.py` and
  `tools/publish_release.py`.
- HTML5 export and GitHub Pages deployment are available (`Web` preset, `pages.yml`).

## Next priorities

> Évaluation de niveau : voir `docs/dev/LEVEL_ASSESSMENT.md` (spécification prête ; annotation manuelle des fiches de vocabulaire à venir).

### 1. Mobile and UI verification — P1

- [ ] Test the progression and review-sheet flow on Android.
- [ ] Check both light and dark themes on desktop and phone.
- [ ] Audit remaining scrollable pages for touch-scrolling issues and narrow-screen overflow:
  - settings and language selection;
  - custom sheet editor/list;
  - discussions;
  - quiz preparation;
  - course explorer/roadmap.
- [ ] Add screenshots to the README and/or a short walkthrough.

### 2. Quiz UX polish — P1

- [ ] Warn before starting when fewer elements are available than requested questions.
- [ ] Show the expected answer even when the score is partial.
- [ ] Distinguish empty answers from wrong answers.
- [ ] Add tests for `init_quiz_turn` limits and repetition behavior.
- [ ] Check keyboard focus order after adding sheet review and new result actions.

### 3. Content and localization — P1/P2

See `docs/dev/CONTENT_GUIDE.md` for the detailed content inventory and expansion plan.

- [x] Add a content coverage report tool for all language pairs (`tools/content_coverage_report.py`).
- [ ] Audit remaining hardcoded UI strings and verify all translations appear in exports.
- [ ] Test live UI locale switching with long labels.
- [ ] Document available content per language pair inside the app or course selector.
- [ ] Complete legacy `fr→es`, `fr→en`, `fr→kr`, `fr→cn`, `fr→jp` pairs in packs.
  - [x] `fr→es` complete: 8 units / 46 lessons, exercises, handcrafted sheets, BBCode/content fixes.
  - [x] `fr→en` complete: 9 units / 55 lessons, exercises, handcrafted sheets, BBCode/content fixes.
  - [x] `fr→kr` complete: 8 units / 59 lessons, exercises, handcrafted sheets, BBCode fixes.
  - [x] `fr→cn` complete: 8 units / 67 lessons, exercises, handcrafted sheets, BBCode fixes.
  - [x] `fr→jp` complete: 8 units / 69 lessons, exercises, handcrafted sheets, BBCode fixes.
  - [x] All legacy pairs complete: `fr→es`, `fr→en`, `fr→kr`, `fr→cn`, `fr→jp`.
- [ ] Add new source-language starter paths (`en→es`, `en→de`, then others).
  - [x] `de→fr` starter path: handcrafted beginner unit (6 lessons, exercises, lesson sheets).
  - [x] `de→fr` first grammar unit: 6 additional lessons, exercises and lesson sheets (12 total).
  - [x] `de→fr` verbs and tenses unit: 6 additional lessons, exercises and lesson sheets (18 total).
  - [x] `de→fr` pronouns and comparisons unit: 6 additional lessons, exercises and lesson sheets (24 total).
  - [x] `de→fr` everyday-life unit: 6 additional lessons, exercises and lesson sheets (30 total).
  - [x] `de→fr` advanced-grammar unit: 6 additional lessons, exercises and lesson sheets (36 total).
  - [x] `de→fr` compound tenses/reported speech unit: 6 additional lessons, exercises and lesson sheets (42 total).
  - [x] `fr→it` starter path: handcrafted beginner and grammar-basics units (12 lessons, exercises, lesson sheets).
  - [x] `fr→it` pronouns/complements unit: 6 additional lessons, exercises and lesson sheets (18 total).
  - [x] `fr→it` past/future/conditional tenses unit: 6 additional lessons, exercises and lesson sheets (24 total).
  - [x] `fr→it` modes and forms unit: subjonctif, impératif, gérondif et voix passive (30 total).
  - [x] `fr→it` advanced grammar unit: comparatifs, adverbes, négation, discours indirect, hypothèse et verbes avec préposition (36 total).
  - [x] `fr→it` everyday-life unit: heure/date, météo, achats, restaurant, transports et loisirs (42 total).
  - [x] `fr→it` pronunciation/culture unit: accents, sons, faux amis, expressions, registres et culture (48 total).
  - [x] `fr→it` grammar refinements unit: possessifs, démonstratifs, indéfinis, ordinaux, prépositions et constructions impersonnelles (54 total).
  - [x] `fr→it` practical life unit: connecteurs, récit, santé, logement, travail/études et cuisine (60 total).
  - [x] `fr→it` advanced grammar unit 2: pronoms toniques, passato remoto, formes composées, superlatifs, verbes indirects et ordre des pronoms (66 total).
  - [x] `fr→it` thematic vocabulary unit: vêtements/couleurs, animaux, ville/tourisme, hôtel/voyage, émotions/caractère et médias/technologie/environnement (72 total).
  - [x] `fr→it` culture and situations unit: études/formalités, régions, cuisine, art/musique/cinéma, fêtes et Italie contemporaine (78 total).
  - [x] `fr→it` revision unit: 6 leçons de révision transversales (84 total).
  - [x] `fr→it` bilingual dialogues: 6 dialogues pratiques (restaurant, gare, médecin, logement, entretien, achats).
  - [x] `fr→it` pronunciation refinement: voyelles ouvertes/fermées, diphtongues, accent tonique, variations régionales, règle des nombres en `-tré` et leçon de prononciation avancée (85 total).

### 4. Statistics follow-ups — P2

- [ ] Deduplicate mastered and available vocabulary globally in statistics using a stable vocabulary hash (language pair + normalized source word + normalized target word) instead of counting `sheet|elt` separately across sheets.
- [ ] Add optional sheet/lesson filtering on the global statistics page.
- [ ] Add date/value hover or tap details on curves if useful on mobile.
- [ ] Add remaining breakdowns (by unit, exercise type, most-practiced words).
- [ ] Add word-of-the-day / encouragement messages if still desired.
- [ ] Consider migrating `Stats.gd` scroll handling to the shared `UiLib` helper.

### 5. Data robustness — P2

- [ ] Version `settings.json`, `config.json` and tracking schemas explicitly.
- [ ] Add a migration path for schema changes.
- [ ] Bound or compact `user://tracking/history/*.jsonl`.
- [ ] Implement or remove `MAX_LOADED_FICHES` / `MAX_LOADED_DISCUSSIONS`.
- [ ] Add tests for `Tracking.flush()`, `_exit_tree()` and delete/cleanup paths.

### 6. Architecture and conventions — P2

- [ ] Write a short style guide (`docs/dev/STYLE.md`).
- [ ] Rename legacy inconsistent files (`Quiz_cartes.gd`, `PrepareQuiz.gd`, etc.).
- [ ] Extract quiz session state from `Global` into a dedicated `QuizSession`.
- [ ] Replace string-keyed sheet/element dictionaries with typed resources where practical.
- [ ] Rename `..._for_theses_langs` helpers to `..._for_current_langs`.
- [ ] Uniformize signal connections (scene vs `_ready()`).

### 7. Packaging and maintenance — P2

- [ ] Add a `CHANGELOG.md` and document the versioning policy.
- [ ] Decide whether to add a macOS export preset.
- [ ] Keep release notes generated for each release.
- [ ] Keep `docs/dev/CODEBASE_INVENTORY.md` and `CONTENT_GUIDE.md` up to date.

## Backlog

- Spaced repetition (SM-2 / FSRS) instead of the current moving-average score.
- Import/export of sheets (CSV, Anki, JSON).
- Search across sheets and courses.
- Audio pronunciation / TTS.
- Daily goals and reminders.
- Accessibility: font size, contrast, keyboard navigation.
- Wire bundled dictionary data into the app UI.
- Additional language pairs and translated course content.

## Useful commands

```bash
pytest -q
python data/verify_errors.py
gdlint global pages tests
godot --headless --path . res://tests/test_runner.tscn

python tools/export_all.py --godot "D:/path/to/Godot_v4.7.2-stable_win64.exe"
python tools/publish_release.py --dry-run
python tools/publish_release.py
```
