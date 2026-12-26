# Évaluation du niveau et score de difficulté lexicale

> Statut : spécification de conception — annotation terminée, première version du moteur d'évaluation et de l'intégration UI implémentée.
> Les mots sans score (`difficulty` absent) sont considérés comme `unknown` et exclus du pool d'évaluation.

## 1. Objectif

Permettre à l'utilisateur de connaître son niveau lexical estimé sur une échelle
de **0 à 100** pour la paire de langues en cours d'apprentissage, de suivre son
évolution dans le temps, et d'être guidé dans son apprentissage.

Principes :

- **100 % manuel** : chaque score de difficulté de base est attribué à la main,
  élément par élément, fiche par fiche. Aucun script ne doit calculer ni
  proposer un score de base automatiquement.
- Les scripts éventuels servent à **vérifier** la complétude, les bornes et les
  doublons, ou à générer des rapports de couverture.
- Une passe de lissage optionnelle, `tools/flatten_difficulty_levels.py`, peut
  déplacer chaque entrée de `-1`, `0` ou `+1` autour de son score manuel selon
  la complexité approximative de sa prononciation, afin d'éviter les pics sur
  les valeurs paires. Elle ne crée pas de score manquant et ne remplace pas
  l'annotation manuelle.
- L'évaluation mesure une **compétence lexicale** (reconnaissance et production
  de mots/expressions). Ce n'est pas une certification CEFR officielle et cela
  ne mesure pas directement la grammaire, l'oral ou la rédaction.
- Le **score de difficulté** appartient à l'**entrée multilingue** (l'élément de
  fiche), pas à une paire de langues : `rouge`, `red`, `rot`, `rojo`, `rosso`
  partagent le même score de difficulté, tout comme `aller` et `gehen`.
- Le **résultat d'évaluation** (niveau 0–100, historique) est enregistré pour la
  paire de langues en cours `src>dst` (par exemple `fr>de`).
- L'évaluation donne un score, peut valider automatiquement des fiches et
  marquer des mots comme maîtrisés, et peut servir de base à des paliers de
  progression.

## 2. Échelle de difficulté 0–100 et lecture CEFR

### 2.1 Définition du score d'un élément

Chaque élément d'une fiche — c'est-à-dire chaque **entrée / correspondance
multilingue** — reçoit, une fois annoté à la main, un entier unique
`difficulty` de **0 à 100 inclus**. En attendant l'annotation complète, un
élément sans champ `difficulty` a la difficulté spéciale `unknown`.

Ce score est partagé par toutes les traductions présentes dans l'entrée :
`rouge`, `red`, `rot`, `rojo`, `rosso` ont la même valeur de difficulté ;
`aller` et `gehen` ont la même valeur. Le score ne dépend donc ni de la paire
de langues affichée, ni du nombre de langues de la fiche.

Le score représente la difficulté pédagogique de l'entrée pour un apprenant.
Il ne représente pas la fréquence brute dans un corpus.

Le score est **indépendant du sens de la question** : un élément annoté `6`
vaut `6` en reconnaissance (`dst→src`) comme en production (`src→dst`). Une
éventuelle distinction reconnaissance/production pourra être ajoutée plus tard,
mais elle n'est pas prévue dans la première version.

### 2.2 Échelle non linéaire et correspondance CEFR indicative

L'échelle 0–100 n'est pas linéaire : les écarts de difficulté entre les mots
très faciles sont faibles, tandis que les mots rares, littéraires ou techniques
sont très espacés. Les bandes CEFR sont donc des **repères indicatifs** de
lecture, pas une conversion mathématique officielle :

| Score | Repère CEFR | Description |
| ---: | --- | --- |
| 0–3 | Pré-A1 / découverte | Mots de survie immédiate, formules très fréquentes, transparence maximale |
| 4–15 | A1 | Vocabulaire de base quotidien, verbes et noms très fréquents |
| 16–30 | A2 | Situations simples de la vie quotidienne, vocabulaire concret courant |
| 31–50 | B1 | Thèmes généraux, expressions courantes, premier vocabulaire abstrait |
| 51–69 | B2 | Vocabulaire étendu, thèmes spécialisés, nuances et registres |
| 70–84 | C1 | Vocabulaire avancé, rare ou littéraire, expressions idiomatiques complexes |
| 85–100 | C2 / expert | Mots très rares, techniques ou littéraires, maîtrise dépassant le locuteur natif moyen |

Important :

- Les largeurs des bandes ne sont pas égales et les frontières sont volontairement
  souples. Un mot à `15` ou `16` est à la frontière A1/A2.
- Un score de `50` ne signifie pas « moitié du chemin vers l'expert ».
- Le haut de l'échelle (`85–100`) correspond à des mots que même un locuteur
  natif cultivé peut ne pas connaître.
