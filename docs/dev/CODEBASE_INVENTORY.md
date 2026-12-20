# Codebase inventory — `global/` and `pages/`

Last updated: 2026-12-20

This inventory lists the role of each script, its main dependencies and any
remaining duplication or cleanup notes. Scene scripts should stay UI controllers;
business rules live in `global/modules/`.

## 1. Core and modules (`global/`)

| Script | Role | Main dependencies | Notes |
| --- | --- | --- | --- |
| `Global.gd` | Autoload state: paths, quiz constants/state, current languages, UI settings, course view, sheet/progression navigation context, caches, translation safety net. | `SettingsLib`, `I18nLib` | Still holds quiz/exercise session state; extraction to `QuizSession` remains a refactor item. Cache limits are still unused. |
| `Lib.gd` | Compatibility facade delegating `Lib.*` calls to domain modules. | All `*Lib` modules | Facade only; no business logic of its own. |
| `Tracking.gd` | Per-element tracking: state, JSONL history, config, mastery color/status. Supports optional extra metadata in history records (used for confusion data). | JSON/JSONL files, `Global` | Reads mastery thresholds from config; `MasteryLib` exposes the same thresholds for rules. |
| `CourseProgress.gd` | Course exercise progress, history and lesson mastery. | JSONL/JSON files, `Global` | Used by `MasteryLib`, `ExerciseLib`, `StatsLib` and `ProgressionLib`. |
| `modules/BackupLib.gd` | ZIP export/import of user data. | `SettingsLib`, `I18nLib`, `Tracking`, `CourseProgress`, `Global` | No business duplication. |
| `modules/CurriculumLib.gd` | Loads curricula, lessons, exercise data and lesson-sheet paths. | `FileLib` | No duplication. |
| `modules/DiscussionLib.gd` | Loads and accesses discussions. | `FileLib`, `Global` | Used by `FicheLib` to convert a discussion to a sheet. |
| `modules/ExerciseLib.gd` | Exercise session loading, shuffling, MCQ/text scoring, correct answers, averages, recording answers and lesson sheet validation flow. | `CurriculumLib`, `TextLib`, `CourseProgress`, `FicheLib` | Validation state/backup is managed here and exposed through `Lib`. |
| `modules/FicheLib.gd` | Sheet loading/search, custom sheet helpers, save payload builder. | `DiscussionLib`, `FileLib`, `Global` | Includes discussion → sheet conversion and `build_sheet_data()`. |
| `modules/FileLib.gd` | Disk access: file listing, text/JSON reading, JSON saving. | `Global` | Invalid JSON is handled quietly by returning `{}`. |
| `modules/I18nLib.gd` | Loads translations from imported resources or raw CSV. | `Global` | No duplication. |
| `modules/MasteryLib.gd` | Importance, sheet/course/directory/lesson mastery, thresholds. | `Tracking`, `FicheLib`, `CurriculumLib`, `CourseProgress` | Public `get_lesson_exercise_mastery()` is used by progression views. |
| `modules/ProgressionLib.gd` | Focused read-only progression for one lesson, sheet or word: overview, curve, word rows, subtopics, recent answers and confusion aggregation. | `StatsLib`, `MasteryLib`, `FicheLib`, `CurriculumLib`, `CourseProgress`, `Tracking` | Added for localized progression views; does not replace global `StatsLib`. |
| `modules/QuizLib.gd` | Quiz initialization, weighted selection, direction, turn handling, input scoring, answer submission, result comment, selected-sheet sanitization, status HUD, confusion detection/penalty metadata. | `MasteryLib`, `Tracking`, `FicheLib`, `FileLib`, `TextLib`, `Global` | Centralizes quiz rules used by `Quiz_cartes`, `Quiz_ecrire`, `Quiz_result` and `PrepareQuiz`. |
| `modules/SettingsLib.gd` | Settings persistence and validation: languages, UI locale/theme, quiz options, selected sheets, selected course view, reset. | `Global`, `QuizLib` | Source of supported UI locales/themes; sanitizes selected sheets on load/save. |
| `modules/StatsLib.gd` | Read-only aggregation of tracking/course history: filters, curve replay, directional mastery, half-mastered words, rankings, fun facts and context. | `Tracking`, `CourseProgress`, `MasteryLib`, `FileLib`, `FicheLib`, `CurriculumLib` | No tracking writes. Used by `Stats.gd` and `ProgressionLib`. |
| `modules/TextLib.gd` | Text normalization, Levenshtein distance, sheet search keys. | — | Replaces older local helpers. |
| `modules/UiLib.gd` | Shared UI helpers, currently touch-scroll configuration for scrollable pages. | — | Sets decorative controls to `MOUSE_FILTER_IGNORE` while preserving interactive controls. |

## 2. Screens and components (`pages/menu_principal/`)

### Home and tools

