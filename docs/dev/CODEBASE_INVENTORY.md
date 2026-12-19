# Inventaire du code — `global/` et `pages/`

Dernière mise à jour : 2026-12-19

Cet inventaire accompagne le nettoyage 2.0.2. Il liste le rôle de chaque script,
ses dépendances principales et les éventuels doublons avec `global/modules/`.
Objectif : garder les scripts de scène comme contrôleurs d'interface et concentrer
les règles métier dans les modules.

## 1. Noyau et modules (`global/`)

| Script | Rôle | Dépendances principales | Doublons / remarques |
| --- | --- | --- | --- |
| `Global.gd` | Autoload d'état global : chemins, constantes de quiz, langues courantes, préférences d'interface, état de session quiz/exercice, caches de fiches/discussions, filet de sécurité de traduction. | `SettingsLib`, `I18nLib` | Porte encore l'état de session quiz/exercice consommé par les modules et les contrôleurs. `MAX_LOADED_FICHES` / `MAX_LOADED_DISCUSSIONS` restent en attente d'une décision en 2.6. |
| `Lib.gd` | Façade de compatibilité `Lib.*` qui délègue aux modules métier. | Tous les modules `*Lib` | Doublon volontaire de façade uniquement ; aucune règle métier propre. |
| `Tracking.gd` | Suivi par élément (état, historique, config), calcul de couleur/statut de maîtrise. | Fichiers JSON/JSONL, `Global` | Lit la config de maîtrise pour les couleurs/statuts ; `MasteryLib` expose les mêmes seuils pour les règles de leçon. |
| `CourseProgress.gd` | Progression des exercices de cours, historique et maîtrise de leçon. | Fichiers JSONL, `Global` | Consommé par `MasteryLib` et `ExerciseLib`. |
| `modules/BackupLib.gd` | Export/import ZIP des données utilisateur. | `SettingsLib`, `I18nLib`, `Tracking`, `CourseProgress`, `Global` | Aucun doublon métier. |
| `modules/CurriculumLib.gd` | Chargement des parcours, leçons, exercices et chemins de fiches de leçon. | `FileLib` | Aucun doublon. |
| `modules/DiscussionLib.gd` | Chargement et accès aux discussions. | `FileLib`, `Global` | Utilisé par `FicheLib` pour convertir une discussion en fiche. |
| `modules/ExerciseLib.gd` | Chargement d'une session d'exercices, mélange, scoring MCQ/texte, réponse correcte, moyenne et enregistrement d'une réponse. | `CurriculumLib`, `TextLib`, `CourseProgress` | Logique extraite des contrôleurs `ExerciceSession` et `EditFiche` ; aucun doublon avec un autre module. |
| `modules/FicheLib.gd` | Chargement/recherche de fiches, helpers de fiches personnalisées, construction du payload de sauvegarde d'une fiche. | `DiscussionLib`, `FileLib`, `Global` | Contient aussi la conversion discussion → fiche (volontairement déléguée à `DiscussionLib`) ; `build_sheet_data()` remplace l'ancienne logique d'`EditFiche`. |
| `modules/FileLib.gd` | Accès disque : liste de fichiers, lecture texte/JSON, sauvegarde JSON. | `Global` | `load_file()` ignore silencieusement un JSON invalide (retourne `{}`). |
| `modules/I18nLib.gd` | Chargement des traductions depuis les ressources importées ou le CSV brut. | `Global` | Aucun doublon. |
| `modules/MasteryLib.gd` | Importance, maîtrise de fiche/cours/dossier, seuils vert/orange, maîtrise d'une leçon de parcours. | `Tracking`, `FicheLib`, `CurriculumLib`, `CourseProgress` | Les seuils sont lus dans la même config que `Tracking` ; `MasteryLib` est la porte d'entrée pour les règles de maîtrise. |
| `modules/QuizLib.gd` | Initialisation quiz, sélection pondérée, tirage du sens, tour de quiz, scoring de saisie, soumission de réponse, clé de commentaire, validation des fiches sélectionnées, snapshot/format du HUD et détection/pénalité des mots confondus. | `MasteryLib`, `Tracking`, `FicheLib`, `FileLib`, `TextLib`, `Global` | Centralise la logique auparavant dupliquée dans `Quiz_cartes`, `Quiz_ecrire` et `Quiz_result` ; le HUD et les confusions sont consommés via `Lib`. |
| `modules/SettingsLib.gd` | Lecture/écriture des préférences (dont fiches sélectionnées et paramètres de quiz), validation des réglages, thème, langue d'interface, réinitialisation. | `Global`, `QuizLib` | Source des listes `SUPPORTED_UI_LOCALES` / `SUPPORTED_UI_THEMES` ; les fiches sauvegardées sont revalidées à la lecture et à l'écriture. |
| `modules/StatsLib.gd` | Agrégation en lecture seule des statistiques : chargement des historiques JSONL et états de suivi, filtres, rejeu de la courbe par réponse, maîtrise par sens, mots à demi-maîtrisés, classements, fun facts et contexte (fiches personnalisées, leçons tentées via `CourseProgress`). | `Tracking`, `CourseProgress`, `MasteryLib`, `FileLib`, `FicheLib`, `CurriculumLib` | Aucune écriture dans les fichiers de suivi ; `StatsLib` expose aussi `load_tracking_states()`, `count_available_words()` et `resolve_word_label()`. |
| `modules/TextLib.gd` | Normalisation de texte, distance de Levenshtein, clé de recherche des fiches. | — | `make_search_key()` remplace l'ancien helper privé de `ListeFiches`. |

