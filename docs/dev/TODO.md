# TODO — NaLang

> Dernière mise à jour : 2026-12-19
>
> Ce document sert de feuille de route technique. Les cases `[x]` correspondent à ce qui a
> déjà été corrigé ; les sections suivantes détaillent ce qu'il reste à faire, par priorité.

## Légende

- `[x]` fait
- `[ ]` à faire
- **P0** : à faire en premier (bloquant ou risque de régression visible)
- **P1** : important pour une version propre
- **P2** : amélioration / dette technique

---

## 1. Fait

### 1.1 Quiz — score et déroulement

- [x] Corriger le décalage d'une question dans `pages/menu_principal/Quiz/Quiz_ecrire.gd`
      et `Quiz_cartes.gd` : `init_quiz_turn()` n'incrémente plus le compteur avant de vérifier
      la limite ; il l'incrémente seulement quand une question est réellement affichée.
- [x] Ajouter `Global.quiz_nb_answers` (nombre de réponses réellement enregistrées), remis à zéro
      dans `Lib.init_quiz_variables()`.
- [x] Utiliser `quiz_nb_answers` dans `Quiz_result.gd` pour le score affiché et le ratio
      (`Score : X / N` où `N` = réponses données, et non questions lancées + 1).
- [x] Afficher un message dédié quand aucune question n'a été répondue.
- [x] Terminer proprement le quiz quand `select_quiz_next_question()` ne renvoie plus d'élément.

### 1.2 Discussions

- [x] `Lib.get_discussions()` filtre désormais les `.json` (ignore `Template.json_`).
- [x] `Lib.get_discussions_availables_for_theses_langs()` parcourt `get_discussions()` et non
      `get_fiches()`.
- [x] Remplacer l'argument par défaut invalide
      `get_discussion_nom(path, lang = Global.current_lang_src)` par
      `lang: String = ""` + résolution au runtime.
- [x] Ajouter des gardes dans `get_discussion_nom`, `get_discussion_langs`,
      `get_discussion_discussions`, `charge_discussion`.
- [x] `Discussion.gd` itère sur `mini(nb_dst, nb_src)` pour éviter un accès hors bornes quand
      les deux langues n'ont pas le même nombre de répliques.

### 1.3 Robustesse des données JSON

- [x] `Lib.load_file()` retourne `{}` si le fichier est vide ou si le JSON n'est pas un
      dictionnaire.
- [x] `Lib.charge_fiche()` et `Lib.charge_discussion()` valident le contenu et renvoient `false`
      en cas d'échec (avec `push_error`).
- [x] `get_fiche_nom`, `get_fiche_langs`, `get_fiche_elements`, `get_fiche_id` ne supposent plus
      que la fiche est valide.
- [x] `Fiche.gd` affiche « Fiche introuvable » si le chargement échoue.
- [x] `EditFiche._load_existing()` gère un échec de chargement et des champs `langs` / `name`
      mal formés.

### 1.4 Sélection des fiches pour le quiz

- [x] `AjoutsFichesQuiz.gd` ne liste que les fiches compatibles avec la paire de langues active
      (`Lib.get_fiches_availables_for_theses_langs()`).
- [x] `PrepareQuiz._on_bt_start_quiz_pressed()` filtre à nouveau `Global.quiz_selected_fiches`
      et affiche la popup si plus aucune fiche n'est utilisable.

### 1.5 Édition des fiches personnalisées

- [x] Ajouter `title_lang` dans `EditFiche.gd` pour savoir quelle langue a fourni le titre affiché.
- [x] À l'enregistrement d'une fiche existante, conserver `original_names` et ne mettre à jour
      que la langue du titre affiché ; les autres langues gardent leur nom.
- [x] Les nouvelles fiches appliquent toujours le titre saisi à toutes les langues.

### 1.6 Préférences persistantes

- [x] Ajouter `Global.SETTINGS_PATH = "user://settings.json"`.
- [x] Ajouter `Global._load_settings()` et `Global.save_settings()` (langues, sens du quiz,
      type de quiz, nombre de questions).
- [x] Charger les préférences dans `Global._ready()` et appeler `rng.randomize()`.
- [x] Garantir `current_lang_src != current_lang_dst` au chargement.
- [x] `Change_Languages_To_Learn.gd` : refuse la même langue des deux côtés, sauvegarde les
      préférences, supprime le `print()` de debug et la variable locale qui masquait
      `lang_selection`.
- [x] `PrepareQuiz.gd` : sauvegarde les préférences à chaque changement d'option.

### 1.7 Normalisation des réponses

- [x] `Lib.traite_txt_chars_to_remove` ne supprime plus les chiffres, ce qui permet de répondre
      aux fiches de nombres.

### 1.8 Navigation dans les cours

- [x] `Cours.gd` construit les chemins avec `String.path_join()` (plus de double slash à la racine).
- [x] Détection des dossiers via `DirAccess.dir_exists_absolute()` au lieu de « le nom ne contient
      pas de point ».
- [x] Préchargement des scènes `ButtonFile` / `ButtonDirectory` en constantes.

### 1.9 Packaging et documentation

- [x] Nettoyer `project.godot` : suppression de `run/image="res://bh.png"` (fichier inexistant),
      de `run/description` et `run/name` (« Aprender Español »), correction des fautes dans
      `config/description`.
- [x] Réécrire `README.md` en anglais : fonctionnalités, langues proposées, prérequis,
      commandes de lancement, structure, format des fiches v2, suivi de progression, outils,
      localisation, contribution et crédits.
- [x] Ajouter un fichier `LICENSE` avec la licence MIT (Copyright 2026 Nathan Cerisara).

### 1.10 Vérification statique

- [x] Parser/linter les scripts modifiés avec `gdtoolkit` : aucune erreur de syntaxe ou
      d'indentation (seuls des avertissements de style préexistants subsistent).
- [x] Supprimer l'installation temporaire de `gdtoolkit` du projet.

> **Validé en headless** : Godot 4.7.2 est disponible et les tests automatisés (section 2.2)
> couvrent le chargement, le score, le tracking et les parcours principaux. Il reste à faire
> les vérifications manuelles de l'éditeur et des écrans listées en 2.1.

### 1.11 Localisation et support des langues sources

- [x] Créer `res/i18n/ui.csv` (colonnes `keys`, `fr`, `en`) avec les chaînes d'interface
      anglaises comme clés (ASCII) et leurs traductions.
- [x] Charger les traductions au runtime dans `Global._load_translations()` via
      `FileAccess.get_csv_line()`, sans dépendre de l'import Godot.
- [x] Ajouter `Global.ui_locale` et `Global.set_ui_locale()`, appliquer la locale via
      `TranslationServer.set_locale()` au démarrage.
- [x] Persister la langue de l'interface dans `user://settings.json`.
- [x] Ajouter un sélecteur « Langue de l'interface » (Français / English) dans
      `Change_Languages_To_Learn.tscn`.
