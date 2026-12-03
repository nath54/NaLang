# NaLang

NaLang est une petite application (Godot 4) pour apprendre plusieurs langues de façon ludique :

- des **fiches de cours** hiérarchisées (grammaire, conjugaison, lexique, culture, écriture…) ;
- des **fiches de vocabulaire personnalisées**, créées et modifiées directement dans l'application ;
- des **quiz** (cartes à retourner ou saisie de la traduction) qui s'adaptent à votre niveau ;
- des **exemples de discussions** bilingues pour voir la langue en contexte.

## Langues

Interface et cours en français. Langues proposées dans l'interface pour l'apprentissage :
espagnol, anglais, allemand, chinois/mandarin, japonais et coréen (les cours sont rangés dans
`data/cours/fr_<langue>/`). Des données russes existent (`fr_ru`) mais ne sont pas encore
proposées dans le sélecteur de langues.

## Lancer le projet

Prérequis : **Godot 4.2** (le projet utilise le renderer *GL Compatibility*).

```bash
# avec l'éditeur Godot
godot --path .

# ou en headless pour vérifier que le projet se charge
godot --headless --path . --quit
```

La scène principale est `res://pages/menu_principal/MainMenu.tscn`.

## Structure

```
global/         Autoloads : Global (état + préférences), Lib (helpers), Tracking (progression)
pages/          Scènes et scripts de l'interface
  menu_principal/
    FichesCustom/     Création / édition / affichage des fiches
    Quiz/             Préparation, quiz cartes, quiz saisie, résultats
    Discussions/      Exemples de dialogues bilingues
    NotionsImportantes/ Navigation dans les cours
    Parametres/       Choix de la paire de langues
data/
  fiches/       Fiches de vocabulaire (JSON, schéma v2)
  cours/        Cours au format BBCode (un dossier par paire de langues)
  discussions/  Dialogues bilingues (JSON)
  prompt_cours.txt, prompt_discussion.txt   Prompts utilisés pour générer les cours
  language-codes.json                       Codes ISO des langues (vérification BBCode)
  verify_errors.py                          Vérificateur de balises BBCode
res/            Thèmes, polices, drapeaux, icônes
tools/          Scripts Python de maintenance des données
```

## Format des fiches (schéma v2)

```json
{
  "schema": 2,
  "id": "animaux",
  "name": { "fr": "Les animaux", "es": "Los animales" },
  "langs": ["fr", "es"],
  "elements": {
    "<uuid>": {
      "importance": { "default": 0.5, "es": 0.8 },
      "fr": ["mammifère"],
      "es": ["mamífero"]
    }
  }
}
```

- `id` : identifiant stable de la fiche (utilisé par le suivi de progression) ;
- `elements` : dictionnaire `id d'élément -> { importance, <langue>: [mots…] }` ;
- `importance` : nombre ou dictionnaire par langue, entre 0 et 1.

Les fiches utilisateur sont enregistrées dans `user://custom_fiches/`. Les anciennes fiches
(`elements` sous forme de tableau) sont converties à la volée par `Lib._normalize_fiche`.

## Suivi de progression

`global/Tracking.gd` enregistre chaque réponse dans `user://tracking/` :

- `history/<fiche>.jsonl` : historique append-only des réponses ;
- `state/<fiche>/<src>_<dst>.json` : état dérivé (score, nombre d'essais, dernières réponses) ;
- `config.json` : poids du score et paramètres de sélection des questions.

L'état peut être reconstruit à partir de l'historique (`rebuild_state`). La sélection des
questions est pondérée par l'importance de l'élément et par la connaissance estimée
(`alpha`, `beta`, `explore` dans `config.json`).

## Outils de données

```bash
# Migrer les fiches vers le schéma v2
python tools/migrate_fiches.py

# Calculer l'importance des mots à partir de leur fréquence (wordfreq)
pip install wordfreq
python tools/compute_importance.py --dry-run

# Vérifier les balises BBCode des cours générés
cd data && python verify_errors.py
```

## Crédits

- Police **Merriweather** : licence SIL Open Font License (voir `res/Merriweather/OFL.txt`).
- Les drapeaux de `res/Flags/` et les icônes de `res/icons/` proviennent de jeux d'icônes
  externes ; pensez à vérifier et créditer leurs licences avant toute redistribution.

## Licence

Licence du code à définir par l'auteur du projet.