## 2. Écrans et composants (`pages/menu_principal/`)

### Accueil et outils

| Script | Rôle | Dépendances principales | Doublons / remarques |
| --- | --- | --- | --- |
| `MainMenu.gd` | Contrôleur du menu principal : premier lancement, drapeaux, indice, navigation. | `SettingsLib`, `Global` | `_on_bt_parametres_pressed()` est bien utilisé par une connexion de `MainMenu.tscn` (à ne pas supprimer). |
| `MoreDataAndTools/more_data_and_tools.gd` | Navigation vers Discussions, Statistiques et retour accueil. | — | Le bouton Dictionary est un stub `pass` en attente de fonctionnalité ; `Bt_Stats` ouvre la page de statistiques. |
| `Welcoming/welcoming.gd` | Onboarding : choix source/cible, sauvegarde, validation. | `Global`, `SettingsLib`, `Element_Item_Lang` | Utilise `%Bt_Valider` (plus de chemin `get_node`). |
| `Welcoming/welcome_background.gd` | Fond animé avec libellés flottants de bienvenue. | — | Libellés décoratifs générés en code (effet de fond assumé). |
| `Welcoming/welcoming_animation.gd` | Animation 3D des libellés sur un `Path3D`. | `WelcomingAnimation.tscn` | Accède au chemin via `%Path3D` (plus de `$Path3D`). |

### Discussions

| Script | Rôle | Dépendances principales | Doublons / remarques |
| --- | --- | --- | --- |
| `Discussions/Bt_Discussion.gd` | Template `ButtonDiscussion` : titre et signal de pression. | — | Expose `set_title()`, pas de chemin interne. |
| `Discussions/ListeDiscussions.gd` | Liste les discussions disponibles pour la paire courante. | `Lib`, `Global`, `Bt_Discussion.tscn` | Utilise `Lib.get_discussions()` ; indice toujours via `tr()`. |
| `Discussions/Discussion.gd` | Affiche une discussion en deux langues avec `EltDiscussion`. | `Lib`, `Global`, `Elt_Discussion.tscn` | Indice toujours via `tr()`, sans condition de locale. |
| `Discussions/Elt_Discussion.gd` | Template `EltDiscussion` : texte bilingue, couleur et alignement. | — | Expose `set_text()`. |

### Exercices

| Script | Rôle | Dépendances principales | Doublons / remarques |
| --- | --- | --- | --- |
| `Exercices/ExerciceSession.gd` | Contrôleur de session d'exercices (MCQ, cloze, saisie) et affichage du feedback. | `Global`, `Lib`, `CourseProgress`, `ChoiceButton.tscn` | La logique métier est dans `ExerciseLib` via `Lib.*` ; les méthodes `_shuffled_indices`, `_score_mcq`, `_score_text` sont de simples délégations. |

### Fiches personnalisées