- Le score CEFR affiché à l'utilisateur doit être présenté comme un
  **niveau lexical estimé**, avec une mention claire que ce n'est pas un examen
  CEFR complet.

### 2.3 Exemples d'ancrage fournis par le projet

Ces exemples servent de points de calibration manuelle :

| Paire | Difficulté | Commentaire |
| --- | ---: | --- |
| Bonjour (Le matin) → Guten Morgen | 2 | Formule de survie |
| Être → Sein | 5 | Verbe fondamental |
| Chat → Katze | 6 | Nom concret très fréquent |
| Pouvoir → Können | 12 | Verbe modal fréquent |
| Hirondelle → Schwalbe | 70 | Nom moins fréquent, à l'entrée C1 |
| Rouge / Red / Rot / Rojo | identique | Une seule entrée multilingue = un seul score partagé |
| Anticonstitutionnellement | > 90 | Mot rare, très long et opaque |
| Subrepticement | > 90 | Adverbe rare et littéraire |
| Pétrichor | > 90 | Terme rare et spécialisé |

### 2.4 Rubrique d'annotation manuelle

Pour chaque élément, l'annotateur évalue la difficulté **du sens précis présenté
dans la fiche**, en tenant compte des facteurs suivants sans les additionner
mécaniquement :

1. **Fréquence et niveau CEFR typique** du mot ou de l'expression.
2. **Distance entre langue source et langue cible** :
   - cognat transparent ou mot international → plus facile ;
   - faux ami, orthographe ou prononciation très différente → plus difficile.
3. **Longueur et opacité morphologique** : mot long transparent = difficulté
   modérée ; mot long opaque ou irrégulier = difficulté plus haute.
4. **Concret / abstrait** : à fréquence égale, un objet concret est généralement
   plus accessible qu'une notion abstraite.
5. **Registre** : familier, courant, soutenu, littéraire, technique.
6. **Polysémie et contexte** : le score porte sur le couple de mots affiché.
   Deux sens d'un même mot peuvent avoir des scores différents.
7. **Orthographe, genre, pluriel irrégulier, expression figée** : difficulté
   supplémentaire si la forme cible doit être apprise séparément.

Règles de cohérence :

- Le score est **entier**, entre 0 et 100, et unique pour toute l'entrée
  multilingue.
- Une même correspondance présente dans plusieurs fiches (par exemple
  `rouge/red/rot` dans deux fiches différentes, ou `aller/gehen`) doit recevoir
  le **même score**. Les écarts éventuels sont signalés par le validateur pour
  correction manuelle ; ils ne sont jamais moyennés automatiquement.
- Les mots de plus de 90 sont réservés aux termes réellement exceptionnels.
- Ne pas chercher à répartir uniformément les scores : suivre la réalité
  pédagogique de chaque fiche.

## 3. Modèle de données des fiches

Le schéma de fiche reste `schema: 2`. Chaque élément peut porter un champ
`difficulty` : soit un **entier de 0 à 100**, soit `"unknown"`, soit le champ
absent (équivalent à `unknown`). Un score reste unique pour toute l'entrée,
indépendamment du nombre de langues de la fiche.

### 3.1 Fiche bilingue

```json
{
  "importance": {"default": 0.5},
  "difficulty": 6,
  "fr": ["Chat"],
  "de": ["Katze"]
}
```

Le score vaut pour les deux directions d'interrogation.

### 3.2 Fiche multilingue : un seul score par entrée

Même principe : une entrée multilingue ne porte qu'un seul entier `difficulty`,
partagé par toutes ses traductions.

Exemple pour une fiche `langs: ["fr", "de", "en", "es", "it"]` :

```json
{
  "importance": {"default": 0.5},
  "difficulty": 8,
  "fr": ["Rouge"],
  "de": ["Rot"],
  "en": ["Red"],
  "es": ["Rojo"],
  "it": ["Rosso"]
}
```

Autre exemple :

```json
{
  "importance": {"default": 0.5},
  "difficulty": 4,
  "fr": ["Aller"],
  "de": ["Gehen"],
  "en": ["To go"]
}
```

Il n'y a donc **pas** de dictionnaire `difficulty` par paire de langues, et il
n'est pas nécessaire de scinder les fiches multilingues pour pouvoir les
annoter. Une ligne = une entrée = un score.

### 3.3 Validateur (à implémenter lors de la phase technique)

Le validateur devra vérifier :

- `difficulty` absent ou `"unknown"` = entrée non annotée, acceptée pour
  compatibilité ;
- type **entier** `0..100` lorsqu'un score est présent, pour les fiches
  bilingues comme pour les fiches multilingues ;
- cohérence des doublons : deux fiches qui partagent une même correspondance
  multilingue ou un même couple de traductions normalisé doivent avoir le même
  score ; les conflits sont signalés pour arbitrage manuel sans moyenne
  automatique ;