- [x] Envelopper les chaînes dynamiques des quiz, des fiches et de l'éditeur dans `tr()`.
- [x] Traduire les noms de langues affichés (`tr(Global.LANGUAGES_NAMES[...])`).
- [x] Traduire les libellés des `OptionButton` du quiz dans `PrepareQuiz.gd`.
- [x] Activer la sélection de la langue source (`Bt_Lang1` n'est plus `disabled`).
- [ ] Vérifier le chargement du CSV et le rendu dans Godot (éditeur + headless).
- [ ] Auditer les chaînes restantes codées en dur et les placeholders de scènes.
- [x] Ajouter une unité `u0_debutant` au parcours fr→de, avant la grammaire :
      alphabet, salutations, pronoms et verbes essentiels, nombres et âge, phrases et
      questions, genres et articles débutants.
- [x] Ajouter les exercices correspondants dans `data/exercises/fr_de/Debutant/`.
- [x] Ajouter 7 fiches de vocabulaire de base fr/de/en dans `data/fiches/` :
      salutations, nombres, verbes essentiels, objets du quotidien, nourriture, adjectifs
      et mots grammaticaux.

---

## 2. À faire maintenant


### 2.0 USER WANT THIS TO BE THE CURRENT IMPLEMENTATION PRIORITY - Nettoyage complet du code source de l'app; Statistiques détaillées de l'utilisateur et aide à l'apprentissage et petites améliorations de l'interface

**Objectif: Nettoyer le code source de l'app (Les vieux codes que j'ai fait il y a plusieurs années et les bouts de code générés par IA en un project que je re-maitrise completement)**

#### 2.0.1 Déplacer les éléments créés dynamiquement vers des scènes / templates éditables

Principe : tout élément visuel répété ou structurant doit exister dans un `.tscn` (éventuellement avec un script `class_name` et des propriétés `@export`), et le code doit se contenter de l'instancier, le configurer et le connecter. Cela permet de modifier le rendu dans l'éditeur Godot sans toucher au code.

Inventaire des créations dynamiques actuelles à traiter :

- [x] `pages/menu_principal/FichesCustom/EditFiche.gd` — `_add_row()` construit à la main un `HBoxContainer`, deux `LineEdit` et un `Button`.
      → Réalisé : `EltEditRow.tscn` + `elt_edit_row.gd` (`class_name EditFicheRow`) avec `create()` / `setup()` / `refresh()` / `commit()` et signal `remove_requested` ; `EditFiche.gd` ne manipule plus les nœuds internes des lignes.
- [x] `pages/menu_principal/Exercices/ExerciceSession.gd` — `_build_choices()` crée des `Button.new()` pour les QCM.
      → Réalisé : `ChoiceButton.tscn` instancié via `CHOICE_BUTTON_SCENE` dans `_build_choices()`.
- [x] `pages/menu_principal/FichesCustom/EltFiche.gd` — `set_words_col()` utilise `Vide.new()` alors que `Vide.tscn` existe déjà.
      → Réalisé : constante `VIDE_SCENE` (`PackedScene`) et instanciation de `Vide.tscn` pour les deux espaceurs ; plus aucune création directe de `Vide`.
