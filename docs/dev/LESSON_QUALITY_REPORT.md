# NaLang — Rapport qualité des leçons

Analyse automatique de **571 leçons** réparties sur **9 paires de langues**.

## Méthode

Le score qualité est une heuristique sur 100 points calculée à partir du contenu réel des fichiers `data/cours`, `data/fiches` et `data/exercices` :

- **Explication / pédagogie (50 pts)** : prose explicative hors blocs de code, hors titres et hors résumé final, nombre de phrases explicatives.
- **Contenu et exemples (20 pts)** : volume total du cours, nombre d'exemples bilingues ou de traductions, nombre de sections.
- **Fiche de vocabulaire (10 pts)** : présence d'une fiche et alignement entre les entrées de la fiche et le contenu du cours (les articles en tête sont ignorés).
- **Exercices (10 pts)** : nombre d'exercices, diversité des types, présence d'explications, validité des réponses.
- **Présentation (10 pts)** : introduction, résumé final, absence de défauts bloquants.

Des plafonds volontaires signalent les leçons sans véritable explication : **< 20 mots de prose → note F maximum**, **< 50 mots → D maximum**. La colonne `priorite` combine le manque de qualité et la taille de la leçon (`(100 - score) × (mots du cours + 10 × entrées de fiche) / 1000`) pour prioriser les corrections.

### Barème

| Note | Score | Interprétation |
|---|---:|---|
| A | 85–100 | Très bonne qualité, probablement à conserver telle quelle |
| B | 70–84 | Bonne leçon, améliorations mineures |
| C | 55–69 | Leçon moyenne, à enrichir |
| D | 45–54 | Leçon faible, explication ou exemples insuffisants |
| F | < 45 | Leçon très faible / générée sans explication réelle, à refaire en priorité |

## Vue d'ensemble

- Score moyen : **83.3/100**
- Répartition des notes : **A**: 401 · **B**: 32 · **C**: 12 · **D**: 67 · **F**: 59

| Paire | Leçons | Score moyen | A | B | C | D | F | Mots cours moy. | Prose moy. | Fiche moy. | Align. fiche |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| de_fr | 42 | 53.4 | 0 | 9 | 3 | 22 | 8 | 225.5 | 39.0 | 15.5 | 0.95 |
| en_fr | 80 | 93.0 | 80 | 0 | 0 | 0 | 0 | 376.6 | 289.6 | 35.8 | 1.00 |
| fr_cn | 67 | 93.4 | 61 | 0 | 0 | 3 | 3 | 486.7 | 307.3 | 11.8 | 0.94 |
| fr_de | 68 | 98.5 | 68 | 0 | 0 | 0 | 0 | 449.6 | 272.5 | 24.7 | 0.98 |
| fr_en | 55 | 92.5 | 49 | 0 | 1 | 4 | 1 | 448.4 | 283.4 | 12.0 | 0.90 |
| fr_es | 46 | 85.0 | 24 | 15 | 3 | 4 | 0 | 362.9 | 254.2 | 15.7 | 0.61 |
| fr_it | 85 | 48.3 | 3 | 8 | 5 | 26 | 43 | 203.9 | 26.6 | 20.8 | 0.99 |
| fr_jp | 69 | 93.2 | 63 | 0 | 0 | 4 | 2 | 389.9 | 253.7 | 12.0 | 0.90 |
| fr_kr | 59 | 91.8 | 53 | 0 | 0 | 4 | 2 | 375.4 | 242.0 | 12.0 | 0.72 |

## Top 50 des leçons à corriger en priorité

Trié par `priorite` (gravité × volume). Les leçons déjà correctes sont volontairement absentes de cette liste.