- couverture complète des fiches livrées (objectif ; les manques sont des
  avertissements `unknown`, pas des erreurs de schéma).

Il ne doit **jamais** calculer ni inférer un score manquant. Une fiche non
annotée reste lisible par l'application mais est exclue du pool d'évaluation.

### 3.4 Périmètre de la première migration

- **Fiches à annoter à la main** : les fiches de leçons et les fiches
  thématiques bilingues / multilingues livrées dans `data/fiches/`. Chaque
  élément/entrée reçoit un seul entier, même si la fiche contient plusieurs
  langues.
- **Fiches de dictionnaire** (`dictionary_*.json`, environ 40 000 éléments) :
  exclues de la première migration et exclues du pool d'évaluation tant
  qu'elles ne sont pas annotées. Elles ne doivent pas être notées
  automatiquement.
- **Fiches personnalisées** : exclues du pool d'évaluation par défaut tant
  qu'elles n'ont pas de `difficulty` (ajout manuel optionnel plus tard).

## 4. Évaluation de niveau : session de 200 questions

### 4.1 Pool de questions

Pour la paire courante `src>dst` :

- prendre toutes les fiches disponibles contenant `src` et `dst` ;
- exclure les fiches sans annotation de difficulté complète ;
- exclure les fiches de dictionnaire et les discussions (dans la première
  version, l'évaluation porte sur les fiches de vocabulaire annotées) ;
- dédupliquer les couples de mots identiques entre fiches par un hash de la
  forme :
  `hash(src_lang + "|" + mot_src_normalisé + "|" + dst_lang + "|" + mot_dst_normalisé)`
  en utilisant la normalisation existante (`TextLib.traite_txt`) ;
- si deux occurrences du même couple ont des difficultés différentes, la
  session est bloquée pour cette paire et un message demande de corriger les
  annotations (pas de moyenne automatique). Une même entrée multilingue dans
  plusieurs fiches doit en effet porter le même score.

### 4.2 Tirage stratifié

- Taille cible : **200 questions** (`ASSESSMENT_QUESTION_COUNT = 200`).
- Répartir l'échelle en **10 bandes de 10 points** : `0–9`, `10–19`, …, `90–100`
  (la dernière bande inclut 100).
- Objectif : 20 questions par bande lorsqu'il y a assez de candidats.
- Si une bande manque de candidats, redistribuer les places restantes sur les
  autres bandes proportionnellement au nombre de candidats disponibles.
- Ne jamais tirer deux fois le même couple dédupliqué.
- Si le pool contient moins de 200 couples uniques : utiliser tous les couples
  disponibles et afficher le nombre réel de questions. Si le pool contient
  moins de **20** questions, l'évaluation est indisponible pour cette paire.
- Équilibre des directions : viser 50 % de reconnaissance (`dst→src`) et 50 %
  de production (`src→dst`), puis mélanger l'ordre des questions. En cas de
  pool limité, équilibrer au mieux.
- Mémoriser une graine aléatoire (`seed`) dans le résultat pour pouvoir
  reproduire une session en cas de besoin de débogage.

### 4.3 Déroulement d'une session

- L'évaluation utilise uniquement des questions à **saisie clavier** (pas de
  cartes auto-évaluées), avec le système de tolérance et de score partiel déjà
  utilisé par les quiz (`QuizLib.score_input_answer`).
- Chaque question vaut un score numérique `s_i` de `0` à `1` :
  `1` = réponse parfaite, valeur intermédiaire = réponse partielle,
  `0` = réponse fausse ou vide.
- Pas de répétition de question, pas d'indice de maîtrise pendant la session,
  pas de pénalité de confusion pendant l'évaluation.
- Une session peut être mise en pause et reprise : sauvegarder l'état de la
  session courante dans `user://assessment/session.json`. Une session
  abandonnée n'enregistre ni score ni validation.
- À la fin des 200 questions (ou du nombre effectif), enregistrer la session
  et afficher le résultat.

## 5. Calcul du score d'évaluation

Le score final n'est pas la moyenne des difficultés des questions. Il représente
une **capacité estimée `θ`** sur la même échelle 0–100.

### 5.1 Modèle probabiliste

On suppose qu'une personne de niveau `θ` a une probabilité de réussir une
question de difficulté `d` donnée par une courbe logistique :

```text
P(réussite | θ, d) = 1 / (1 + exp(-(θ - d) / W))
```

avec `W = 10` par défaut (largeur de transition).

Interprétation : à `θ = d`, la probabilité de réussite est de 50 %. Pour
`θ = d + 20`, elle est d'environ 88 % ; pour `θ = d - 20`, d'environ 12 %.

### 5.2 Estimation

À partir des `n` questions de la session `(d_i, s_i)` :

- maximiser la log-vraisemblance :
  `Σ [ s_i * log(P_i(θ)) + (1 - s_i) * log(1 - P_i(θ)) ]`