| Script | Role | Main dependencies | Notes |
| --- | --- | --- | --- |
| `MainMenu.gd` | Main menu controller: first launch, flags, hint, navigation. | `SettingsLib`, `Global` | `_on_bt_parametres_pressed()` is connected in the scene. |
| `MoreDataAndTools/more_data_and_tools.gd` | Navigation to discussions, statistics and home. | — | Dictionary button remains a stub; `Bt_Stats` opens statistics. |
| `Welcoming/welcoming.gd` | Onboarding: source/target choice, save, validation. | `Global`, `SettingsLib`, `Element_Item_Lang` | Uses `%Bt_Valider`. |
| `Welcoming/welcome_background.gd` | Animated welcome background labels. | — | Decorative labels are intentionally generated in code. |
| `Welcoming/welcoming_animation.gd` | 3D label animation over a `Path3D`. | `WelcomingAnimation.tscn` | Uses `%Path3D`. |

### Discussions

| Script | Role | Main dependencies | Notes |
| --- | --- | --- | --- |
| `Discussions/Bt_Discussion.gd` | `ButtonDiscussion` template: title and press signal. | — | Exposes `set_title()`. |
| `Discussions/ListeDiscussions.gd` | Lists discussions for the current pair. | `Lib`, `Global`, `Bt_Discussion.tscn` | Uses `Lib.get_discussions()` and `tr()`. |
| `Discussions/Discussion.gd` | Displays a bilingual discussion with `EltDiscussion`. | `Lib`, `Global`, `Elt_Discussion.tscn` | Uses `tr()` without locale branches. |
| `Discussions/Elt_Discussion.gd` | `EltDiscussion` template: bilingual text, color, alignment. | — | Exposes `set_text()`. |

### Exercises

| Script | Role | Main dependencies | Notes |
| --- | --- | --- | --- |
| `Exercices/ExerciceSession.gd` | Exercise session controller (MCQ, cloze, typing), feedback, keyboard focus. | `Global`, `Lib`, `CourseProgress`, `ChoiceButton.tscn` | Rules stay in `ExerciseLib`; focuses actions for keyboard-only play. |

### Custom sheets

| Script | Role | Main dependencies | Notes |
| --- | --- | --- | --- |
| `FichesCustom/Bt_Fiche.gd` | `ButtonFiche` template: title and mastery dot. | `KnowledgeDot` | Exposes `set_title()`, `set_mastery()`. |
| `FichesCustom/ListeFiches.gd` | Lists sheets for the current pair with search and mastery. | `Lib`, `Global`, `Bt_Fiche.tscn` | Uses `Lib.make_search_key()`. |
| `FichesCustom/Fiche.gd` | Paginated sheet display; read-only review mode, progression button, clickable word rows, contextual back label/navigation. | `Lib`, `Global`, `EltFiche.tscn`, `UiLib`, `Progression.tscn` | Restores page index from `Global.ouverture_fiche_page`; row taps open word progression. |
| `FichesCustom/EditFiche.gd` | Edit controller: rows, languages, save/delete. | `Lib`, `Global`, `EditFicheRow`, `Element_Item_Lang` | Delegates sheet building to `FicheLib.build_sheet_data()`. |
| `FichesCustom/EltFiche.gd` | `EltFiche` template: word columns, mastery dot, tap detection with scroll pass-through. | `Mot.tscn`, `Vide.tscn`, `Tracking` | Emits `element_pressed(element_id)`; uses `MOUSE_FILTER_PASS` for scroll compatibility. |
| `FichesCustom/elt_edit_row.gd` | `EditFicheRow` template: editable source/target row. | `EltEditRow.tscn` | Exposes `create/setup/refresh/commit/get_element` and `remove_requested`. |
| `FichesCustom/Mot.gd` | `Mot` template: displays one word chip. | — | Exposes `set_word()`. |
| `FichesCustom/Vide.gd` | Spacer marker for sheet layout. | — | No business logic. |

### Course / roadmap

| Script | Role | Main dependencies | Notes |
| --- | --- | --- | --- |
| `NotionsImportantes/Cours.gd` | Roadmap and course explorer controller. | `Lib`, `Global`, `ButtonFile`, `ButtonDirectory`, `Roadmap*`, `UiLib` | Lesson page exposes practice, quick quiz and view-progression actions; touch-scroll helper applied. |
| `NotionsImportantes/ButtonFile.gd` | `ButtonFile` template: file, status, mastery, icon, parent-folder mode. | `KnowledgeDot` | Public setup methods; no debug prints. |
| `NotionsImportantes/ButtonDirectory.gd` | `ButtonDirectory` template: folder and mastery. | `KnowledgeDot` | No debug prints. |
| `NotionsImportantes/RoadmapUnitHeader.gd` | Roadmap unit header template. | — | Exposes `setup()`. |
| `NotionsImportantes/RoadmapLessonRow.gd` | Roadmap lesson row template. | `ButtonFile` | Exposes `setup()`, signal `lesson_pressed`. |

### Progression