| Rang | Paire | Leçon | Mots cours | Fiche | Prose | Score | Note | Priorité | Problèmes |
|---:|---|---|---:|---:|---:|---:|---|---:|---|
| 1 | fr_it | Médias, technologie et environnement (`l_it_medias_environnement`) | 200 | 39 | 0 | 38.0 | F | 36.6 | aucune explication réelle, pas d'introduction |
| 2 | fr_it | La cuisine et les recettes (`l_it_cuisine_recettes`) | 207 | 36 | 0 | 38.0 | F | 35.2 | aucune explication réelle, pas d'introduction |
| 3 | fr_it | Art, musique et cinéma (`l_it_art_musique_cinema`) | 211 | 35 | 0 | 38.0 | F | 34.8 | aucune explication réelle, pas d'introduction |
| 4 | fr_it | Hôtel et voyage (`l_it_hotel_voyage`) | 216 | 34 | 0 | 38.0 | F | 34.5 | aucune explication réelle, pas d'introduction |
| 5 | fr_it | L'Italie contemporaine (`l_it_italie_contemporaine`) | 213 | 34 | 0 | 38.0 | F | 34.3 | aucune explication réelle, pas d'introduction |
| 6 | fr_it | Ville, itinéraires et tourisme (`l_it_ville_tourisme`) | 194 | 34 | 0 | 38.0 | F | 33.1 | aucune explication réelle, pas d'introduction |
| 7 | fr_it | Fêtes et calendrier culturel (`l_it_fetes_calendrier`) | 225 | 29 | 0 | 38.0 | F | 31.9 | aucune explication réelle, pas d'introduction |
| 8 | fr_it | Le subjonctif présent (congiuntivo presente) (`l_it_subjonctif_present`) | 431 | 18 | 30 | 48.0 | D | 31.8 | explication très maigre |
| 9 | fr_it | La maison et le logement (`l_it_maison_logement`) | 189 | 32 | 0 | 38.0 | F | 31.6 | aucune explication réelle, pas d'introduction |
| 10 | fr_it | Vêtements et couleurs (`l_it_vetements_couleurs`) | 181 | 32 | 0 | 38.0 | F | 31.1 | aucune explication réelle, pas d'introduction |
| 11 | fr_it | Cuisine et traditions régionales (`l_it_cuisine_traditions`) | 208 | 29 | 0 | 38.0 | F | 30.9 | aucune explication réelle, pas d'introduction |
| 12 | fr_it | Le travail et les études (`l_it_travail_etudes`) | 204 | 28 | 0 | 38.0 | F | 30.0 | aucune explication réelle, pas d'introduction |
| 13 | fr_it | Émotions et caractère (`l_it_emotions_caractere`) | 158 | 32 | 0 | 38.0 | F | 29.6 | aucune explication réelle, pas d'introduction, cours très court |
| 14 | fr_it | La santé et le corps (`l_it_sante_corps`) | 209 | 26 | 0 | 38.0 | F | 29.1 | aucune explication réelle, pas d'introduction |
| 15 | de_fr | Wichtige unregelmäßige Verben im Präsens (`l_fr_verbes_irreguliers`) | 276 | 18 | 14 | 38.0 | F | 28.3 | aucune explication réelle |
| 16 | fr_it | Études supérieures et formalités administratives (`l_it_etudes_formalites`) | 202 | 25 | 0 | 38.0 | F | 28.0 | aucune explication réelle, pas d'introduction |
| 17 | fr_it | Les régions italiennes (`l_it_regions_italiennes`) | 189 | 26 | 14 | 38.0 | F | 27.8 | aucune explication réelle |
| 18 | de_fr | Subjonctif présent – Wünsche, Gefühle, Zweifel (`l_fr_subjonctif_present`) | 343 | 19 | 42 | 48.0 | D | 27.7 | explication très maigre |
| 19 | fr_it | Le subjonctif imparfait (congiuntivo imperfetto) (`l_it_subjonctif_imparfait`) | 337 | 19 | 21 | 48.0 | D | 27.4 | explication très maigre |
| 20 | de_fr | Pronomen und Grundverben (`l_de_debutant_pronoms_verbes`) | 200 | 23 | 18 | 38.0 | F | 26.7 | aucune explication réelle |
| 21 | fr_it | Culture et géographie de l'Italie (`l_it_culture_geographie`) | 161 | 27 | 0 | 38.0 | F | 26.7 | aucune explication réelle, pas d'introduction, cours très court |
| 22 | de_fr | Uhrzeit und Datum (`l_fr_heure_date`) | 239 | 19 | 15 | 38.0 | F | 26.6 | aucune explication réelle |
| 23 | fr_it | Prépositions et articles contractés (`l_it_prepositions`) | 222 | 19 | 14 | 38.0 | F | 25.5 | aucune explication réelle |
| 24 | fr_it | Les verbes irréguliers fréquents (`l_it_verbes_irreguliers`) | 203 | 20 | 16 | 38.0 | F | 25.0 | aucune explication réelle |
| 25 | de_fr | Zahlen und Alter (`l_de_debutant_nombres`) | 206 | 27 | 26 | 48.0 | D | 24.8 | explication très maigre |
| 26 | fr_it | Pronoms et verbes essentiels (`l_it_debutant_pronoms_verbes`) | 241 | 23 | 42 | 48.0 | D | 24.5 | explication très maigre |
| 27 | fr_it | Les animaux (`l_it_animaux`) | 144 | 25 | 0 | 38.0 | F | 24.4 | aucune explication réelle, pas d'introduction, cours très court |
| 28 | de_fr | Wetter und Jahreszeiten (`l_fr_meteo`) | 207 | 18 | 18 | 38.0 | F | 24.0 | aucune explication réelle |
| 29 | fr_it | Le futur simple (futuro semplice) (`l_it_futur_simple`) | 238 | 22 | 37 | 48.0 | D | 23.8 | explication très maigre |
| 30 | fr_it | Révision — grammaire avancée 2 et vocabulaire (`l_it_revision_avance`) | 172 | 21 | 0 | 38.0 | F | 23.7 | aucune explication réelle, pas d'introduction, cours très court |
| 31 | fr_it | Les verbes et leurs prépositions (`l_it_verbes_prepositions`) | 218 | 16 | 18 | 38.0 | F | 23.4 | aucune explication réelle |
| 32 | fr_it | Prépositions de temps et de lieu (`l_it_prepositions_avancees`) | 192 | 18 | 0 | 38.0 | F | 23.1 | aucune explication réelle, pas d'introduction |
| 33 | fr_it | Nombres ordinaux et expressions de quantité (`l_it_ordinaux_quantites`) | 140 | 23 | 0 | 38.0 | F | 22.9 | aucune explication réelle, pas d'introduction, cours très court |
| 34 | de_fr | Reflexive Verben (`l_fr_reflechis`) | 270 | 17 | 32 | 48.0 | D | 22.9 | explication très maigre |
| 35 | de_fr | Freizeit und Hobbys (`l_fr_loisirs`) | 186 | 18 | 18 | 38.0 | F | 22.7 | aucune explication réelle |
| 36 | de_fr | Im Restaurant (`l_fr_restaurant`) | 191 | 17 | 18 | 38.0 | F | 22.4 | aucune explication réelle |
| 37 | fr_it | L'heure et la date (`l_it_heure_date`) | 172 | 19 | 0 | 38.0 | F | 22.4 | aucune explication réelle, pas d'introduction, cours très court |
| 38 | de_fr | Subjonctif passé – die vollendete subjektive Vergangenheit (`l_fr_subjonctif_passe`) | 288 | 14 | 32 | 48.0 | D | 22.3 | explication très maigre |
| 39 | de_fr | Futur antérieur – die vollendete Zukunft (`l_fr_futur_anterieur`) | 277 | 14 | 47 | 48.0 | D | 21.7 | explication très maigre |
| 40 | fr_it | Au restaurant (`l_it_restaurant`) | 166 | 18 | 0 | 38.0 | F | 21.5 | aucune explication réelle, pas d'introduction, cours très court |
| 41 | de_fr | Einkaufen und Preise (`l_fr_achats`) | 185 | 16 | 18 | 38.0 | F | 21.4 | aucune explication réelle |
| 42 | fr_it | Les connecteurs logiques (`l_it_connecteurs`) | 165 | 18 | 10 | 38.0 | F | 21.4 | aucune explication réelle, cours très court |
| 43 | fr_it | Le discours indirect (discorso indiretto) (`l_it_discours_indirect`) | 279 | 13 | 21 | 48.0 | D | 21.3 | explication très maigre |
| 44 | fr_it | Infinitif passé et gérondif composé (`l_it_infinitif_gerondif_composes`) | 182 | 16 | 14 | 38.0 | F | 21.2 | aucune explication réelle, pas d'introduction |
| 45 | fr_it | Ordre des pronoms avec impératif et infinitif (`l_it_pronoms_imperatif_infinitif`) | 160 | 18 | 19 | 38.0 | F | 21.1 | aucune explication réelle, pas d'introduction, cours très court |
| 46 | de_fr | Unterwegs und Verkehr (`l_fr_transports`) | 226 | 18 | 20 | 48.0 | D | 21.1 | explication très maigre |
| 47 | fr_es | Pronoms et verbes essentiels (`l_es_debutant_pronoms_verbes`) | 235 | 17 | 29 | 48.0 | D | 21.1 | explication très maigre |
| 48 | de_fr | Conditionnel passé – die vollendete Möglichkeitsform (`l_fr_conditionnel_passe`) | 263 | 14 | 30 | 48.0 | D | 21.0 | explication très maigre |
| 49 | fr_it | Les verbes pronominaux (`l_it_verbes_reflechis`) | 244 | 16 | 41 | 48.0 | D | 21.0 | explication très maigre |
| 50 | fr_it | Les achats (`l_it_achats`) | 155 | 18 | 0 | 38.0 | F | 20.8 | aucune explication réelle, pas d'introduction, cours très court |