- rechercher `θ` sur une grille de `0` à `100` par pas de `0,25`, puis prendre
  la valeur maximale ; en cas d'égalité, prendre la valeur la plus proche de
  50 ;
- si toutes les réponses sont parfaites, le maximum est borné à `100` ; si
  toutes sont fausses, à `0` ;
- conserver `θ` en nombre flottant pour l'historique et afficher l'entier
  arrondi à l'utilisateur (`0` à `100`).

Une estimation d'incertitude indicative peut être calculée à partir de
l'information de Fisher :

```text
I(θ) = Σ P_i(θ) * (1 - P_i(θ)) / W²
erreur_standard ≈ 1 / sqrt(I(θ))
intervalle indicatif ≈ θ ± 1,96 * erreur_standard
```

L'interface peut afficher une mention comme « estimation ± X points » sans en
faire une garantie statistique.

### 5.3 Sous-scores

En complément du score global `θ`, enregistrer :

- le taux de réussite global (`answers` et `success_rate`) ;
- un sous-score de reconnaissance (`dst→src`) ;
- un sous-score de production (`src→dst`).

Le niveau CEFR affiché est déduit du score global `θ` avec la grille du
paragraphe 2.2. Les sous-scores servent au détail et au suivi, pas à bloquer.

## 6. Validation automatique des fiches et maîtrise des mots

À la fin d'une évaluation, calculer le seuil de maîtrise :

```text
T = clamp(floor(θ - MASTERY_MARGIN), 0, 100)
```

avec `MASTERY_MARGIN = 14` par défaut. Ce seuil correspond à une probabilité de
réussite estimée d'au moins ~80 % (avec `W = 10`,
`10 * ln(4) ≈ 13,86`).

Règles d'application, pour la paire `src>dst` :

1. **Mots maîtrisés** : tous les éléments annotés dont
   `difficulty <= T` reçoivent le statut « maîtrisé par évaluation ».
2. **Fiches validées automatiquement** : une fiche est automatiquement validée
   si elle possède au moins un élément utilisable pour la paire et que **tous**
   ses éléments annotés ont `difficulty <= T`.
3. **Pas de rétrogradation** : une évaluation ne retire jamais une maîtrise ou
   une validation déjà acquise par un quiz, une validation de fiche de leçon
   ou une évaluation précédente. Elle peut seulement ajouter des validations et
   des maîtrises.
4. **Fiches incomplètes** : une fiche dont l'annotation de difficulté est
   incomplète n'est jamais validée automatiquement.
5. Les sous-scores et le score `θ` peuvent baisser d'une évaluation à l'autre,
   mais les acquisitions de maîtrise restent acquises.

Les validations automatiques ne doivent pas créer de fausses réponses dans
l'historique des quiz : elles sont stockées comme **grants d'évaluation**
distincts (voir section 8).

## 7. Paliers et validation de fiches

En plus du score 0–100, l'application peut afficher six paliers CEFR :
`A1`, `A2`, `B1`, `B2`, `C1`, `C2`.

### 7.1 Niveau d'une fiche

Pour la paire courante, la difficulté d'une fiche est le maximum des
difficultés de ses éléments utilisables pour cette paire (la difficulté de
chaque élément est déjà globale à son entrée multilingue) :

```text
sheet_difficulty = max(difficulty des éléments de la fiche utilisables pour la paire)
```

La **bande d'une fiche** est la bande CEFR contenant `sheet_difficulty`
(selon la grille du 2.2). Une fiche contenant un mot C1 est donc classée C1,
même si elle contient aussi des mots A1.

### 7.2 Règle de validation d'un palier

Chaque bande `B` possède :

- `required_sheets(B)` : fiches disponibles pour la paire dont la bande vaut `B` ;
- `validated_sheets(B)` : fiches validées manuellement (quiz / validation de
  leçon / validation par évaluation) parmi `required_sheets(B)`.

Un palier `B` est considéré comme **validé** lorsque :

```text
si required_sheets(B) est vide : validé par défaut
sinon : validated_sheets(B) / required_sheets(B) >= GATE_SHEET_COVERAGE
```

avec `GATE_SHEET_COVERAGE = 0.80` par défaut (80 % des fiches de la bande).

Le passage au palier suivant est autorisé lorsque tous les paliers précédents
sont validés. L'évaluation peut remplir automatiquement une partie de cette
condition grâce aux validations automatiques de la section 6.

Important : les paliers sont un guide de progression et un éventuel verrouillage
d'accès ; le **score lexical 0–100 et le niveau CEFR estimé restent toujours
visibles**, même si un palier n'est pas encore validé. Une paire dont les fiches
ne sont pas encore toutes annotées ne doit pas être bloquée par ce système : le
verrouillage par palier est activé seulement quand la couverture d'annotation
de la paire est complète.