| Script | Rôle | Dépendances principales | Doublons / remarques |
| --- | --- | --- | --- |
| `FichesCustom/Bt_Fiche.gd` | Template `ButtonFiche` : titre et point de maîtrise. | `KnowledgeDot` | Expose `set_title()`, `set_mastery()`. |
| `FichesCustom/ListeFiches.gd` | Liste les fiches de la paire courante, filtre par recherche et affiche la maîtrise. | `Lib`, `Global`, `Bt_Fiche.tscn` | Utilise `Lib.make_search_key()` ; plus de constante `DATA_PATH` inutilisée. |
| `FichesCustom/Fiche.gd` | Affiche une fiche paginée avec `EltFiche`. | `Lib`, `Global`, `EltFiche.tscn` | Indice toujours via `tr()`. |
| `FichesCustom/EditFiche.gd` | Contrôleur d'édition : lignes, langues, sauvegarde/suppression. | `Lib`, `Global`, `EditFicheRow`, `Element_Item_Lang` | `_build_sheet_data()` collecte les lignes puis délègue le nettoyage/validation à `FicheLib.build_sheet_data()`. |
| `FichesCustom/EltFiche.gd` | Template `EltFiche` : colonnes de mots et point de maîtrise. | `Mot.tscn`, `Vide.tscn`, `Tracking` | Instancie les scènes `Mot`/`Vide` ; aucun chemin de nœud interne depuis l'extérieur. |
| `FichesCustom/elt_edit_row.gd` | Template `EditFicheRow` : une ligne éditable (source, cible, suppression). | `EltEditRow.tscn` | Expose `create/setup/refresh/commit/get_element`, signal `remove_requested`. |
| `FichesCustom/Mot.gd` | Template `Mot` : affiche un mot. | — | Expose `set_word()`. |
| `FichesCustom/Vide.gd` | Marqueur `Vide` pour les espacements de fiche. | — | Aucun code métier. |

### Notions importantes / parcours

| Script | Rôle | Dépendances principales | Doublons / remarques |
| --- | --- | --- | --- |
| `NotionsImportantes/Cours.gd` | Contrôleur du mode parcours et de l'explorateur de cours. | `Lib`, `Global`, `ButtonFile`, `ButtonDirectory`, `Roadmap*` | Les seuils et la maîtrise de leçon passent par `Lib.get_green_threshold()` et `Lib.get_curriculum_lesson_mastery()`. |
| `NotionsImportantes/ButtonFile.gd` | Template `ButtonFile` : fichier, statut, maîtrise, icône et mode dossier parent. | `KnowledgeDot` | Expose `set_display_text`, `set_status`, `set_mastery`, `set_icon`, `set_mastery_visible`, `set_as_parent_folder` ; plus de `print()`. |
| `NotionsImportantes/ButtonDirectory.gd` | Template `ButtonDirectory` : dossier et maîtrise. | `KnowledgeDot` | Plus de `print()`. |
| `NotionsImportantes/RoadmapUnitHeader.gd` | Template d'en-tête d'unité de parcours. | — | Expose `setup()`. |
| `NotionsImportantes/RoadmapLessonRow.gd` | Template de ligne de leçon du parcours. | `ButtonFile` | Expose `setup()`, signal `lesson_pressed`. |

### Statistiques