- [x] `pages/menu_principal/NotionsImportantes/Cours.gd` — `_build_roadmap()` crée des `Label.new()` (titre d'unité, description, message "No roadmap") et des `MarginContainer.new()` pour envelopper chaque `ButtonFile`.
      → Réalisé : `RoadmapEmpty.tscn`, `RoadmapUnitHeader.tscn` + `RoadmapUnitHeader.gd`, `RoadmapLessonRow.tscn` + `RoadmapLessonRow.gd` ; `_build_roadmap()` ne crée plus de `Label` ni de `MarginContainer` en code.
- [x] `pages/menu_principal/NotionsImportantes/Cours.gd` — `_add_parent_folder_button()` modifie directement `MarginContainer/HBoxContainer/TextureRect` et `%KnowledgeDot` sur un `ButtonFile`.
      → Réalisé : `ButtonFile.gd` expose `set_icon()`, `set_mastery_visible()` et `set_as_parent_folder()` ; `TextureRect` est un nœud unique (`%TextureRect`) et `Cours.gd` n'utilise plus de chemin de nœud interne.
- [x] `pages/menu_principal/Parametres/MainSettings.gd` — les `OptionButton` sont remplis par code (`add_item`), et les textes sont réassignés dans `_refresh_texts()`.
      → Réalisé : les items de `OptUiLocale` et `OptTheme` et leurs clés de traduction sont déclarés dans `MainSettings.tscn` ; le script capture les clés, applique `tr()` et ne fait plus que synchroniser la sélection avec l'état courant.
- [x] `pages/menu_principal/Quiz/PrepareQuiz.gd` — les boutons de fiches sélectionnées utilisent déjà `BoutonAjoutFicheQuiz.tscn`, mais les options (`OptSens`, `OptNbQts`, `OptType`) sont remplies/renommées par code.
      → Réalisé : les items sont déclarés dans `PrepareQuiz.tscn` ; le script ne met à jour que les traductions des clés et les libellés dynamiques des langues courantes (`src -> dst`, `dst -> src`).
- [x] `pages/menu_principal/Discussions/ListeDiscussions.gd` — utilise déjà `Bt_Discussion.tscn` (à vérifier) ; supprimer les chemins codés en dur (`DATA_PATH`) au profit de `Lib.get_discussions()`.
      → Réalisé : `DATA_PATH` supprimé, la liste passe par `Lib.get_discussions()` et la condition `Global.ui_locale != "fr"` pour l'indice a été remplacée par un appel `tr()` direct.
- [x] `pages/menu_principal/FichesCustom/ListeFiches.gd` — utilise déjà `Bt_Fiche.tscn` ; vérifier qu'aucun style/label n'est construit à la main.
      → Réalisé : audit confirmé, aucun style/label construit manuellement ; `DATA_PATH` inutilisé supprimé et l'indice par défaut utilise désormais toujours `tr()` sans condition de locale.
- [x] `Global.translate_ui()` / `_translate_node()` — ne crée pas de nœuds, mais impose un traitement récursif des textes. À terme, préférer les clés `tr()` dans les scènes et scripts plutôt qu'une traduction par réécriture des textes déjà affichés.
      → Réalisé : audit et commentaire d'intention ajoutés ; le passage récursif reste le filet de sécurité pour les textes statiques existants, gère maintenant aussi les items d'`OptionButton`, et les nouveaux composants utilisent les clés de scène / `tr()`.
- [x] Page de statistiques à venir : le graphe et les cartes de stat doivent être des scènes dédiées (`StatsCurve.tscn`, `StatsCard.tscn`, `StatsWordRow.tscn`), pas des `Control` dessinés ou assemblés intégralement en code invisible.
      → Constat acté : aucune page ni scène de statistiques n'existe encore ; la contrainte est reportée à l'implémentation de 2.0.3/2.0.4, qui devra créer ces scènes dédiées avant d'assembler la page.
- [x] Uniformiser les templates existants : `KnowledgeDot.tscn`, `Card.tscn`, `Mot.tscn`, `EltFiche.tscn`, `BoutonAjoutFicheQuiz.tscn`, `ButtonFile.tscn`, `ButtonDirectory.tscn`, `Bt_Fiche.tscn`, `Bt_Discussion.tscn`, `Element_Item_Lang.tscn`. Vérifier que chacun expose des méthodes/propriétés propres et ne dépend pas de chemins de nœuds internes depuis l'extérieur.
      → Réalisé : `Mot` expose `set_word()` avec `%Texte`, `EltFiche` expose `setup()` avec boutons en `%UniqueNames`, `BoutonAjoutFicheQuiz` expose `setup()`, `Bt_Fiche`/`Bt_Discussion` exposent `set_title()` avec `%Label` ; `ButtonFile.tscn` a été renommé `ButtonFile`, les autres templates ont été audités (`%UniqueNames` ou méthodes publiques, aucun chemin interne utilisé depuis l'extérieur).
- [x] Vérifier après chaque déplacement : le `.tscn` s'ouvre et se prévisualise dans l'éditeur, les tests headless passent, et aucune référence `preload`/`load` ne pointe encore vers l'ancien nœud construit à la main.
      → Vérifié : scan headless de l'éditeur Godot 4.7.2 sans erreur, `tests/test_runner.tscn` passe (32 tests, 3153 vérifications), `pytest` passe (1191 tests), `gdlint global pages tests` est vert et tous les `preload` pointent vers des ressources existantes.

#### 2.0.2 Nettoyer le projet et reprendre le contrôle du code source

- [x] Faire un inventaire des scripts `pages/` et `global/` : lister pour chacun son rôle, ses dépendances et les éventuels doublons avec `global/modules/`.
      → Réalisé : `docs/dev/CODEBASE_INVENTORY.md` couvre tous les scripts `global/` et `pages/`, leurs rôles, dépendances, doublons/façades et points restants.
- [x] Supprimer les `print()` de debug restants (ex. `ButtonDirectory.gd` et `ButtonFile.gd` affichent encore `bt dir pressed` / `bt file pressed`).
      → Réalisé : les deux `print()` de `ButtonDirectory.gd` et `ButtonFile.gd` ont été supprimés ; plus aucun `print()` de debug dans `global/` et `pages/`.
- [x] Supprimer le code mort : `MainMenu._on_bt_parametres_pressed()` inutilisé, `Global.fiches_uses` / `discussions_uses` s'ils ne servent pas, `PrepareFicheSelect.gd` s'il est vide/inutilisé, anciens champs de `Global` remplacés par les modules.
      → Réalisé : `_on_bt_parametres_pressed()` est en réalité relié dans `MainMenu.tscn` et a été conservé ; `Global.fiches_uses` / `discussions_uses` et leurs clears ont été supprimés ; `PrepareFicheSelect.gd/.tscn/.uid` supprimés ainsi que leur instance cachée dans `PrepareQuiz.tscn` ; `Change_Languages_To_Learn.UI_LOCALE_LABELS` inutilisé retiré.
- [x] Déplacer la logique métier restante hors des scripts de scène vers `global/modules/` (ex. calculs de maîtrise, sélection de quiz, statistiques) et garder les scripts d'écran comme simples contrôleurs d'interface.
      → Réalisé : ajout d'`ExerciseLib` ; extensions de `MasteryLib` (seuils, maîtrise de leçon), `QuizLib` (tour, scoring de saisie, soumission, résultat), `FicheLib` (`build_sheet_data`) et `TextLib` (`make_search_key`), exposés par `Lib` ; `ExerciceSession`, `EditFiche`, `Quiz_cartes`, `Quiz_ecrire`, `Quiz_result`, `Cours` et `ListeFiches` délèguent ces règles aux modules.
- [x] Remplacer les vérifications `Global.ui_locale != "fr"` et les conditions de langue codées en dur par `tr()` et/ou des clés de traduction, sans `if` de locale.
      → Réalisé : conditions de locale retirées de `MainMenu`, `Discussion`, `Fiche`, `PrepareQuiz` et `Quiz_result` ; l'introduction de `LicensePage` passe par la clé `license_intro` de `res/i18n/ui.csv` avec `tr()`, sans `if` de locale.
- [x] Éviter les accès directs par chemins de nœuds (`$A/B/C`, `get_node("MarginContainer/...")`) dans les scripts : passer par `%UniqueNames` ou des méthodes typées sur les templates.
      → Réalisé : `Bt_Valider` et `Path3D` déclarés en `%UniqueNames` dans leurs scènes ; `welcoming.gd` et `welcoming_animation.gd` n'utilisent plus `get_node()` ni `$Path3D` ; plus aucun accès direct par chemin trouvé dans `pages/` et `global/`.
- [x] Relire chaque script modifié pour uniformiser : types explicites, `class_name`, `snake_case` pour les fichiers, `PascalCase` pour les classes, une fonction = une responsabilité (s'inspirer de 2.7).
      → Réalisé sur les scripts touchés : types explicites et responsabilités clarifiées, constantes de scènes typées, modules en `class_name`/`PascalCase`, commentaires de rôle. Le renommage global des fichiers de scène historiques (`Quiz_cartes.gd`, `MainSettings.gd`, etc.) reste à mener dans le refactor de conventions 2.7.
- [x] Ajouter les nouveaux comportements en priorité sous forme de modules + tests avant de toucher aux scènes.
      → Réalisé : modules `ExerciseLib`, règles `MasteryLib`/`QuizLib`/`FicheLib`/`TextLib`, puis intégration aux contrôleurs ; tests headless ajoutés pour les règles de maîtrise, le module d'exercices, le module quiz et la construction de fiche.

**Objectif: Avoir une page de statistique détaillée qui aident l'utilisateur à suivre sa progression, comprendre ses forces et ses faiblesses, s'amuser avec des petites informations par ci par là et lui donner envie de continuer à utiliser cette application et à apprendre des langues.**

#### 2.0.3 Page de statistiques — architecture et données

- [x] Créer une page dédiée `pages/menu_principal/Statistiques/Stats.tscn` + `Stats.gd` (ou `Statistics/`), accessible depuis `MainMenu` (nouveau bouton traduit) et/ou `MoreDataAndTools`.
      → Réalisé : `Stats.tscn`/`Stats.gd` créés et accessibles depuis `MoreDataAndTools` via le nouveau bouton `Bt_Stats` (icône `res/icons/stats.svg`).
- [x] Créer un module `global/modules/StatsLib.gd` (façade `Lib`/`Global` si nécessaire) qui agrège les données depuis `Tracking` et `CourseProgress`, sans écrire dans les fichiers de suivi.
      → Réalisé : `StatsLib` (exposé par `Lib`) charge les historiques/états de `Tracking`, agrège les réponses, calcule le contexte via `CourseProgress` et ne fait aucune écriture de suivi.
- [x] Source de données : états et historiques `user://tracking/state/` + `user://tracking/history/*.jsonl` (une entrée par réponse, avec `ts`, `sheet`, `elt`, `src`, `dst`, `quiz`, `score`, `ms`), `CourseProgress`, et `user://settings.json` (langues courantes, préférences).
      → Réalisé : `StatsLib.load_history_records()` lit et trie les `.jsonl`, `StatsLib.load_tracking_states()` lit les états, le contexte `CourseProgress`/fiches personnalisées est calculé dans `_build_context()` ; la page utilise les langues courantes de `Global` (issu de `settings.json`).
- [x] Suivi temporel : produire un point de courbe pour **chaque nouvelle question de quiz** (chaque entrée d'historique), trié par `ts` : nombre de mots maîtrisés cumulés, score moyen de maîtrise, taux de réussite courant. Deux options à trancher : (a) rejouer les historiques à l'ouverture de la page (aucune migration nécessaire), ou (b) ajouter un snapshot par réponse dans `user://tracking/stats/curve.jsonl` (plus rapide, mais nécessite une migration et un rebuild). Recommandé : (a) pour rester fiable, avec cache éventuel.
      → Réalisé : option (a) retenue ; `_replay_records()` ajoute un point `{ts, answers, mastered, mastery, success_rate}` par entrée d'historique et `build_progression_curve()` l'expose.
- [x] Maîtrise non binaire : conserver un score continu `0.0 → 1.0` par élément **et par sens** (`src → dst` et `dst → src` séparément). Un score `0.4` signifie « compris/retrouvé parfois mais erreurs récentes » ; ne pas réduire à un booléen. Définir les seuils (rouge/orange/vert) depuis `Tracking.config.mastery`.
      → Réalisé : les scores directionnels sont stockés par clé `sheet|elt|src>dst` avec pondération `old_weight`/`new_weight` de `Tracking` ; les seuils vert/orange passent par `MasteryLib` (même config `Tracking`).
- [x] Reconnaissance vs rappel (mot à demi-maîtrisé) : calculer deux scores directionnels pour chaque élément. Un élément est « à demi-maîtrisé » quand la reconnaissance (`dst → src`, comprendre) est bonne mais que le rappel inverse (`src → dst`, retrouver/traduire) est faible (ex. reconnaissance ≥ seuil vert et rappel < seuil orange, ou écriture d'un écart configurable). Afficher cette catégorie et des conseils (« vous reconnaissez ce mot, entraînez-vous à le retrouver »).
      → Réalisé : `_half_mastered()` détecte reconnaissance ≥ vert et rappel < orange, la page affiche la liste `HalfMasteredList` et le conseil `HalfMasteredHint`.
- [ ] Prévoir les filtres : paire de langues courante vs toutes les paires, fiche/leçon, période (7 jours, 30 jours, tout), type de quiz (saisie/cartes) et sens.
      → Partiel : filtres paire courante/toutes, période (tout/7/30 jours), type (saisie/cartes/tous) et sens (rappel/reconnaissance/les deux) sont dans `StatsLib`, testés et exposés dans `Stats.tscn` ; il reste le filtre par fiche/leçon.
- [ ] Ajouter les traductions de toutes les chaînes de la page dans `res/i18n/ui.csv` et tester le rendu dans les deux thèmes.
      → Traductions ajoutées (63 clés, 8 colonnes, CRLF) ; vérification visuelle du rendu dans les deux thèmes restant à faire.
- [x] Ajouter des tests headless : agrégation d'un historique factice, courbe par réponse, séparation par sens, détection « à demi-maîtrisé », page vide sans données, et absence de crash si les fichiers de suivi sont absents/corrompus.
      → Réalisé : tests `stats: history and states`, `stats: filters`, `stats: aggregation` et `stats: page and templates` (historique factice, courbe, sens, demi-maîtrise, page vide, JSON corrompu, templates).

#### 2.0.4 Statistiques importantes à afficher / calculer

Vue d'ensemble (aperçu) :

- [x] Nombre de mots / expressions **maîtrisés** (score ≥ seuil vert), **en cours** (orange), **à revoir** (rouge), **jamais travaillés** (total visible).
      → Réalisé : cartes `CardMastered`, `CardInProgress`, `CardToReview`, `CardNeverWorked` alimentées par `overview`.
- [x] Nombre total de mots / expressions **vus** (au moins un essai) et taux de couverture (vus / total disponible pour la paire de langues ou pour les fiches suivies).
      → Réalisé : `seen_words`, `total_words` (fiches + discussions disponibles pour la paire) et `coverage` via `StatsLib.count_available_words()` ; détail des cartes.
- [ ] Score moyen de maîtrise (non binaire), taux de réussite global, nombre de réponses données, nombre de réponses parfaites et nombre de quiz terminés.
      → Partiel : maîtrise moyenne, réussite, réponses, réponses parfaites et sessions sont affichés ; le nombre exact de quiz terminés n'est pas distingué des sessions.
- [x] Temps total d'apprentissage et temps moyen par question (à partir de `ms` de l'historique), optionnellement temps par jour/session.
      → Réalisé : `study_ms`, `average_ms` et `sessions` agrégés depuis `ms`.
- [x] Série (streak) de jours consécutifs avec au moins une réponse, jours actifs, dernière activité.
      → Réalisé : `active_days`, `current_streak`, `best_streak`, `last_activity_date`.
- [x] Nombre de fiches personnalisées, de leçons de cours suivies et progression des exercices (`CourseProgress`).
      → Réalisé : `custom_sheets`, `lessons_attempted` et `lessons_total` (via `CourseProgress.has_attempts()`) ; la progression détaillée des exercices reste à intégrer.

Suivi temporel :

- [x] Courbe par réponse de quiz : nombre de mots maîtrisés cumulés, score moyen de maîtrise, taux de réussite courant (point ajouté à chaque nouvelle question).
      → Réalisé : template `StatsCurve.tscn` + `StatsCurvePlot.gd` alimenté par `curve` (trois séries et légende).
- [ ] Courbe / agrégat par jour ou par session (questions répondues, réussite, temps), avec possibilité de survoler un point pour voir la date et la valeur.
      → Non commencé : les dates par jour/session sont calculées dans `StatsLib` (`pair_distribution`, `best_day`, `sessions`) mais pas encore tracées avec survol.
- [ ] Évolution de la maîtrise par fiche ou par leçon (au moins une sparkline ou un tableau trié).
      → Non commencé.

Forces et faiblesses :

- [x] Classement des mots / expressions les plus difficiles (score le plus bas, nombre d'échecs récents, temps moyen élevé).
      → Réalisé : `hardest` trie par score, échecs sous le seuil orange et essais, affiché dans `HardestList` (template `StatsWordRow.tscn`).
- [ ] Mots les plus maîtrisés / les plus pratiqués.
      → Partiel : liste des mots les plus maîtrisés affichée (`MasteredList`) ; classement des plus pratiqués à ajouter.
- [x] Répartition par sens : rappel `src → dst` vs reconnaissance `dst → src`, avec le score moyen de chaque sens.
      → Réalisé : cartes `CardRecall` / `CardRecognition` avec moyenne, nombre de mots et réponses par sens.
- [x] Liste des mots **à demi-maîtrisés** : reconnaissance réussie mais rappel inverse échoué (voir 2.0.3).
      → Réalisé : `HalfMasteredList` et conseil `HalfMasteredHint`.
- [ ] Répartition par fiche, par unité/leçon du parcours et par type d'exercice (QCM, texte à trous, saisie).
      → Non commencé.
- [ ] Confusions fréquentes : mots dont la traduction a été écrite à la place d'un autre lors d'une erreur (alimentera aussi l'amélioration 2.0.6).
      → Non commencé : la détection existe côté quiz (2.0.5) mais l'historique n'enregistre pas encore le type de confusion.

Petites informations ludiques (fun facts / motivation) :

- [ ] « Mot du jour » ou mot le plus pratiqué récemment.
      → Non commencé.
- [x] Nombre total de réponses depuis le début, meilleure journée, meilleure série de jours.
      → Réalisé : cartes `Answers`, fun facts `FunFactBestDay`, records de série dans les cartes de jours actifs.
- [ ] Langue/pair la plus pratiquée et répartition par paire de langues.
      → Partiel : `FunFactPair` affiche la paire la plus pratiquée ; la répartition détaillée est retournée par `StatsLib` mais pas encore affichée.
- [ ] Palier / progression du mois (« +X mots maîtrisés cette semaine »), avec un message d'encouragement adapté.
      → Partiel : `mastered_this_week` est affiché dans `FunFactWeekProgress` ; le message d'encouragement reste à ajouter.
- [ ] Records de précision (meilleur quiz, plus longue série de bonnes réponses si disponible).
      → Non commencé.

#### 2.0.5 Améliorations de l'interface du quiz et des scores

- [x] Indiquer dans le quiz (mode saisie et mode cartes) :
      - [x] le numéro actuel de la question ;
      - [x] le nombre de questions restantes ;
      - [x] le pourcentage de réussite actuel (score courant / réponses données × 100).
      → Réalisé : `QuizLib.get_status_snapshot()` et `QuizLib.format_quiz_status()` (exposés par `Lib`), `%QuizStatusLabel` dans `Quiz_ecrire.tscn` et `Quiz_cartes.tscn`, `_update_quiz_status()` dans les deux contrôleurs, clés `Remaining: %d` / `Success: %s` dans `ui.csv` ; le cas sans réponse affiche `—` et le pourcentage est arrondi.
- [x] Lorsqu'un utilisateur a faux et écrit la traduction d'un autre mot existant dans la base :
      - [x] détecter la correspondance dans le sens de la question (comparaison via `Lib.traite_txt()` / distance de Levenshtein normalisée, seuil à définir, ex. ≥ 0.85 ou égalité normalisée) ;
      - [x] ne pas déclencher la détection si la réponse est correcte pour le mot demandé ;
      - [x] enregistrer une réponse à score bas (0.0) pour **l'autre mot** via `Tracking.record_answer()` sur la même paire `src/dst` ;
      - [x] afficher à l'utilisateur un message traduit indiquant qu'il a écrit la traduction d'un autre mot (avec le mot concerné), sans révéler la mauvaise réponse comme validée ;
      - [x] ajouter un test unitaire du helper de détection (dans `QuizLib` de préférence) et un test du message affiché.
      → Réalisé : `QuizLib.find_confused_element()` (seuil `CONFUSION_MATCH_THRESHOLD = 0.85`, sens de la question, mot courant ignoré, réponse correcte ignorée) et `QuizLib.record_confusion_penalty()` ; `%Label_Confusion` dans `Quiz_ecrire.tscn`, clé `You wrote the translation of another word: %s` dans `ui.csv` ; pénalité 0.0 enregistrée pour l'autre mot sans modifier les compteurs du quiz.
- [x] Persister les fiches sélectionnées pour le quiz et **tous** les paramètres de quiz :
      - [x] sauvegarder `quiz_selected_fiches` dans `user://settings.json` (ou fichier séparé mais documenté) ;
      - [x] sauvegarder `quiz_sens`, `quiz_type`, `quiz_tot_questions`, `current_quiz_allow_repetitions` et tout nouveau réglage de quiz ;
      - [x] sauvegarder aussi lors de l'ajout/suppression de fiche, de la sélection des fiches de leçons tentées et du lancement du quiz ;
      - [x] au démarrage, revalider les chemins sauvegardés (fichier supprimé, fiche devenue incompatible avec la paire de langues, doublons) et nettoyer silencieusement ;
      - [x] ajouter des tests : sauvegarde/relecture, nettoyage des chemins invalides, changement de langue et conservation des fiches compatibles.
      → Réalisé : `SettingsLib.save_settings()` / `load_settings()` persistent `quiz_selected_fiches` et `current_quiz_allow_repetitions`, `QuizLib.sanitize_selected_fiches()` filtre préfixes autorisés, existence, JSON, doublons et compatibilité de langue ; `PrepareQuiz` persiste chaque mutation et expose `%ChkAllowRepetitions` ; `FileLib.load_file()` et `SettingsLib.load_settings()` ignorent silencieusement un JSON corrompu ; tests headless dédiés ajoutés.

#### 2.0.6 Ordre d'implémentation conseillé

1. Templates et nettoyage visuel (2.0.1) — déplacer `EditFiche` rows, `ChoiceButton`, `Vide` et la roadmap par scènes.
2. Nettoyage du code et suppression du debug/code mort (2.0.2).
3. Persistance complète des paramètres du quiz (2.0.5, dernière partie) + tests.
4. HUD du quiz et détection des mots confondus (2.0.5).
5. `StatsLib` + tests de calcul (2.0.3 et 2.0.4) avant de créer l'écran.
6. Scène de statistiques avec templates dédiés, traductions et vérification dans les deux thèmes.

**Critère d'acceptation 2.0** : plus aucun élément d'interface répété n'est construit exclusivement en code ; plus de `print()` de debug ni de code mort évident ; les paramètres et fiches sélectionnées du quiz survivent à un redémarrage ; le quiz affiche question/restant/réussite ; une confusion avec un autre mot est signalée et abaisse aussi le score de l'autre mot ; la page de statistiques affiche les compteurs, la courbe par réponse, les scores directionnels et les mots à demi-maîtrisés ; tous les nouveaux calculs sont couverts par les tests headless et `gdlint`/`pytest` reste vert.


### 2.1 P0 — Valider le projet dans Godot

Objectif : s'assurer que les corrections ci-dessus fonctionnent réellement et n'ont rien cassé.

- [x] Installer **Godot 4.7.2** (version correspondant à `config/features`).
- [x] Vérifier le chargement headless :
      ```bash
      godot --headless --path . --quit
      ```
      Attendu : aucune erreur de parse, de scène ou de ressource manquante.
      *Note : en headless, `--quit` renvoie 1 même quand tout va bien ; se fier à la sortie,
      pas au code de retour. Le vrai garde-fou est `tests/test_runner.tscn`.*
- [x] Ouvrir l'éditeur et vérifier que tous les scripts se compilent sans erreur
      (panneau *Debugger* / *Errors*).
      *Vérifié via l'import headless de l'éditeur et le chargement de tous les scripts/scènes.*
      *Corrigé au passage : `res/i18n/ui.csv.import` cassait l'import de toutes les textures/
      polices sur un clone propre ; il est désormais régénéré par Godot et ignoré par git.*
- [x] Tester le quiz en mode saisie :
      - lancer 10 questions, vérifier que le résultat affiche bien `/10` ;
      - arrêter après 3 réponses, vérifier `/3` ;
      - répondre partiellement (faute de frappe) et vérifier le score partiel ;
      - tester une fiche de nombres pour vérifier que les chiffres sont acceptés.
- [x] Tester le quiz en mode cartes :
      - 10 questions complètes ;
      - arrêt en cours de question ;
      - quiz avec moins d'éléments que le nombre de questions demandé.
- [x] Tester les fiches personnalisées :
      - créer une fiche, vérifier le fichier dans `user://custom_fiches/` ;
      - modifier le titre, vérifier que les noms des autres langues sont conservés ;
      - changer les colonnes de langues puis enregistrer ;
      - supprimer la fiche et vérifier que le suivi (`Tracking.delete_sheet`) est nettoyé.
- [x] Tester les discussions :
      - ouvrir une discussion dont les tableaux `fr` et `es` n'ont pas la même longueur ;
      - vérifier qu'il n'y a pas de crash et que l'affichage est cohérent.
- [ ] Tester la robustesse :
      - placer un JSON invalide dans `user://custom_fiches/` et vérifier que la liste ne crashe pas ;
      - placer un JSON invalide dans `data/discussions/` (en local) et vérifier le comportement.
- [ ] Tester la persistance :
      - changer la langue cible et les options de quiz ;
      - quitter puis relancer ;
      - vérifier que `user://settings.json` est relu et que l'interface est cohérente.
- [x] Tester la nouvelle unité `u0_debutant` fr→de :
      - [x] les six leçons s'affichent et les exercices se lancent ;
      - [x] toutes les leçons sont accessibles, sans verrouillage ;
      - [x] les 7 fiches de base apparaissent pour la paire fr→de.
- [x] Vérifier la navigation dans les cours :
      - racine de `fr_es`, sous-dossier, fichier `.txt` ;
      - dossier dont le nom contient un point ;
      - paire de langues sans dossier de cours (message vide, pas de crash).

**Critère d'acceptation** : aucun crash, scores corrects, préférences conservées, et
aucune erreur dans la console Godot.

### 2.2 P1 — Tests automatisés et CI

Objectif : éviter les régressions sur le quiz, le tracking et les outils Python.

- [x] Choisir une stratégie de test GDScript :
      - option B retenue : scène headless `tests/test_runner.tscn` sans dépendance externe
        (pas de GUT).
- [x] Ajouter `tests/` avec :
      - [x] test de `Lib.traite_txt` (accents, chiffres, ponctuation) ;
      - [x] test de `Lib.normalized_levenshtein_distance` ;
      - [x] test de `Lib.get_fiche_id` / `get_fiche_langs` sur fiche valide et invalide ;
      - [x] test de `Tracking.rebuild_state` à partir d'un historique JSONL factice ;
      - [x] test de `Tracking.record_answer` (score pondéré, `last_n`, `tries`) ;
      - [x] tests de sélection du quiz (`get_quiz_weight`, sans répétition) ;
      - [x] tests de `Lib.get_sheet_mastery` et `CourseProgress` ;
      - [x] tests pytest de `data/verify_errors.py`, `tools/migrate_fiches.py` et des données
            JSON livrées (`data/fiches`, `data/discussions`, `data/exercises`,
            `data/curriculum`).
- [x] Ajouter un fichier `.gdlintrc` et une commande de lint :
      ```bash
      gdlint global pages tests
      ```
      (les règles de nommage/ordre existantes sont désactivées et documentées ; les corriger
      progressivement lors du refactor 2.7).
- [x] Ajouter une CI GitHub Actions (`.github/workflows/ci.yml`) :
      - [x] job GDScript : Godot 4.7.2 headless + `gdlint` + tests ;
      - [x] job Python : `pytest` sur `tests/` + `data/verify_errors.py`.
- [x] Rendre `data/verify_errors.py` importable et testable :
      - [x] déplacer l'exécution dans `main()` sous `if __name__ == "__main__":` ;
      - [x] remplacer `open("./language-codes.json")` par un chemin relatif au fichier
            (`Path(__file__).parent / "language-codes.json"`) ;
      - [x] ajouter des tests sur des extraits BBCode valides/invalides ;
      - [x] corriger `TAG_TYPES` : `url`/`hint` attendent du texte, `lang` attend un code ISO
            (le type 5 n'était pas validé, ce qui laissait passer `[lang=zz]`).
- [x] Ajouter un `Makefile` regroupant :
      ```bash
      gdlint global pages tests
      python -m pytest tests -q
      python data/verify_errors.py
      godot --headless --path . --quit
      godot --headless --path . res://tests/test_runner.tscn
      ```

**Critère d'acceptation** : la CI passe sur `main`, et les tests couvrent le calcul du score
du quiz et la reconstruction du tracking. *(Vérifié localement : 25 tests GDScript / 1860
assertions, 169 tests pytest, `gdlint` sans erreur.)*

### 2.3 P1 — Localiser l'interface

Objectif : l'interface est actuellement entièrement en français, alors que l'application sert
à apprendre plusieurs langues.

- [x] Créer `res/i18n/` avec des fichiers CSV de traduction :
      - [x] `ui.csv` avec les colonnes `fr` et `en` ;
      - [ ] `ui_es.csv` / `ui_de.csv` (colonnes supplémentaires dans `ui.csv`).
- [x] Charger les traductions au runtime dans `Global._load_translations()` :
      ```gdscript
      var f := FileAccess.open("res://res/i18n/ui.csv", FileAccess.READ);
      var header := f.get_csv_line(); # ["keys", "fr", "en"]
      ```
      Chaque colonne de locale devient une ressource `Translation` ajoutée via
      `TranslationServer.add_translation()`. En export, le CSV n'est pas inclus : le
      runtime retombe sur les ressources `.translation` générées par l'éditeur.
- [ ] Vérifier que `res/i18n/ui.csv` est bien inclus dans les exports (mode « toutes les
      ressources »).
- [ ] Recenser les chaînes en dur restantes :
      ```bash
      rg -n 'text = "|\.text = "|%Label.*\.text = "' pages global
      ```
- [x] Remplacer les chaînes dynamiques par des clés `tr("...")` dans les scripts.
- [ ] Vérifier écran par écran que les textes statiques des `.tscn` sont bien traduits
      automatiquement par Godot.
- [ ] Prioriser les écrans restants :
      - [ ] `MainMenu.tscn` ;
      - [ ] `PrepareQuiz.tscn` / `Quiz_*.tscn` / `Quiz_result.tscn` ;
      - [ ] `FichesCustom/*.tscn` ;
      - [ ] `Parametres/*.tscn` ;
      - [ ] `NotionsImportantes/Cours.tscn` ;
      - [ ] `Discussions/*.tscn`.
- [x] Ajouter un sélecteur de langue d'interface (distinct de la paire de langues apprises)
      dans les paramètres.
- [x] Persister la locale d'interface dans `user://settings.json` (`"ui_locale": "fr"`).
- [ ] Tester le changement de locale à chaud et vérifier que les textes longs ne débordent pas
      (les libellés allemands/anglais sont souvent plus longs).
- [ ] Localiser le contenu des cours (les `.txt` sont actuellement en français).
      - [ ] Planifier cette traduction de tous les cours actuels du francais vers les autres langues sources afin d'avoir le graphe complet de toutes les langues sources vers toutes les langues cibles possibles.
      - [ ] Aussi, la plupart des cours actuels, à part le (fr -> de) et le (en -> fr) qui sont plus développés, sont vraiment très incomplets et nécessitent beaucoup de travails aussi.

**Critère d'acceptation** : l'application démarre en français par défaut, peut basculer en
anglais, et aucune chaîne visible ne reste codée en dur dans les écrans prioritaires.

### 2.4 P1 — Hygiène des données et des chemins

Objectif : éviter les problèmes de chemins accentués / espaces / apostrophes lors des exports
(Windows, Android, macOS) et fiabiliser les données.

- [x] Lister les fichiers à risque : 195 chemins renommés (accents, CJK, apostrophes).
      Convention retenue : ASCII, sans espace, apostrophe remplacée par `_`, translittération
      `unidecode` pour le chinois/japonais/coréen (ex. `Debutant`, `Structures_Avancees`,
      `Regles_d_ecriture`, `Etiquette`, `Ba_ba.txt`, `Se_presenter.json`).
- [x] Script de renommage idempotent : `tools/ascii_paths.py` (dry-run par défaut,
      `--apply` pour exécuter ; nécessite `unidecode`). Il met à jour `data/curriculum/*.json`
      et `tools/build_fr_de_content.py`.
- [x] Mettre à jour les références (curriculum, générateur, README, TODO).
- [x] Déplacer `data/discussions/Template.json_` vers `data/templates/discussion_template.json`
      pour ne pas polluer la liste des discussions.
- [ ] Décider du sort du russe :
      - [ ] soit décommenter `"ru"` dans `Global.LANGUAGES_NAMES` et vérifier les cours `fr_ru` ;
      - [ ] soit retirer les données `ru` des fiches ou documenter qu'elles sont inactives.
- [x] Lancer le vérificateur BBCode sur tous les cours :
      ```bash
      python data/verify_errors.py
      ```
      Résultat : aucune erreur.
- [x] Lancer `compute_importance.py` en `--dry-run` : 6041 valeurs calculées, aucun
      avertissement bloquant.
- [x] Validateur de schéma JSON : `tests/test_data.py` vérifie les fiches v2, les discussions,
      les curriculum et les exercices (mcq/cloze/typing).

**Critère d'acceptation** : aucun chemin de ressource ne contient de caractère accentué ou
d'espace, les cours passent le vérificateur BBCode, et les fiches respectent le schéma v2.
Vérifié : 0 chemin non ASCII / avec espace / avec apostrophe sous `data/`.

### 2.5 P1 — Finir le quiz (UX et robustesse)

- [x] Ajouter une fiche de vocabulaire par leçon fr→de (`data/fiches/lesson_fr_de_*.json`)
      et référencer chaque fiche dans le champ `sheet` du curriculum.
      → Les fiches sont désormais **artisanales** (plus de script de génération) et validées
      après les exercices ; voir `docs/dev/TODO_lesson_sheets.md` pour les packs à traiter.
- [x] Ajouter des exercices pour toutes les leçons fr→de (68 leçons, 10 unités) via
      `tools/generate_missing_exercises.py` ; chaque cours a désormais un JSON d'exercices
      correspondant dans `data/exercises/fr_de/`.
- [x] Ajouter le bouton **Select sheets of attempted lessons** dans le sélecteur de fiches du
      quiz : il ajoute toutes les fiches de leçons pour lesquelles au moins un exercice a été
      essayé (`CourseProgress.has_attempts`).

- [x] Corriger le double avancement possible via la touche Entrée :
      `Quiz_ecrire.gd` écoute à la fois `Bt_Validate` et l'action `Quiz_Input_Validate`.
      Ajouter un verrou (`is_processing` ou vérification stricte de `current_quiz_state`)
      pour éviter de passer deux états d'un coup.
      → Réalisé : l'écoute `_input`/`Quiz_Input_Validate` a été retirée de `Quiz_ecrire.gd` ; la validation passe par `LineEdit.text_submitted` (uniquement en état 1) ou par le bouton focalisé, sans double avancement.
- [x] Rendre `current_quiz_allow_repetitions` configurable :
      - [x] ajouter une option dans `PrepareQuiz.tscn` ;
      - [x] la sauvegarder dans `Global.save_settings()` ;
      - [x] vérifier le comportement de `select_quiz_next_question()` dans les deux modes.
      → Réalisé en 2.0.5 (`%ChkAllowRepetitions`, persistance dans `SettingsLib`, tests de sélection).
- [x] Persister les fiches sélectionnées :
      - [x] stocker `quiz_selected_fiches` dans `settings.json` (ou un fichier séparé) ;
      - [x] revalider les chemins au démarrage (fiche supprimée, langues changées).
      → Réalisé en 2.0.5 (`SettingsLib` + `QuizLib.sanitize_selected_fiches()`).
- [x] Rendre tout le déroulement du quiz utilisable uniquement au clavier sur ordinateur :
      - [x] focaliser automatiquement le champ de saisie à chaque nouvelle question (`Quiz_ecrire`) ;
      - [x] focaliser les boutons d'action (démarrer, valider, question suivante, résultats) ;
      - [x] naviguer dans les cartes et les boutons de notation au clavier (`Quiz_cartes`) ;
      - [x] permettre l'arrêt avec Échap et tester le parcours clavier en headless.
      → Réalisé : `_focus_active_control()` après chaque changement d'état dans `Quiz_ecrire`, `Quiz_cartes`, `Quiz_result` et `PrepareQuiz` ; `LineEdit.text_submitted` valide la saisie ; `Card.tscn` et les boutons sont focalisables ; `ui_cancel` quitte le quiz/résultat ; test `quiz: keyboard flow` ajouté.
- [ ] Afficher un avertissement avant de lancer un quiz si le nombre d'éléments disponibles
      est inférieur au nombre de questions demandé.
- [ ] Améliorer le retour utilisateur :
      - [ ] afficher la réponse attendue même en cas de score partiel ;
      - [ ] distinguer « réponse vide » de « mauvaise réponse » ;
      - [ ] proposer un bouton « revoir la fiche » à la fin du quiz.
- [ ] Ajouter des tests pour `init_quiz_turn` (limite, plus d'éléments, répétitions).

**Critère d'acceptation** : un quiz de 10 questions affiche toujours `/10`, la touche Entrée
ne saute pas d'état, et les options choisies sont conservées entre deux lancements.

### 2.6 P2 — Caches, historique et schémas

- [ ] Appliquer `MAX_LOADED_FICHES` / `MAX_LOADED_DISCUSSIONS` :
      - [ ] implémenter une éviction LRU simple dans `Global` ;
      - [ ] ou supprimer ces constantes si elles restent inutilisées.
- [ ] Borner l'historique `user://tracking/history/*.jsonl` :
      - [ ] ajouter une compaction (réécriture périodique) ou une rotation ;
      - [ ] documenter la politique de conservation.
- [ ] Versionner explicitement les schémas :
      - [ ] `schema` dans `settings.json` et `config.json` ;
      - [ ] migration si une clé change ;
      - [ ] test de compatibilité avec un ancien `config.json`.
- [ ] Éviter l'écriture d'historique à chaque réponse si `flush_every_answer` est faux
      (déjà le cas pour l'état, mais l'historique est toujours écrit) :
      - [ ] option pour bufferiser l'historique ;
      - [ ] s'assurer qu'un crash ne perd pas plus d'une réponse.
- [ ] Ajouter des tests pour `flush()`, `_exit_tree()` et `delete_sheet()`.

**Critère d'acceptation** : le cache ne grandit pas indéfiniment, l'historique reste borné,
et une montée de version ne casse pas les données existantes.

### 2.7 P2 — Refactoriser les conventions et l'architecture

- [ ] Écrire un guide de style court dans `docs/dev/STYLE.md` :
      - [ ] identifiants de code en anglais, chaînes UI via `tr()` avec des clés stables ;
      - [ ] fichiers `snake_case.gd`, classes `PascalCase` ;
      - [ ] une fonction = une responsabilité ;
      - [ ] types de retour explicites.
- [ ] Renommer progressivement les fichiers incohérents
      (`Quiz_cartes.gd` → `quiz_cards.gd`, `PrepareQuiz.gd` → `quiz_setup.gd`, etc.).
- [x] Découper `Global`/`Lib` en modules domaine sous `global/modules/` : `FileLib`,
      `FicheLib`, `DiscussionLib`, `CurriculumLib`, `MasteryLib`, `QuizLib`, `TextLib`,
      `I18nLib`, `SettingsLib`. `Global`/`Lib` restent des façades compatibles pour ne pas
      casser les scènes existantes.
- [x] Ajouter `SettingsLib` : `check_setting`, `get_setting`, `set_setting` (langues
      source/destination et langue de l'interface) et `reset_user_data_and_quit()`.
- [x] Déplacer les styles inline des scènes vers des variations de thème
      (`CardButton`, `WhiteCard`, `WordChip`, `PurpleCard`, `PurpleCardPanel`, `ListRow`,
      `DiscussionBubble`, `CoursePanel`, `PopupCard`, `SelectionPanel`) définies dans
      `AppTheme.tres` et `DarkAppTheme.tres`. Les styles très proches ont été fusionnés.
- [x] Page Paramètres : sélecteur de langue d'interface, sélecteur de thème, export/import
      ZIP des données utilisateur et réinitialisation complète sous confirmation.
- [x] `DarkAppTheme.tres` : palette sombre réelle (fond, panneaux, boutons, champs,
      séparateurs, barres de défilement) et mêmes variations que le thème clair.
- [ ] Extraire l'état du quiz de `Global` vers une classe dédiée (`QuizSession`).
- [ ] Remplacer les dictionnaires à clés String par des `Resource` typées pour les fiches
      et les éléments (ou au minimum des `class_name`).
- [ ] Corriger les noms `..._for_theses_langs` → `..._for_current_langs`.
- [ ] Nettoyer le code mort :
      - [ ] `MainMenu._on_bt_parametres_pressed()` (`pass`, bouton caché) ;
      - [ ] `Global.fiches_uses` / `discussions_uses` s'ils ne servent pas ;
      - [ ] `ListeDiscussions` peut utiliser `Lib.get_discussions()`.
- [ ] Uniformiser la connexion des signaux (tout dans `_ready()` ou tout dans les `.tscn`).

**Critère d'acceptation** : le guide de style existe, les nouveaux fichiers le respectent, et
les anciens sont migrés au fur et à mesure sans casser les scènes.

### 2.8 P2 — Packaging, licence et crédits

- [x] Choisir une licence pour le code et ajouter un fichier `LICENSE` (MIT, 2026).
- [x] Vérifier et créditer les licences des ressources :
      - [x] police Merriweather (OFL déjà présent) ;
      - [x] drapeaux de `res/Flags/` ;
      - [x] icônes de `res/icons/`.
- [ ] Ajouter des captures d'écran au README (`docs/screenshots/`).
- [ ] Ajouter des presets d'export (`export_presets.cfg` n'est pas versionné actuellement) :
      - [ ] desktop Linux/Windows/macOS ;
      - [ ] Android.
- [ ] Tester un export réel et vérifier les chemins de données (`res://` en lecture seule,
      `user://` pour les fiches et le tracking).
- [ ] Ajouter un `CHANGELOG.md` et une politique de version (SemVer).

**Critère d'acceptation** : un export de test se lance, lit les fiches embarquées et écrit
les fiches utilisateur dans `user://`.

### 2.9 P1 — Ouvrir l'application à d'autres langues sources

Objectif : permettre à un apprenant non francophone d'utiliser l'application avec sa propre
langue comme langue source (par exemple `en → es`).

- [x] Activer la sélection de la langue source dans `Change_Languages_To_Learn.tscn`.
- [x] Ajouter le parcours débutant fr→de (`u0_debutant`, six leçons et exercices) comme
      modèle de progression pour les autres paires source/cible.
- [ ] Ajouter du contenu de cours pour chaque nouvelle paire source/cible :
      - [ ] adapter le parcours débutant aux paires `en→es`, `en→de`, etc. ;
      - [ ] créer `data/cours/<src>_<dst>/` avec la même arborescence que `fr_es` ;
      - [ ] adapter `data/prompt_cours.txt` pour générer les cours dans la langue source ;
      - [ ] vérifier les tags BBCode avec `verify_errors.py`.
- [ ] Vérifier que les fiches existantes contiennent bien la langue source et la langue cible ;
      sinon, créer des fiches dédiées ou compléter les éléments manquants.
- [ ] Ajouter les traductions d'interface pour la nouvelle langue source si elle diffère de
      `fr`/`en` (colonne supplémentaire dans `ui.csv`).
- [ ] Tester les parcours complets :
      - [ ] `en → es` (cours + fiches + quiz) ;
      - [ ] `en → de` ;
      - [ ] une paire sans contenu de cours (doit afficher une liste vide sans crash).
- [ ] Documenter dans le README les paires réellement disponibles.
- [ ] Documenter à l'intérieur de l'application le contenu réellement disponible pour chaque paire de langue
- [ ] Décider du sort du russe (`ru`) : ~~l'exposer dans le sélecteur ou~~ retirer les données.
      - [ ] Retirer le russe des données

**Critère d'acceptation** : une paire non-française peut être sélectionnée, les fiches et quiz
fonctionnent, et le navigateur de cours affiche le contenu `data/cours/<src>_<dst>/` s'il existe.

---

## 3. Backlog (idées)

- [ ] Répétition espacée plus fine (SM-2 ou FSRS) à la place du score pondéré actuel.
- [ ] Écran de statistiques (mots appris, taux de réussite, temps par question).
- [ ] Import / export de fiches (CSV, Anki, JSON).
- [ ] Recherche dans les fiches et les cours.
- [ ] Prononciation audio / TTS.
- [ ] Objectifs quotidiens et rappels.
- [ ] Accessibilité : taille de police, contraste, navigation clavier.

---

## 4. Commandes utiles

```bash
# Lancer le projet
godot --path .

# Vérification headless
godot --headless --path . --quit

# Lint GDScript (si gdtoolkit est installé)
gdlint global pages

# Formater GDScript
gdformat global pages

# Outils Python
python tools/migrate_fiches.py
python tools/compute_importance.py --dry-run
cd data && python verify_errors.py

# Exporter toutes les plateformes et générer les sommes SHA-256
python tools/export_all.py --godot "D:/path/to/Godot_v4.7.2-stable_win64.exe"
```

---

## 5. Notes et risques

- **Pas de binaire Godot dans l'environnement de travail** : les corrections ont été validées
  par parsing statique (`gdtoolkit`) mais pas par exécution. La section 2.1 est donc prioritaire.
- **`project.godot` cible Godot 4.7.2** : les exports Android utilisent Target SDK 37 et
  Build-Tools 37.0.0.
- **Les cours sont générés** (voir `data/prompt_cours.txt`) : toute correction de contenu doit
  être répercutée dans les prompts ou dans `data/verify_errors.py`.
- **Chemins accentués** : risque principal pour les exports Android/Windows ; à traiter avant
  la première release publique.
- **Pas de licence** : la licence MIT est ajoutée (`LICENSE`) ; vérifier et créditer les
  licences des ressources tierces (drapeaux, icônes) avant distribution.