## 8. Stockage et intégration avec les statistiques

Fichiers proposés (lecture/écriture via un futur module `AssessmentLib`) :

- `user://assessment/history.jsonl` : une ligne par évaluation terminée :
  ```json
  {
    "schema": 1,
    "ts": 1760000000,
    "pair": "fr>de",
    "score": 57.4,
    "cefr": "B2",
    "questions": 200,
    "answers": 200,
    "success_rate": 0.64,
    "recall_score": 55.1,
    "recognition_score": 59.8,
    "mastery_threshold": 43,
    "seed": 123456789
  }
  ```
- `user://assessment/session.json` : session en cours (questions tirées,
  réponses déjà données, index courant, graine). Supprimé à la fin ou à
  l'abandon.
- `user://assessment/grants.json` : validations et maîtrises accordées par
  évaluation :
  ```json
  {
    "schema": 1,
    "pairs": {
      "fr>de": {
        "mastered_elements": {
          "sheet_id|element_id": {"difficulty": 12, "ts": 1760000000}
        },
        "validated_sheets": {
          "sheet_id": {"ts": 1760000000, "sheet_difficulty": 15}
        }
      }
    }
  }
  ```

Intégrations :

- les 200 réponses réelles d'une évaluation sont enregistrées dans
  l'historique de suivi avec `quiz: "assessment"` et participent aux
  statistiques de mots ;
- les grants de maîtrise/validation ne créent pas d'enregistrements de réponse
  synthétiques et n'augmentent pas le nombre de réponses, le temps d'étude ou
  les sessions ;
- le calcul de maîtrise d'une fiche et de la progression globale fusionne les
  grants avec les résultats de quiz existants ;
- lors du calcul ultérieur de déduplication globale du vocabulaire (hash), les
  grants devront être rattachés à la même clé de vocabulaire que les réponses
  de quiz pour ne pas compter deux fois le même mot.

## 9. Menu et parcours utilisateur

Nouvelle page/menu **« Évaluation »** (ou « Mon niveau »), accessible depuis le
menu principal.

La page affiche pour la paire courante :

- la jauge du score lexical 0–100 et le badge CEFR estimé ;
- la dernière évaluation (date, nombre de questions, taux de réussite) ;
- un bouton **Commencer l'évaluation** ou **Reprendre** si une session est en
  cours ;
- la liste des paliers A1 → C2 avec leur état : à venir, en cours, validé,
  avec le nombre de fiches validées sur le nombre requis ;
- un bouton **Voir l'historique** (courbe des scores d'évaluation) ;
- un texte d'information précisant que l'évaluation mesure le vocabulaire et
  n'est pas un examen CEFR officiel ;
- si la paire n'a pas assez de fiches annotées : message explicite
  (« Évaluation indisponible : fiches de cette paire pas encore annotées »)
  et bouton désactivé.

Écran de résultats :

- score 0–100, badge CEFR, taux de réussite, sous-scores reconnaissance /
  production ;
- nombre de mots marqués maîtrisés et nombre de fiches validées
  automatiquement ;
- liste des nouvelles fiches validées ;
- boutons **Retour**, **Voir ma progression**, **Refaire une évaluation**.

## 10. Plan d'implémentation futur

1. **Spécification** : ce document.
2. **Validation du schéma** : ajouter le champ `difficulty` au modèle, les
   fonctions de lecture et les tests de validation ; conserver la
   compatibilité avec les fiches sans difficulté.
3. **Annotation manuelle** : annoter les fiches existantes pack par pack,
   priorité aux paires actives (`fr→de`, `fr→it`, etc.). Chaque élément reçoit
   un seul entier, y compris dans les fiches multilingues ; réutiliser le même
   score lorsqu'une même entrée/correspondance réapparaît dans une autre fiche.
   Mettre à jour un inventaire de couverture.
4. **Moteur d'évaluation** : tirage stratifié, déduplication par hash, calcul
   logistique, stockage de session et d'historique.
5. **Validation automatique et grants** : seuil `T`, maîtrise des mots,
   validation des fiches, fusion avec `Tracking`/`MasteryLib`.
6. **Interface** : page d'évaluation, historique, écran de résultats.
7. **Paliers** : calcul des bandes de fiches et verrouillage optionnel après
   annotation complète d'une paire.
8. **Intégration statistiques et déduplication globale** : rattacher les
   évaluations et les grants à la clé de vocabulaire commune.

Tests attendus lors de l'implémentation :

- schéma de difficulté (entier 0..100 sur chaque élément, y compris
  multilingue, cohérence des doublons, valeurs manquantes) ;
- tirage déterministe avec une graine, équilibre des directions, absence de
  doublons ;
- calcul logistique : extrêmes 0/100, réponses parfaites, réponses partielles,
  mélange de difficultés ;