| Script | Role | Main dependencies | Notes |
| --- | --- | --- | --- |
| `Progression/Progression.gd` | Focused progression page for lesson, sheet or word. Shows overview cards, curve, subtopics/words/confusions/recent answers and contextual back navigation. | `Lib`, `Global`, `ProgressionLib`, `StatsCard`, `StatsCurve`, `ProgressionWordRow`, `ProgressionInfoRow`, `StatsWordRow`, `UiLib` | Uses `Global.progression_target` / `progression_back_target` / `progression_return_scene`. |
| `Progression/ProgressionWordRow.gd` | Clickable word row template with dot, detail, progress bar and score. | `KnowledgeDot` | Emits `pressed`; used for sheet word lists. |
| `Progression/ProgressionInfoRow.gd` | Read-only info row template for subtopics/confusions/recent answers. | — | Exposes `setup(title, detail)`. |

### Statistics

| Script | Role | Main dependencies | Notes |
| --- | --- | --- | --- |
| `Statistiques/Stats.gd` | Global statistics controller: filters, overview cards, lesson/exercise cards, curves, rankings and fun facts. | `Lib`, `Global`, `StatsCard`, `StatsCurve`, `StatsWordRow` | No business rules; local touch-scroll helper configures decorative controls. |
| `Statistiques/StatsCard.gd` | Overview/score card template. | — | `card_title` exported; `setup_value()` fills value/detail. |
| `Statistiques/StatsCurve.gd` | Progression curve card template with legend and empty state; series toggles. | `StatsCurvePlot` | Data passed via `set_curve()`. |
| `Statistiques/StatsCurvePlot.gd` | Custom-drawn plot control (series, scale marks). | — | Visual parameters and series exported. |
| `Statistiques/StatsWordRow.gd` | Word row template with mastery dot, detail, progress bar and score. | `KnowledgeDot` | Exposes `setup()`. |

### Settings and licenses

| Script | Role | Main dependencies | Notes |
| --- | --- | --- | --- |
| `Parametres/MainSettings.gd` | Settings controller: UI locale, theme, backup/import/reset. | `SettingsLib`, `BackupLib`, `Global` | Uses `SettingsLib` lists and `tr()`. |
| `Parametres/Change_Languages_To_Learn.gd` | Source/target language and UI locale selection. | `Global`, `SettingsLib`, `Element_Item_Lang` | Local `UI_LOCALES` order follows scene items. |
| `Parametres/Element_Item_Lang.gd` | `Element_Item_Lang` template: flag and language name. | `Global` | Exposes `set_lang()`, signal `lang_selected`. |
| `Parametres/LicensePage.gd` | Displays licenses and attributions. | `license_intro` (`res/i18n/ui.csv`), license files | Uses `tr("license_intro")`. |

### Quiz

| Script | Role | Main dependencies | Notes |
| --- | --- | --- | --- |
| `Quiz/PrepareQuiz.gd` | Quiz setup: sheet selection, direction, type, question count, repetitions; persists settings; keyboard focus. | `Global`, `Lib`, `AjoutsFichesQuiz`, `BoutonAjoutFicheQuiz` | Revalidates selection in `_ready()`; focuses start action. |
| `Quiz/AjoutsFichesQuiz.gd` | Sheet-add panel with bulk attempted-lesson selection. | `Lib`, `Global`, `BoutonAjoutFicheQuiz` | No business duplication. |
| `Quiz/BoutonAjoutFicheQuiz.gd` | `BoutonAjoutFicheQuiz` template: add/remove sheet. | — | Exposes `setup()`, signal `on_ajout`. |
| `Quiz/Card.gd` | `QuizCard` template: front/back card. | — | Exposes `set_text_content()`; focusable for keyboard play. |
| `Quiz/Quiz_cartes.gd` | Cards quiz controller. | `Lib`, `Global` | Turn/scoring/HUD delegated to `QuizLib`; focus follows state; Escape stops. |
| `Quiz/Quiz_ecrire.gd` | Typing quiz controller. | `Lib`, `Global` | Uses `LineEdit.text_submitted`; delegates scoring/submission; handles confusion message and keyboard focus. |
| `Quiz/Quiz_result.gd` | Quiz result controller. | `Lib`, `Global`, `Tracking` | Delegates ratio/comment; shows Review sheet when one sheet or validation is active; contextual return navigation. |

## 3. Remaining points of attention

- `Global` still carries quiz/exercise session state and navigation context; a dedicated
  `QuizSession` and clearer navigation helper remain future refactors.
- `SettingsLib.SUPPORTED_UI_LOCALES` and `Change_Languages_To_Learn.UI_LOCALES` have
  different ordering; align during the conventions refactor.
- `MAX_LOADED_FICHES` / `MAX_LOADED_DISCUSSIONS` are still unused.
- `MoreDataAndTools._on_bt_dictionary_pressed()` remains a stub until dictionary UI work.
- `Stats.gd` still has its own decorative `mouse_filter` helper; it can be migrated to
  `UiLib.configure_scroll_touch()` later.
- `welcome_background.gd` intentionally builds decorative labels in code; it is not a
  violation of the template rule for repeated UI.