## Top 30 des leçons les plus longues (tri par nombre de mots du cours)

| Rang | Paire | Leçon | Mots cours | Prose | Fiche | Score | Note |
|---:|---|---|---:|---:|---:|---:|---|
| 1 | fr_cn | Calendrier Chinois (`l_cn_culture_calendrier_chinois`) | 1088 | 868 | 12 | 99.0 | A |
| 2 | fr_es | Les adjectifs espagnols (`l_es_adjectifs`) | 790 | 541 | 19 | 99.0 | A |
| 3 | fr_cn | Fetes Traditionnelles (`l_cn_culture_fetes_traditionnelles`) | 763 | 503 | 9 | 96.9 | A |
| 4 | fr_cn | Histoire de la Langue (`l_cn_culture_histoire_de_la_langue`) | 729 | 598 | 12 | 99.0 | A |
| 5 | fr_cn | HSK6 (`l_cn_caracteres_niveaux_hsk6`) | 716 | 452 | 12 | 99.0 | A |
| 6 | fr_en | Les sons consonantiques (`l_en_sons_consonantiques`) | 712 | 525 | 10 | 99.0 | A |
| 7 | fr_cn | Proverbes (`l_cn_expressions_idiomatiques_proverbes`) | 703 | 476 | 9 | 99.0 | A |
| 8 | fr_cn | Radicaux Communs (`l_cn_caracteres_bases_radicaux_communs`) | 701 | 394 | 13 | 99.0 | A |
| 9 | fr_cn | Chengyu (`l_cn_expressions_idiomatiques_chengyu`) | 663 | 570 | 12 | 96.0 | A |
| 10 | fr_de | Verbes de modalité (`l_verbes_modalite`) | 663 | 342 | 52 | 100.0 | A |
| 11 | fr_en | Les questions (`l_en_questions`) | 652 | 319 | 15 | 99.0 | A |
| 12 | fr_cn | etiquette (`l_cn_culture_etiquette`) | 648 | 465 | 12 | 99.0 | A |
| 13 | fr_es | Por vs Para (`l_es_por_para`) | 643 | 384 | 25 | 99.0 | A |
| 14 | fr_cn | Expressions Courantes (`l_cn_expressions_idiomatiques_expressions_courantes`) | 641 | 513 | 10 | 99.0 | A |
| 15 | fr_es | Les sons spécifiques de l'espagnol (`l_es_sons_specifiques`) | 631 | 511 | 16 | 99.0 | A |
| 16 | fr_es | La construction de la phrase (`l_es_construction_phrase`) | 620 | 492 | 8 | 93.9 | A |
| 17 | fr_en | Le présent simple (`l_en_present_simple`) | 617 | 298 | 8 | 99.0 | A |
| 18 | fr_cn | HSK5 (`l_cn_caracteres_niveaux_hsk5`) | 616 | 417 | 14 | 99.0 | A |
| 19 | fr_es | L'accentuation espagnole (`l_es_accentuation`) | 616 | 415 | 16 | 99.0 | A |
| 20 | fr_de | Déclinaisons des adjectifs (`l_adjectifs_declinaisons`) | 613 | 284 | 35 | 100.0 | A |
| 21 | fr_de | Déclinaisons des noms (`l_declinaisons_noms`) | 607 | 347 | 36 | 97.0 | A |
| 22 | fr_jp | Phrases Conditionnelles (`l_jp_grammaire_structures_avancees_phrases_conditionnelles`) | 605 | 458 | 12 | 99.0 | A |
| 23 | fr_kr | Les fêtes traditionnelles (`l_kr_culture_fetes`) | 605 | 325 | 12 | 99.0 | A |
| 24 | fr_cn | Comparaisons (`l_cn_grammaire_structures_avancees_comparaisons`) | 600 | 177 | 12 | 99.0 | A |
| 25 | fr_cn | Passe (`l_cn_verbes_et_temps_expressions_temporelles_passe`) | 600 | 412 | 12 | 99.0 | A |
| 26 | fr_en | La négation (`l_en_negation`) | 594 | 225 | 10 | 98.2 | A |
| 27 | fr_es | Les verbes espagnols (`l_es_verbes`) | 594 | 235 | 16 | 99.0 | A |
| 28 | fr_jp | Verbes (`l_jp_parties_du_discours_verbes`) | 591 | 484 | 12 | 99.0 | A |
| 29 | fr_es | Les conjonctions (`l_es_conjonctions`) | 590 | 461 | 16 | 99.0 | A |
| 30 | fr_cn | Permission Ke Yi (`l_cn_verbes_et_temps_modalites_permission_ke_yi`) | 589 | 312 | 12 | 99.0 | A |