- correspondance CEFR aux frontières ;
- seuil de maîtrise, validation automatique des fiches complètes uniquement,
  absence de rétrogradation ;
- paliers avec et sans fiches, couverture 80 % ;
- absence de faux enregistrements de réponses dans les statistiques ;
- conservation de la compatibilité des fiches sans champ `difficulty`.

## 11. Décisions par défaut à confirmer avant implémentation

Ces valeurs sont centralisées pour être ajustables facilement :

- largeur logistique `W = 10` ;
- seuil de maîtrise `MASTERY_MARGIN = 14` (soit ~80 % de réussite estimée) ;
- nombre de questions `200` et minimum `20` ;
- couverture de palier `GATE_SHEET_COVERAGE = 80 %` ;
- frontières CEFR proposées : `0–3 / 4–15 / 16–30 / 31–50 / 51–69 / 70–84 / 85–100` ;
- évaluation uniquement sur les fiches annotées, hors dictionnaires et
  discussions dans la première version.


## 11. Décisions d'implémentation (première version)

Cette section fixe les choix effectivement retenus pour la première mise en
œuvre. Elle complète les sections précédentes, qui gardent les pistes à plus
long terme.

### 11.1 Niveau utilisateur par paire

- Le niveau utilisateur est stocké par paire directionnelle `src>dst` dans
  `user://assessment/profile.json`.
- Une paire sans évaluation a le niveau spécial `unknown` (`-1` en interne).
  Tant que ce niveau est inconnu, tous les comportements existants restent
  inchangés : pas de pondération par difficulté, pas de maîtrise automatique.
- Le score utilisateur est une valeur continue `score` de 0 à 100 (stockée
  avec une précision décimale, ainsi que `theta`). Le niveau CEFR affiché est
  dérivé de l'entier arrondi `round(score)`, avec la correspondance de la
  section 2.2 (`Pre-A1`, `A1`, `A2`, `B1`, `B2`, `C1`, `C2`).
- Les grants automatiques de mots et leçons utilisent le seuil conservateur
  `floor(score)`.
- Chaque évaluation terminée est ajoutée à `user://assessment/history.jsonl`.
- Chaque fin de quiz (quiz normal, validation de fiche de leçon ou évaluation
  de niveau) ajoute un instantané du score courant dans
  `user://assessment/level_history.jsonl` (champs `score` continu, `level`
  arrondi, `previous_score`, `delta`).
- À la fin d'un quiz normal ou d'une validation de leçon, le score est estimé
  à partir des réponses de ce quiz (modèle logistique), puis rapproché du score
  courant avec un pas réduit qui tient compte :
  - du nombre approximatif de mots annotés disponibles pour la paire (servant
    de force de prior, bornée entre 30 et 120) ;
  - de la variation de connaissance des mots vus pendant le quiz : le poids
    d'une question augmente avec `abs(score_après - score_avant)` pour ce mot,
    de sorte que réviser des mots déjà maîtrisés déplace moins le score que
    découvrir/perdre des mots.
  Le delta d'un quiz normal est désormais plafonné à ±0,5 point et devient
  proportionnel au nombre de questions (`±0,02` par question, donc ±0,1 pour
  5 questions, ±0,2 pour 10 questions et ±0,4 pour 20 questions). Si le score
  était inconnu, il est initialisé à l'estimation (elle aussi soumise au
  plafond A1 ci-dessous).
- **Mise à jour selon la maîtrise par groupe de difficulté** : au lieu
  d'un plafond dur, on calcule un `mastery_supported_score` continu à partir
  des groupes de difficulté (`A1 ou moins` 0–15, `A2` 16–30, `B1` 31–50,
  `B2` 51–69, `C1` 70–84, `C2` 85–100). Pour chaque groupe, la maîtrise d'un
  élément utilise la moyenne de ses directions pratiquées, comparée au seuil
  vert de maîtrise. Un groupe est franchi à **75 %** de vocabulaire maîtrisé ;
  en dessous, le score supporté interpole linéairement à l'intérieur du groupe
  (`ratio / 0.75`). La cible de mise à jour est
  `min(estimation_du_quiz, mastery_supported_score)`, et le score glisse
  doucement vers cette cible avec le delta réduit/proportionnel au nombre de
  questions. Il n'y a donc pas de coupure brutale : le score peut approcher,
  dépasser temporairement ou redescendre progressivement, et les quiz restent
  toujours possibles. Les mots/leçons accordés par une évaluation de niveau
  comptent dans la maîtrise. Une évaluation de niveau remplace directement le
  score par `min(estimation_complète, mastery_supported_score)`.

### 11.2 Session d'évaluation

- Le bouton principal « Level assessment » prépare une session puis ouvre le
  quiz de saisie existant (`Quiz_ecrire.tscn`). Le quiz est marqué par le
  drapeau global `Global.quiz_is_level_assessment`.