| Script | Rôle | Dépendances principales | Doublons / remarques |
| --- | --- | --- | --- |
| `Statistiques/Stats.gd` | Contrôleur de la page de statistiques : filtres, cartes d'aperçu, deux courbes séparées (mots maîtrisés / taux), listes et fun facts. | `Lib`, `Global`, `StatsCard`, `StatsCurve`, `StatsWordRow` | Aucune règle métier ; les éléments répétés viennent des templates `.tscn` et les filtres sont déclarés dans `Stats.tscn` ; le scroll horizontal est désactivé et les filtres ne s'élargissent plus au plus long libellé. |
| `Statistiques/StatsCard.gd` | Template de carte d'aperçu ou de score directionnel. | — | `card_title` exporté et éditable dans l'inspecteur ; `setup_value()` remplit valeur/détail. |
| `Statistiques/StatsCurve.gd` | Template de carte de courbe de progression avec légende et état vide ; séries activables par `show_mastered`, `show_mastery`, `show_success`. | `StatsCurvePlot` | Reçoit les points de `StatsLib` via `set_curve()` ; le tracé reste dans le nœud `%Plot` ; la page utilise deux instances (`%StatsCurve` pour le nombre brut de mots maîtrisés, `%RatesCurve` pour les taux). |
| `Statistiques/StatsCurvePlot.gd` | Nœud `Control` dédié au dessin de la courbe (séries activables, repères d'échelle). | — | Paramètres visuels et séries exportés (couleurs, épaisseur, grille, marges, échelle) éditables dans l'inspecteur. |
| `Statistiques/StatsWordRow.gd` | Template de ligne de mot avec point de maîtrise, détail, barre et score. | `KnowledgeDot` | Expose `setup()` ; aucun chemin de nœud interne utilisé depuis la page. |

### Paramètres et licences

| Script | Rôle | Dépendances principales | Doublons / remarques |
| --- | --- | --- | --- |
| `Parametres/MainSettings.gd` | Contrôleur des paramètres : langue d'interface, thème, sauvegarde/import/reset. | `SettingsLib`, `BackupLib`, `Global` | Utilise les listes de `SettingsLib` ; textes d'options via `tr()`. |
| `Parametres/Change_Languages_To_Learn.gd` | Écran de changement des langues source/cible et de la langue d'interface. | `Global`, `SettingsLib`, `Element_Item_Lang` | `UI_LOCALES` local suit l'ordre des items de la scène (différent de `SettingsLib.SUPPORTED_UI_LOCALES`) ; `UI_LOCALE_LABELS` inutilisé supprimé. |
| `Parametres/Element_Item_Lang.gd` | Template `Element_Item_Lang` : drapeau + nom de langue. | `Global` | Expose `set_lang()`, signal `lang_selected`. |
| `Parametres/LicensePage.gd` | Affiche les licences et attributions. | `license_intro` (`res/i18n/ui.csv`), fichiers de licence | Plus de condition `Global.ui_locale == "fr"` : l'introduction vient de `tr("license_intro")`. |

### Quiz

| Script | Rôle | Dépendances principales | Doublons / remarques |
| --- | --- | --- | --- |
| `Quiz/PrepareQuiz.gd` | Écran de préparation : sélection des fiches, sens, type, nombre de questions, répétitions ; persistance de chaque mutation et des options ; focus clavier sur les actions. | `Global`, `Lib`, `AjoutsFichesQuiz`, `BoutonAjoutFicheQuiz` | Options et textes d'options via `tr()` ; scène de bouton typée en constante ; sélection revalidée dans `_ready()` ; `%BtStartQuiz` focalisé au démarrage et après fermeture du popup. |
| `Quiz/AjoutsFichesQuiz.gd` | Panneau d'ajout de fiches au quiz, avec sélection groupée des leçons tentées. | `Lib`, `Global`, `BoutonAjoutFicheQuiz` | Aucun doublon métier. |
| `Quiz/BoutonAjoutFicheQuiz.gd` | Template `BoutonAjoutFicheQuiz` : ajouter/retirer une fiche. | — | Expose `setup()`, signal `on_ajout`. |
| `Quiz/Card.gd` | Template `QuizCard` : carte recto/verso. | — | Expose `set_text_content()` ; `Card.tscn` est focalisable au clavier (`focus_mode = 2`). |
| `Quiz/Quiz_cartes.gd` | Contrôleur du quiz en cartes. | `Lib`, `Global` | Tour, soumission, score et HUD délégués à `QuizLib` via `Lib` ; `_focus_active_control()` suit l'état (démarrer, carte 1, carte 2, notation) et Échap arrête le quiz. |
| `Quiz/Quiz_ecrire.gd` | Contrôleur du quiz en saisie. | `Lib`, `Global` | Tour, scoring et soumission délégués à `QuizLib` ; `LineEdit.text_submitted` valide sans double avancement ; `_focus_active_control()` refocalise le champ à chaque nouvelle question et le bouton suivant après réponse ; Échap arrête le quiz. |
| `Quiz/Quiz_result.gd` | Écran de résultat du quiz. | `Lib`, `Global`, `Tracking` | Commentaire et ratio délégués à `QuizLib` ; indice toujours via `tr()` ; focus sur `%Bt_redo_Quiz` et Échap vers le menu. |

## 3. Écarts et points de vigilance restants

- `SettingsLib.SUPPORTED_UI_LOCALES` et `Change_Languages_To_Learn.UI_LOCALES` ne sont pas dans le même ordre à cause de l'ordre des items de la scène historique ; l'alignement complet relève du refactor de conventions 2.7.
- `Global` porte encore l'état de session quiz/exercice ; il est partagé avec les modules et les contrôleurs en attendant un découpage plus fin.
- `MAX_LOADED_FICHES` / `MAX_LOADED_DISCUSSIONS` sont toujours inutilisés et seront tranchés en 2.6 (éviction LRU ou suppression).
- `MoreDataAndTools._on_bt_dictionary_pressed()` est un stub assumé tant que la fonctionnalité dictionnaire n'est pas branchée.
- `welcome_background.gd` génère volontairement ses libellés décoratifs en code ; ce n'est pas un écran construit à la main au sens de 2.0.1.