## Top 30 des fiches les plus grosses (nombre d'entrées de fiche)

| Rang | Paire | Leçon | Entrées fiche | Mots cours | Prose | Score | Note |
|---:|---|---|---:|---:|---:|---:|---|
| 1 | en_fr | Common Irregular Verbs in the Present Tense (`l_present_irreguliers`) | 75 | 510 | 419 | 93.0 | A |
| 2 | en_fr | Shopping and Clothes (`l_achats`) | 63 | 365 | 279 | 93.0 | A |
| 3 | en_fr | Numbers, Dates, and Telling Time (`l_nombres_dates_heures`) | 60 | 461 | 371 | 93.0 | A |
| 4 | en_fr | The Passé Simple (`l_passe_simple`) | 59 | 425 | 326 | 93.0 | A |
| 5 | en_fr | Food and Meals (`l_nourriture`) | 59 | 403 | 303 | 93.0 | A |
| 6 | en_fr | Hobbies and Leisure (`l_loisirs`) | 59 | 393 | 299 | 93.0 | A |
| 7 | en_fr | Prepositions and Conjunctions (`l_prepositions_conjonctions`) | 58 | 385 | 301 | 93.0 | A |
| 8 | en_fr | Technology and the Internet (`l_technologie`) | 58 | 353 | 266 | 93.0 | A |
| 9 | en_fr | Possessive Adjectives and Pronouns (`l_pronoms_possessifs`) | 57 | 406 | 317 | 93.0 | A |
| 10 | en_fr | Adjective Agreement (`l_adjectifs_accord`) | 54 | 347 | 260 | 93.0 | A |
| 11 | en_fr | Health and the Body (`l_sante`) | 54 | 315 | 229 | 93.0 | A |
| 12 | en_fr | Adverbs (`l_adverbes`) | 53 | 364 | 276 | 93.0 | A |
| 13 | fr_de | Verbes de modalité (`l_verbes_modalite`) | 52 | 663 | 342 | 100.0 | A |
| 14 | en_fr | Travel and Transport (`l_voyages`) | 52 | 375 | 293 | 93.0 | A |
| 15 | en_fr | Work and Jobs (`l_travail`) | 52 | 339 | 247 | 93.0 | A |
| 16 | fr_de | Verbes forts (`l_verbes_forts`) | 51 | 544 | 239 | 99.0 | A |
| 17 | en_fr | The Subjonctif Présent (`l_subjonctif`) | 51 | 449 | 366 | 93.0 | A |
| 18 | en_fr | The French Alphabet and Pronunciation (`l_debutant_alphabet`) | 50 | 500 | 418 | 93.0 | A |
| 19 | en_fr | The Passé Composé (`l_passe_compose`) | 50 | 431 | 354 | 93.0 | A |
| 20 | en_fr | Family and Relationships (`l_famille`) | 49 | 309 | 226 | 93.0 | A |
| 21 | en_fr | Pronouns and Essential Verbs (`l_debutant_pronouns_verbs`) | 47 | 419 | 326 | 93.0 | A |
| 22 | en_fr | Numbers and Age (`l_debutant_numbers`) | 47 | 374 | 290 | 93.0 | A |
| 23 | en_fr | Weather and Seasons (`l_meteo`) | 47 | 347 | 244 | 93.0 | A |
| 24 | en_fr | Expressions of Quantity (`l_quantites`) | 46 | 409 | 317 | 93.0 | A |
| 25 | en_fr | Specialized Vocabulary (`l_vocabulaire_specialise`) | 46 | 320 | 226 | 93.0 | A |
| 26 | fr_de | Pronoms possessifs (`l_pronoms_possessifs`) | 44 | 533 | 289 | 98.8 | A |
| 27 | en_fr | Politeness and Everyday Expressions (`l_politesse_expressions`) | 44 | 341 | 258 | 93.0 | A |
| 28 | fr_de | Nombres et âge (`l_debutant_nombres`) | 44 | 316 | 126 | 88.2 | A |
| 29 | en_fr | The Imperfect Subjunctive (`l_imparfait_subjonctif`) | 42 | 385 | 293 | 93.0 | A |
| 30 | fr_de | Subjonctif II (`l_subjonctif_2`) | 40 | 560 | 280 | 99.0 | A |