- Le pool exclut les dictionnaires et les discussions ; il utilise les fiches
  annotées disponibles pour la paire, dédupliquées par correspondance
  normalisée. Les éléments sans difficulté entière sont ignorés.
- La cible est de 200 questions, avec un minimum de 20 questions pour rendre
  l'évaluation disponible. Si le pool est plus petit, toutes les questions
  disponibles sont utilisées.
- Les questions sont réparties par bandes de difficulté `0–9`, `10–19`, …,
  `90–100`, en tournant sur les bandes non vides, puis mélangées avec une
  graine conservée dans le résultat.
- Les directions sont équilibrées en alternance production (`src→dst`) et
  reconnaissance (`dst→src`), puis mélangées avec les questions.
- Les réponses sont enregistrées dans l'historique de suivi avec le type
  `assessment`. Les pénalités de confusion ne sont pas appliquées pendant
  l'évaluation.
- À la fin, `AssessmentLib.analyze_score_level()` est appelé uniquement si
  `Global.quiz_is_level_assessment` est actif. Le score `theta` est estimé par
  maximum de vraisemblance logistique sur une grille de 0 à 100 par pas de
  0,25 (`W = 10`).

### 11.3 Maîtrise automatique mots et leçons

- Le seuil de maîtrise appliqué est directement le nouveau **niveau
  utilisateur** (et non `theta - marge`) : un mot annoté est éligible si
  `difficulty <= level`.
- Seuls les mots dont le score utilisateur est inconnu (`tries == 0`) sont
  modifiés. Un mot déjà travaillé n'est jamais écrasé ni rétrogradé.