## Détail complet `fr_it`

| Leçon | Mots cours | Prose | Fiche | Score | Note | Priorité | Problèmes |
|---|---:|---:|---:|---:|---|---:|---|
| Médias, technologie et environnement (`l_it_medias_environnement`) | 200 | 0 | 39 | 38.0 | F | 36.6 | aucune explication réelle, pas d'introduction |
| La cuisine et les recettes (`l_it_cuisine_recettes`) | 207 | 0 | 36 | 38.0 | F | 35.2 | aucune explication réelle, pas d'introduction |
| Art, musique et cinéma (`l_it_art_musique_cinema`) | 211 | 0 | 35 | 38.0 | F | 34.8 | aucune explication réelle, pas d'introduction |
| Hôtel et voyage (`l_it_hotel_voyage`) | 216 | 0 | 34 | 38.0 | F | 34.5 | aucune explication réelle, pas d'introduction |
| L'Italie contemporaine (`l_it_italie_contemporaine`) | 213 | 0 | 34 | 38.0 | F | 34.3 | aucune explication réelle, pas d'introduction |
| Ville, itinéraires et tourisme (`l_it_ville_tourisme`) | 194 | 0 | 34 | 38.0 | F | 33.1 | aucune explication réelle, pas d'introduction |
| Fêtes et calendrier culturel (`l_it_fetes_calendrier`) | 225 | 0 | 29 | 38.0 | F | 31.9 | aucune explication réelle, pas d'introduction |
| La maison et le logement (`l_it_maison_logement`) | 189 | 0 | 32 | 38.0 | F | 31.6 | aucune explication réelle, pas d'introduction |
| Vêtements et couleurs (`l_it_vetements_couleurs`) | 181 | 0 | 32 | 38.0 | F | 31.1 | aucune explication réelle, pas d'introduction |
| Cuisine et traditions régionales (`l_it_cuisine_traditions`) | 208 | 0 | 29 | 38.0 | F | 30.9 | aucune explication réelle, pas d'introduction |
| Le travail et les études (`l_it_travail_etudes`) | 204 | 0 | 28 | 38.0 | F | 30.0 | aucune explication réelle, pas d'introduction |
| Émotions et caractère (`l_it_emotions_caractere`) | 158 | 0 | 32 | 38.0 | F | 29.6 | aucune explication réelle, pas d'introduction, cours très court |
| La santé et le corps (`l_it_sante_corps`) | 209 | 0 | 26 | 38.0 | F | 29.1 | aucune explication réelle, pas d'introduction |
| Études supérieures et formalités administratives (`l_it_etudes_formalites`) | 202 | 0 | 25 | 38.0 | F | 28.0 | aucune explication réelle, pas d'introduction |
| Les régions italiennes (`l_it_regions_italiennes`) | 189 | 14 | 26 | 38.0 | F | 27.8 | aucune explication réelle |
| Culture et géographie de l'Italie (`l_it_culture_geographie`) | 161 | 0 | 27 | 38.0 | F | 26.7 | aucune explication réelle, pas d'introduction, cours très court |
| Prépositions et articles contractés (`l_it_prepositions`) | 222 | 14 | 19 | 38.0 | F | 25.5 | aucune explication réelle |
| Les verbes irréguliers fréquents (`l_it_verbes_irreguliers`) | 203 | 16 | 20 | 38.0 | F | 25.0 | aucune explication réelle |
| Les animaux (`l_it_animaux`) | 144 | 0 | 25 | 38.0 | F | 24.4 | aucune explication réelle, pas d'introduction, cours très court |
| Révision — grammaire avancée 2 et vocabulaire (`l_it_revision_avance`) | 172 | 0 | 21 | 38.0 | F | 23.7 | aucune explication réelle, pas d'introduction, cours très court |
| Les verbes et leurs prépositions (`l_it_verbes_prepositions`) | 218 | 18 | 16 | 38.0 | F | 23.4 | aucune explication réelle |
| Prépositions de temps et de lieu (`l_it_prepositions_avancees`) | 192 | 0 | 18 | 38.0 | F | 23.1 | aucune explication réelle, pas d'introduction |
| Nombres ordinaux et expressions de quantité (`l_it_ordinaux_quantites`) | 140 | 0 | 23 | 38.0 | F | 22.9 | aucune explication réelle, pas d'introduction, cours très court |
| L'heure et la date (`l_it_heure_date`) | 172 | 0 | 19 | 38.0 | F | 22.4 | aucune explication réelle, pas d'introduction, cours très court |
| Au restaurant (`l_it_restaurant`) | 166 | 0 | 18 | 38.0 | F | 21.5 | aucune explication réelle, pas d'introduction, cours très court |
| Les connecteurs logiques (`l_it_connecteurs`) | 165 | 10 | 18 | 38.0 | F | 21.4 | aucune explication réelle, cours très court |
| Infinitif passé et gérondif composé (`l_it_infinitif_gerondif_composes`) | 182 | 14 | 16 | 38.0 | F | 21.2 | aucune explication réelle, pas d'introduction |
| Ordre des pronoms avec impératif et infinitif (`l_it_pronoms_imperatif_infinitif`) | 160 | 19 | 18 | 38.0 | F | 21.1 | aucune explication réelle, pas d'introduction, cours très court |
| Les achats (`l_it_achats`) | 155 | 0 | 18 | 38.0 | F | 20.8 | aucune explication réelle, pas d'introduction, cours très court |
| Adjectifs et pronoms indéfinis (`l_it_indefinis`) | 143 | 12 | 19 | 38.0 | F | 20.6 | aucune explication réelle, pas d'introduction, cours très court |
| La période hypothétique (periodo ipotetico) (`l_it_periode_hypothetique`) | 212 | 9 | 12 | 38.0 | F | 20.6 | aucune explication réelle |
| Révision — grammaire avancée (`l_it_revision_grammaire`) | 160 | 0 | 17 | 38.0 | F | 20.5 | aucune explication réelle, pas d'introduction, cours très court |
| Révision — temps et modes (`l_it_revision_temps_modes`) | 150 | 0 | 18 | 38.0 | F | 20.5 | aucune explication réelle, pas d'introduction, cours très court |
| Les transports et se déplacer (`l_it_transports`) | 161 | 0 | 17 | 38.0 | F | 20.5 | aucune explication réelle, pas d'introduction, cours très court |
| La météo (`l_it_meteo`) | 143 | 0 | 18 | 38.0 | F | 20.0 | aucune explication réelle, pas d'introduction, cours très court |
| Verbes impersonnels et constructions avec si (`l_it_impersonnels_si`) | 169 | 16 | 15 | 38.0 | F | 19.8 | aucune explication réelle, pas d'introduction, cours très court |
| Révision — vie quotidienne et culture (`l_it_revision_quotidien_culture`) | 140 | 0 | 18 | 38.0 | F | 19.8 | aucune explication réelle, pas d'introduction, cours très court |
| Révision — débutant et bases (`l_it_revision_bases`) | 129 | 0 | 18 | 38.0 | F | 19.2 | aucune explication réelle, pas d'introduction, cours très court |
| Superlatifs irréguliers et nuances (`l_it_superlatifs_irreguliers`) | 139 | 0 | 17 | 38.0 | F | 19.2 | aucune explication réelle, pas d'introduction, cours très court |
| Révision — vie pratique (`l_it_revision_vie_pratique`) | 117 | 0 | 18 | 38.0 | F | 18.4 | aucune explication réelle, pas d'introduction, cours très court |
| Les expressions idiomatiques (`l_it_expressions_idiomatiques`) | 154 | 0 | 14 | 38.0 | F | 18.2 | aucune explication réelle, pas d'introduction, cours très court |
| Les loisirs et les activités (`l_it_loisirs`) | 120 | 0 | 17 | 38.0 | F | 18.0 | aucune explication réelle, pas d'introduction, cours très court |
| Les faux amis (`l_it_faux_amis`) | 109 | 17 | 16 | 38.0 | F | 16.7 | aucune explication réelle, cours très court |
| Le subjonctif présent (congiuntivo presente) (`l_it_subjonctif_present`) | 431 | 30 | 18 | 48.0 | D | 31.8 | explication très maigre |
| Le subjonctif imparfait (congiuntivo imperfetto) (`l_it_subjonctif_imparfait`) | 337 | 21 | 19 | 48.0 | D | 27.4 | explication très maigre |
| Pronoms et verbes essentiels (`l_it_debutant_pronoms_verbes`) | 241 | 42 | 23 | 48.0 | D | 24.5 | explication très maigre |
| Le futur simple (futuro semplice) (`l_it_futur_simple`) | 238 | 37 | 22 | 48.0 | D | 23.8 | explication très maigre |
| Le discours indirect (discorso indiretto) (`l_it_discours_indirect`) | 279 | 21 | 13 | 48.0 | D | 21.3 | explication très maigre |
| Les verbes pronominaux (`l_it_verbes_reflechis`) | 244 | 41 | 16 | 48.0 | D | 21.0 | explication très maigre |
| L'imparfait (imperfetto) (`l_it_imparfait`) | 210 | 24 | 19 | 48.0 | D | 20.8 | explication très maigre |
| Le conditionnel présent (condizionale presente) (`l_it_conditionnel_present`) | 194 | 32 | 20 | 48.0 | D | 20.5 | explication très maigre |
| Les adverbes (`l_it_adverbes`) | 142 | 22 | 25 | 48.0 | D | 20.4 | explication très maigre, cours très court |
| Les pronoms possessifs (`l_it_pronoms_possessifs`) | 227 | 27 | 16 | 48.0 | D | 20.1 | explication très maigre |
| Le gérondif (gerundio) (`l_it_gerondif`) | 202 | 42 | 18 | 48.0 | D | 19.9 | explication très maigre |
| Le passé simple et le plus-que-parfait littéraires (`l_it_passe_remoto`) | 180 | 43 | 20 | 48.0 | D | 19.8 | explication très maigre |
| Raconter au passé (`l_it_recit_passe`) | 191 | 20 | 19 | 48.0 | D | 19.8 | explication très maigre |
| L'impératif (imperativo) (`l_it_imperatif`) | 216 | 41 | 16 | 48.0 | D | 19.6 | explication très maigre |
| Les pronoms compléments directs (`l_it_pronoms_directs`) | 205 | 47 | 17 | 48.0 | D | 19.5 | explication très maigre |
| La voix passive (voce passiva) (`l_it_voix_passive`) | 234 | 41 | 14 | 48.0 | D | 19.4 | explication très maigre |
| Salutations et se présenter (`l_it_debutant_salutations`) | 168 | 35 | 20 | 48.0 | D | 19.1 | explication très maigre, cours très court |
| Le subjonctif passé (congiuntivo passato) (`l_it_subjonctif_passe`) | 212 | 28 | 15 | 48.0 | D | 18.8 | explication très maigre |
| Verbes à construction indirecte (`l_it_verbes_indirects`) | 194 | 29 | 16 | 48.0 | D | 18.4 | explication très maigre |
| Pronoms toniques et disjoints (`l_it_pronoms_toniques`) | 182 | 25 | 17 | 48.0 | D | 18.3 | explication très maigre |
| Registres de langue et politesse (`l_it_registres`) | 164 | 47 | 18 | 48.0 | D | 17.9 | explication très maigre, cours très court |
| Les pronoms démonstratifs (`l_it_pronoms_demonstratifs`) | 181 | 34 | 16 | 48.0 | D | 17.7 | explication très maigre |
| La négation (`l_it_negation`) | 194 | 28 | 14 | 48.0 | D | 17.4 | explication très maigre |
| Le conditionnel passé (condizionale passato) (`l_it_conditionnel_passe`) | 176 | 36 | 15 | 48.0 | D | 17.0 | explication très maigre, cours très court |
| Le futur antérieur (futuro anteriore) (`l_it_futur_anterieur`) | 167 | 34 | 14 | 48.0 | D | 16.0 | explication très maigre, cours très court |
| Le plus-que-parfait (trapassato prossimo) (`l_it_plus_que_parfait`) | 174 | 41 | 13 | 48.0 | D | 15.8 | explication très maigre, cours très court |
| Le présent des verbes réguliers (`l_it_present_reguliers`) | 204 | 51 | 18 | 65.3 | C | 13.3 | — |
| Les pronoms combinés (`l_it_pronoms_combines`) | 210 | 51 | 14 | 66.3 | C | 11.8 | — |
| Le passé composé (`l_it_passe_compose`) | 237 | 55 | 19 | 67.4 | C | 13.9 | — |
| Les pronoms compléments indirects (`l_it_pronoms_indirects`) | 217 | 50 | 16 | 67.9 | C | 12.1 | — |
| Articles et pluriels (`l_it_debutant_articles_pluriels`) | 226 | 58 | 19 | 69.8 | C | 12.6 | — |
| Phrases simples et questions (`l_it_debutant_phrases_questions`) | 219 | 61 | 20 | 72.7 | B | 11.4 | — |
| Comparatifs et superlatifs (`l_it_comparatifs_superlatifs`) | 272 | 62 | 14 | 74.3 | B | 10.6 | — |
| Les adjectifs et leur accord (`l_it_adjectifs`) | 233 | 71 | 16 | 75.1 | B | 9.8 | — |
| Les pronoms ci et ne (`l_it_ci_ne`) | 213 | 70 | 15 | 75.2 | B | 9.0 | — |
| Les pronoms relatifs (`l_it_pronoms_relatifs`) | 249 | 71 | 17 | 75.6 | B | 10.2 | — |
| Nombres et âge (`l_it_debutant_nombres`) | 327 | 70 | 33 | 76.7 | B | 15.3 | — |
| Possessifs et démonstratifs (`l_it_possessifs_demonstratifs`) | 297 | 71 | 19 | 76.8 | B | 11.3 | — |
| Consonnes doubles et sons difficiles (`l_it_consonnes_sons`) | 265 | 83 | 26 | 77.9 | B | 11.6 | pas d'introduction |
| Accent tonique et orthographe (`l_it_accent_tonique`) | 359 | 99 | 30 | 85.1 | A | 9.8 | — |
| Prononciation — voyelles, rythme et variations (`l_it_prononciation_avancee`) | 367 | 146 | 40 | 97.2 | A | 2.2 | — |
| Alphabet et prononciation (`l_it_debutant_alphabet`) | 353 | 165 | 21 | 100.0 | A | 0.0 | — |

## Données complètes

Le fichier `docs/dev/lesson_quality_report.csv` contient les **571 leçons** avec toutes les métriques, triées par nombre de mots du cours décroissant. Il peut être filtré/trié dans un tableur (colonnes `mots_cours`, `entrees_fiche`, `score_qualite`, `priorite`, `note`, `problemes`).