- Les mots reçoivent un score de connaissance de `1.0` (le maximum actuel de
  l'échelle interne 0–1), `tries = 1` et le marqueur
  `assessment_grant = true`. Aucune réponse synthétique n'est ajoutée à
  l'historique des quiz.
- Les éléments dont la difficulté est absente ou `unknown` ne sont jamais
  touchés.
- Une leçon est éligible si sa difficulté de curriculum est connue et
  `<= level`. Elle est alors marquée `assessment_mastered` dans
  `CourseProgress` et `MasteryLib` la considère comme maîtrisée
  (`score = 1.0`, `coverage = 1.0`) sans créer de fausses réponses
  d'exercice, même si la leçon avait déjà des données partielles : une
  évaluation de niveau doit pouvoir lever les plafonds des leçons inférieures
  au niveau estimé.
- Si la leçon n'a pas de difficulté de curriculum exploitable, la difficulté
  maximale de sa fiche est utilisée en repli ; une fiche avec difficulté
  inconnue empêche alors la validation automatique de la leçon.

### 11.4 Sélection des quiz normaux

- Quand le score utilisateur de la paire est connu, `QuizLib.get_quiz_weight`
  multiplie le poids existant par une gaussienne centrée sur ce score continu :
  `exp(-0.5 * ((difficulty - score) / sigma)^2)` avec `sigma = 12`.
- Les éléments sans difficulté connue gardent leur poids normal.
- Quand le niveau utilisateur est `unknown`, aucun facteur n'est appliqué : le
  comportement actuel est strictement conservé.

### 11.5 Interface et périmètre restant

- L'écran principal affiche sous la sélection de langue une ligne avec le
  niveau courant de la paire et un bouton « Level assessment ».
- L'écran de résultats du quiz affiche le niveau estimé et le rappel des
  mises à jour de maîtrise lorsqu'il s'agit d'une évaluation de niveau.
- Pendant un quiz (saisie ou cartes), le score de difficulté estimé de la
  question courante est affiché au-dessus de la question (`Question difficulty:
  N` ou `unknown` si la difficulté est absente).
- À la fin de chaque quiz, l'écran de résultats affiche le score courant et,
  lorsqu'il a changé, l'ancien score, le nouveau et le delta décimal
  (`score → score (+/-N.N)`). Les quiz normaux peuvent donc faire légèrement
  varier le score ; s'il n'y a pas eu de variation visible, l'écran indique
  `unchanged`.
- La page Statistiques contient un nouveau graphe « Difficulty level over
  time » alimenté par `level_history.jsonl` (échelle 0–100). Il respecte les
  filtres de paire et de période de la page ; les points sans niveau connu ne
  sont pas dessinés.
- Sont encore reportés pour des itérations ultérieures : la pause/reprise de
  session via `user://assessment/session.json`, les paliers CEFR et le
  verrouillage de parcours, la validation automatique détaillée des fiches
  sous forme de grants séparés, ainsi que l'affichage d'un historique complet
  des évaluations.


## 12. Difficulté des leçons, plafonds et suggestions

### 12.1 Score de difficulté des leçons

Chaque leçon des curriculums (`data/curriculum/*.json`) possède un champ
`difficulty` : soit un entier de 0 à 100, soit `"unknown"` (ou absent) lorsque
le contenu ne permet pas une estimation fiable. Les leçons `"unknown"` sont
ignorées pour les plafonds, les suggestions et les listes de progression.
Les scores sont progressifs à l'intérieur de deux branches :

- **Branche vocabulaire / communication / débutant** : les leçons sont
  ordonnées de 4 à 50 (A1 → B1), afin que le parcours de vocabulaire reste
  accessible et progresse régulièrement.
- **Branche optionnelle / avancée** : grammaire, conjugaison, prononciation
  avancée, culture, expressions idiomatiques, proverbes, registres, faux amis
  et vocabulaire spécialisé sont notés de 31 à 85 (B1 → C1). L'objectif est
  qu'un apprenant centré sur le vocabulaire ne soit pas bloqué par la
  conjugaison ou la grammaire avancée aux premiers niveaux.

Les scores peuvent être égaux ; ils restent des entiers 0–100.

### 12.2 Plafond dur de progression

- Le score brut de l'utilisateur reste le score continu calculé par les quiz
  et les évaluations.
- Seules les leçons **qui n'ont jamais été maîtrisées** imposent un plafond
  égal à leur difficulté. Une leçon maîtrisée au moins une fois reste
  définitivement hors du plafond, même si sa maîtrise courante redescend
  ensuite sous le seuil.
- Le drapeau persistant `ever_mastered` est stocké dans l'état `CourseProgress`
  de la leçon. Il est posé dès qu'une leçon est maîtrisée par ses composantes
  ou par un grant d'évaluation de niveau, et n'est jamais retiré lors d'une
  perte de maîtrise.
- Le score effectif de progression vaut :
  `effective_score = min(score_utilisateur, difficulté de la leçon jamais maîtrisée la plus basse)`.
- La leçon bloquante est la leçon jamais maîtrisée de plus faible difficulté
  (à égalité, la première dans l'ordre du curriculum).
- Quand le score brut atteint ou dépasse ce plafond, la progression est
  signalée comme plafonnée :
  - sur le menu principal, un message indique la leçon bloquante et sa
    difficulté ;
  - dans la roadmap, la leçon bloquante porte la mention « Progression cap » ;
  - à la fin d'un quiz, l'écran de résultats affiche la leçon bloquante ;
  - sur la préparation de quiz, un avertissement non bloquant indique que le
    score de difficulté n'augmentera plus au-delà de ce plafond.
- Le plafond de leçon ne bloque jamais le lancement, la reprise ou la
  répétition d'un quiz normal : l'utilisateur peut continuer à s'entraîner et
  les réponses mettent bien à jour la connaissance des mots et des fiches. Le
  score de difficulté reste simplement limité par la leçon non maîtrisée.
- Une évaluation de niveau peut toujours être lancée ; elle peut accorder la
  maîtrise de leçons via ses grants et ainsi lever un plafond.
- Les leçons maîtrisées via évaluation de niveau affichent un état dédié
  (« Mastered by level assessment ») au lieu de mélanger ce grant avec les
  scores courants des exercices et du quiz.

### 12.3 Suggestion de leçon à la fin d'un quiz

À la fin d'un quiz, si la progression n'est pas plafonnée, on cherche parmi les
leçons non maîtrisées celle dont la difficulté est la plus proche du score
effectif, avec une distance maximale de 8 points. Si elle existe, l'écran de
résultats affiche son titre, sa difficulté et un bouton « Go to lesson » qui
ouvre directement la leçon dans la page Cours. Un quiz normal peut donc
suggérer naturellement la prochaine leçon proche du niveau courant.


### 12.4 Maîtrise à deux composantes

La maîtrise courante d'une leçon combine deux composantes indépendantes :

- **Exercices** : score de `CourseProgress.get_lesson_mastery` pour les
  exercices de la leçon ;
- **Quiz d'évaluation de la leçon** : score de la fiche associée via
  `MasteryLib.get_sheet_mastery`.

Règles :

- si la leçon possède les deux composantes, le score global de la leçon est
  le **minimum** des deux scores ; la leçon n'est maîtrisée que si les deux
  composantes ont des données et atteignent le seuil vert (80 % par défaut) ;
- si une seule composante existe (pas de fiche ou pas d'exercices), elle seule
  détermine le score et la maîtrise ;
- la couverture globale reste le rapport `éléments tentés / éléments totaux`
  sur les deux composantes ;
- un grant d'évaluation de niveau reste prioritaire et affiche un état
  spécifique.

L'interface de la page leçon montre les scores des deux composantes directement
dans les boutons (`Practice (%)` et `Lesson quiz (%)`), avec une coche `✓`
lorsque la composante atteint le seuil. Le statut et l'infobulle expliquent que
les deux composantes doivent atteindre le seuil pour valider la leçon.
