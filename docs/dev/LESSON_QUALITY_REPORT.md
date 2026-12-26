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

- Score moyen : **95.4/100**
- Répartition des notes : **A**: 555 · **B**: 16 · **C**: 0 · **D**: 0 · **F**: 0

| Paire | Leçons | Score moyen | A | B | C | D | F | Mots cours moy. | Prose moy. | Fiche moy. | Align. fiche |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| de_fr | 42 | 92.5 | 40 | 2 | 0 | 0 | 0 | 625.9 | 497.1 | 15.5 | 1.00 |
| en_fr | 80 | 93.0 | 80 | 0 | 0 | 0 | 0 | 376.6 | 289.6 | 35.8 | 1.00 |
| fr_cn | 67 | 97.8 | 67 | 0 | 0 | 0 | 0 | 514.8 | 337.9 | 11.8 | 0.94 |
| fr_de | 68 | 98.4 | 68 | 0 | 0 | 0 | 0 | 449.6 | 272.5 | 24.7 | 0.97 |
| fr_en | 55 | 97.3 | 55 | 0 | 0 | 0 | 0 | 494.6 | 331.1 | 12.0 | 0.90 |
| fr_es | 46 | 90.8 | 32 | 14 | 0 | 0 | 0 | 435.7 | 321.2 | 15.7 | 0.69 |
| fr_it | 85 | 93.2 | 85 | 0 | 0 | 0 | 0 | 630.1 | 503.6 | 20.8 | 1.00 |
| fr_jp | 69 | 97.4 | 69 | 0 | 0 | 0 | 0 | 414.7 | 281.5 | 12.0 | 0.90 |
| fr_kr | 59 | 96.7 | 59 | 0 | 0 | 0 | 0 | 408.7 | 276.2 | 12.0 | 0.74 |

## Top 50 des leçons à corriger en priorité

Trié par `priorite` (gravité × volume). Les leçons déjà correctes sont volontairement absentes de cette liste.

| Rang | Paire | Leçon | Mots cours | Fiche | Prose | Score | Note | Priorité | Problèmes |
|---:|---|---|---:|---:|---:|---:|---|---:|---|
| 1 | fr_de | Nombres et âge (`l_debutant_nombres`) | 316 | 44 | 126 | 88.2 | A | 8.9 | — |
| 2 | en_fr | Common Irregular Verbs in the Present Tense (`l_present_irreguliers`) | 510 | 75 | 419 | 93.0 | A | 8.8 | — |
| 3 | fr_es | Le passé simple de l'indicatif (`l_es_passe_simple`) | 306 | 14 | 301 | 82.0 | B | 8.0 | fiche mal couverte par le cours |
| 4 | fr_es | Le futur antérieur du subjonctif (`l_es_subjonctif_futur_anterieur`) | 334 | 10 | 329 | 81.7 | B | 7.9 | fiche mal couverte par le cours |
| 5 | de_fr | Zeitangaben: depuis, pendant, il y a, dans (`l_fr_temps_prepositions`) | 263 | 18 | 77 | 82.2 | B | 7.9 | — |
| 6 | fr_it | Art, musique et cinéma (`l_it_art_musique_cinema`) | 783 | 35 | 653 | 93.0 | A | 7.9 | — |
| 7 | fr_it | Nombres et âge (`l_it_debutant_nombres`) | 802 | 33 | 660 | 93.0 | A | 7.9 | — |
| 8 | fr_it | Médias, technologie et environnement (`l_it_medias_environnement`) | 736 | 39 | 627 | 93.0 | A | 7.9 | — |
| 9 | fr_es | Le plus-que-parfait du subjonctif (`l_es_subjonctif_plus_que_parfait`) | 687 | 10 | 562 | 90.2 | A | 7.7 | — |
| 10 | fr_it | Accent tonique et orthographe (`l_it_accent_tonique`) | 807 | 30 | 671 | 93.0 | A | 7.7 | — |
| 11 | fr_it | Cuisine et traditions régionales (`l_it_cuisine_traditions`) | 817 | 29 | 684 | 93.0 | A | 7.7 | — |
| 12 | fr_es | L'impératif (`l_es_imperatif`) | 348 | 12 | 347 | 83.7 | B | 7.6 | fiche mal couverte par le cours |
| 13 | fr_es | Genres et articles (`l_es_debutant_genres_articles`) | 169 | 14 | 90 | 75.9 | B | 7.5 | cours très court |
| 14 | en_fr | Numbers, Dates, and Telling Time (`l_nombres_dates_heures`) | 461 | 60 | 371 | 93.0 | A | 7.4 | — |
| 15 | fr_it | La cuisine et les recettes (`l_it_cuisine_recettes`) | 695 | 36 | 558 | 93.0 | A | 7.4 | — |
| 16 | fr_it | Ville, itinéraires et tourisme (`l_it_ville_tourisme`) | 711 | 34 | 555 | 93.0 | A | 7.4 | — |
| 17 | fr_it | L'Italie contemporaine (`l_it_italie_contemporaine`) | 710 | 34 | 584 | 93.0 | A | 7.3 | — |
| 18 | fr_es | Le participe passé (`l_es_participe_passe`) | 139 | 12 | 136 | 72.0 | B | 7.2 | cours très court, fiche mal couverte par le cours |
| 19 | fr_es | L'imparfait du subjonctif (`l_es_subjonctif_imparfait`) | 357 | 12 | 354 | 84.9 | B | 7.2 | fiche mal couverte par le cours |
| 20 | fr_it | Fêtes et calendrier culturel (`l_it_fetes_calendrier`) | 732 | 29 | 599 | 93.0 | A | 7.2 | — |
| 21 | fr_it | Hôtel et voyage (`l_it_hotel_voyage`) | 682 | 34 | 565 | 93.0 | A | 7.2 | — |
| 22 | fr_it | La maison et le logement (`l_it_maison_logement`) | 707 | 32 | 553 | 93.0 | A | 7.2 | — |
| 23 | en_fr | The Passé Simple (`l_passe_simple`) | 425 | 59 | 326 | 93.0 | A | 7.1 | — |
| 24 | fr_it | Le travail et les études (`l_it_travail_etudes`) | 733 | 28 | 589 | 93.0 | A | 7.1 | — |
| 25 | fr_it | Vêtements et couleurs (`l_it_vetements_couleurs`) | 690 | 32 | 571 | 93.0 | A | 7.1 | — |
| 26 | fr_es | Le présent de l'indicatif (`l_es_present`) | 220 | 17 | 216 | 82.0 | B | 7.0 | fiche mal couverte par le cours |
| 27 | en_fr | Shopping and Clothes (`l_achats`) | 365 | 63 | 279 | 93.0 | A | 7.0 | — |
| 28 | en_fr | The French Alphabet and Pronunciation (`l_debutant_alphabet`) | 500 | 50 | 418 | 93.0 | A | 7.0 | — |
| 29 | en_fr | Food and Meals (`l_nourriture`) | 403 | 59 | 303 | 93.0 | A | 7.0 | — |
| 30 | fr_it | Pronoms et verbes essentiels (`l_it_debutant_pronoms_verbes`) | 769 | 23 | 637 | 93.0 | A | 7.0 | — |
| 31 | fr_it | Études supérieures et formalités administratives (`l_it_etudes_formalites`) | 743 | 25 | 603 | 93.0 | A | 7.0 | — |
| 32 | fr_it | La santé et le corps (`l_it_sante_corps`) | 746 | 26 | 604 | 93.0 | A | 7.0 | — |
| 33 | de_fr | Bedingungssätze mit si (`l_fr_si_conditions`) | 290 | 11 | 77 | 82.9 | B | 6.9 | — |
| 34 | en_fr | Hobbies and Leisure (`l_loisirs`) | 393 | 59 | 299 | 93.0 | A | 6.9 | — |
| 35 | fr_it | Les régions italiennes (`l_it_regions_italiennes`) | 728 | 26 | 599 | 93.0 | A | 6.9 | — |
| 36 | fr_es | Le futur antérieur de l'indicatif (`l_es_futur_anterieur`) | 221 | 12 | 216 | 79.9 | B | 6.8 | fiche mal couverte par le cours |
| 37 | fr_es | Le futur du subjonctif (`l_es_subjonctif_futur`) | 327 | 12 | 323 | 84.9 | B | 6.8 | fiche mal couverte par le cours |
| 38 | en_fr | Prepositions and Conjunctions (`l_prepositions_conjonctions`) | 385 | 58 | 301 | 93.0 | A | 6.8 | — |
| 39 | en_fr | Possessive Adjectives and Pronouns (`l_pronoms_possessifs`) | 406 | 57 | 317 | 93.0 | A | 6.8 | — |
| 40 | fr_es | Le passé composé de l'indicatif (`l_es_passe_compose`) | 218 | 12 | 213 | 80.3 | B | 6.7 | fiche mal couverte par le cours |
| 41 | en_fr | The Subjonctif Présent (`l_subjonctif`) | 449 | 51 | 366 | 93.0 | A | 6.7 | — |
| 42 | fr_it | Consonnes doubles et sons difficiles (`l_it_consonnes_sons`) | 691 | 26 | 552 | 93.0 | A | 6.7 | — |
| 43 | fr_it | Nombres ordinaux et expressions de quantité (`l_it_ordinaux_quantites`) | 728 | 23 | 609 | 93.0 | A | 6.7 | — |
| 44 | fr_es | Le présent du subjonctif (`l_es_subjonctif_present`) | 354 | 13 | 350 | 86.4 | A | 6.6 | fiche mal couverte par le cours |
| 45 | de_fr | Subjonctif présent – Wünsche, Gefühle, Zweifel (`l_fr_subjonctif_present`) | 753 | 19 | 627 | 93.0 | A | 6.6 | — |
| 46 | fr_it | Émotions et caractère (`l_it_emotions_caractere`) | 618 | 32 | 489 | 93.0 | A | 6.6 | — |
| 47 | fr_it | Révision — grammaire avancée 2 et vocabulaire (`l_it_revision_avance`) | 731 | 21 | 586 | 93.0 | A | 6.6 | — |
| 48 | fr_es | Le conditionnel passé (`l_es_conditionnel_passe`) | 238 | 10 | 233 | 80.8 | B | 6.5 | fiche mal couverte par le cours |
| 49 | de_fr | Passé composé – die Vergangenheit (`l_fr_passe_compose`) | 765 | 16 | 634 | 93.0 | A | 6.5 | — |
| 50 | de_fr | Wichtige unregelmäßige Verben im Präsens (`l_fr_verbes_irreguliers`) | 746 | 18 | 621 | 93.0 | A | 6.5 | — |

## Top 30 des leçons les plus longues (tri par nombre de mots du cours)

| Rang | Paire | Leçon | Mots cours | Prose | Fiche | Score | Note |
|---:|---|---|---:|---:|---:|---:|---|
| 1 | fr_cn | Calendrier Chinois (`l_cn_culture_calendrier_chinois`) | 1088 | 868 | 12 | 99.0 | A |
| 2 | fr_it | Cuisine et traditions régionales (`l_it_cuisine_traditions`) | 817 | 684 | 29 | 93.0 | A |
| 3 | fr_it | Accent tonique et orthographe (`l_it_accent_tonique`) | 807 | 671 | 30 | 93.0 | A |
| 4 | fr_it | Nombres et âge (`l_it_debutant_nombres`) | 802 | 660 | 33 | 93.0 | A |
| 5 | fr_es | Les adjectifs espagnols (`l_es_adjectifs`) | 790 | 541 | 19 | 99.0 | A |
| 6 | fr_it | Art, musique et cinéma (`l_it_art_musique_cinema`) | 783 | 653 | 35 | 93.0 | A |
| 7 | de_fr | Indirekte Rede (`l_fr_discours_indirect`) | 779 | 626 | 10 | 93.0 | A |
| 8 | fr_it | Pronoms et verbes essentiels (`l_it_debutant_pronoms_verbes`) | 769 | 637 | 23 | 93.0 | A |
| 9 | de_fr | Passé composé – die Vergangenheit (`l_fr_passe_compose`) | 765 | 634 | 16 | 93.0 | A |
| 10 | fr_cn | Fetes Traditionnelles (`l_cn_culture_fetes_traditionnelles`) | 763 | 503 | 9 | 96.9 | A |
| 11 | de_fr | Subjonctif présent – Wünsche, Gefühle, Zweifel (`l_fr_subjonctif_present`) | 753 | 627 | 19 | 93.0 | A |
| 12 | de_fr | Wichtige unregelmäßige Verben im Präsens (`l_fr_verbes_irreguliers`) | 746 | 621 | 18 | 93.0 | A |
| 13 | fr_it | La santé et le corps (`l_it_sante_corps`) | 746 | 604 | 26 | 93.0 | A |
| 14 | fr_it | Études supérieures et formalités administratives (`l_it_etudes_formalites`) | 743 | 603 | 25 | 93.0 | A |
| 15 | fr_it | Les pronoms combinés (`l_it_pronoms_combines`) | 742 | 619 | 14 | 93.0 | A |
| 16 | fr_it | Médias, technologie et environnement (`l_it_medias_environnement`) | 736 | 627 | 39 | 93.0 | A |
| 17 | de_fr | Subjonctif passé – die vollendete subjektive Vergangenheit (`l_fr_subjonctif_passe`) | 733 | 612 | 14 | 93.0 | A |
| 18 | fr_it | Le travail et les études (`l_it_travail_etudes`) | 733 | 589 | 28 | 93.0 | A |
| 19 | fr_it | Le discours indirect (discorso indiretto) (`l_it_discours_indirect`) | 732 | 610 | 13 | 93.0 | A |
| 20 | fr_it | Fêtes et calendrier culturel (`l_it_fetes_calendrier`) | 732 | 599 | 29 | 93.0 | A |
| 21 | fr_it | Révision — grammaire avancée 2 et vocabulaire (`l_it_revision_avance`) | 731 | 586 | 21 | 93.0 | A |
| 22 | de_fr | Futur antérieur – die vollendete Zukunft (`l_fr_futur_anterieur`) | 729 | 600 | 14 | 93.0 | A |
| 23 | fr_cn | Histoire de la Langue (`l_cn_culture_histoire_de_la_langue`) | 729 | 598 | 12 | 99.0 | A |
| 24 | fr_it | Nombres ordinaux et expressions de quantité (`l_it_ordinaux_quantites`) | 728 | 609 | 23 | 93.0 | A |
| 25 | fr_it | Les régions italiennes (`l_it_regions_italiennes`) | 728 | 599 | 26 | 93.0 | A |
| 26 | de_fr | Relativpronomen qui, que, dont, où (`l_fr_relatifs`) | 719 | 562 | 10 | 93.0 | A |
| 27 | fr_es | Pronoms et verbes essentiels (`l_es_debutant_pronoms_verbes`) | 719 | 580 | 17 | 93.0 | A |
| 28 | fr_cn | HSK6 (`l_cn_caracteres_niveaux_hsk6`) | 716 | 452 | 12 | 99.0 | A |
| 29 | fr_it | Prépositions de temps et de lieu (`l_it_prepositions_avancees`) | 713 | 566 | 18 | 93.0 | A |
| 30 | fr_it | La voix passive (voce passiva) (`l_it_voix_passive`) | 713 | 588 | 14 | 93.0 | A |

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
| Art, musique et cinéma (`l_it_art_musique_cinema`) | 783 | 653 | 35 | 93.0 | A | 7.9 | — |
| Nombres et âge (`l_it_debutant_nombres`) | 802 | 660 | 33 | 93.0 | A | 7.9 | — |
| Médias, technologie et environnement (`l_it_medias_environnement`) | 736 | 627 | 39 | 93.0 | A | 7.9 | — |
| Accent tonique et orthographe (`l_it_accent_tonique`) | 807 | 671 | 30 | 93.0 | A | 7.7 | — |
| Cuisine et traditions régionales (`l_it_cuisine_traditions`) | 817 | 684 | 29 | 93.0 | A | 7.7 | — |
| La cuisine et les recettes (`l_it_cuisine_recettes`) | 695 | 558 | 36 | 93.0 | A | 7.4 | — |
| Ville, itinéraires et tourisme (`l_it_ville_tourisme`) | 711 | 555 | 34 | 93.0 | A | 7.4 | — |
| L'Italie contemporaine (`l_it_italie_contemporaine`) | 710 | 584 | 34 | 93.0 | A | 7.3 | — |
| Fêtes et calendrier culturel (`l_it_fetes_calendrier`) | 732 | 599 | 29 | 93.0 | A | 7.2 | — |
| Hôtel et voyage (`l_it_hotel_voyage`) | 682 | 565 | 34 | 93.0 | A | 7.2 | — |
| La maison et le logement (`l_it_maison_logement`) | 707 | 553 | 32 | 93.0 | A | 7.2 | — |
| Le travail et les études (`l_it_travail_etudes`) | 733 | 589 | 28 | 93.0 | A | 7.1 | — |
| Vêtements et couleurs (`l_it_vetements_couleurs`) | 690 | 571 | 32 | 93.0 | A | 7.1 | — |
| Pronoms et verbes essentiels (`l_it_debutant_pronoms_verbes`) | 769 | 637 | 23 | 93.0 | A | 7.0 | — |
| Études supérieures et formalités administratives (`l_it_etudes_formalites`) | 743 | 603 | 25 | 93.0 | A | 7.0 | — |
| La santé et le corps (`l_it_sante_corps`) | 746 | 604 | 26 | 93.0 | A | 7.0 | — |
| Les régions italiennes (`l_it_regions_italiennes`) | 728 | 599 | 26 | 93.0 | A | 6.9 | — |
| Consonnes doubles et sons difficiles (`l_it_consonnes_sons`) | 691 | 552 | 26 | 93.0 | A | 6.7 | — |
| Nombres ordinaux et expressions de quantité (`l_it_ordinaux_quantites`) | 728 | 609 | 23 | 93.0 | A | 6.7 | — |
| Émotions et caractère (`l_it_emotions_caractere`) | 618 | 489 | 32 | 93.0 | A | 6.6 | — |
| Révision — grammaire avancée 2 et vocabulaire (`l_it_revision_avance`) | 731 | 586 | 21 | 93.0 | A | 6.6 | — |
| Culture et géographie de l'Italie (`l_it_culture_geographie`) | 660 | 523 | 27 | 93.0 | A | 6.5 | — |
| Prépositions de temps et de lieu (`l_it_prepositions_avancees`) | 713 | 566 | 18 | 93.0 | A | 6.3 | — |
| Possessifs et démonstratifs (`l_it_possessifs_demonstratifs`) | 691 | 554 | 19 | 93.0 | A | 6.2 | — |
| Les pronoms combinés (`l_it_pronoms_combines`) | 742 | 619 | 14 | 93.0 | A | 6.2 | — |
| L'heure et la date (`l_it_heure_date`) | 675 | 541 | 19 | 93.0 | A | 6.1 | — |
| Le subjonctif imparfait (congiuntivo imperfetto) (`l_it_subjonctif_imparfait`) | 680 | 544 | 19 | 93.0 | A | 6.1 | — |
| Le subjonctif présent (congiuntivo presente) (`l_it_subjonctif_present`) | 698 | 550 | 18 | 93.0 | A | 6.1 | — |
| Le discours indirect (discorso indiretto) (`l_it_discours_indirect`) | 732 | 610 | 13 | 93.0 | A | 6.0 | — |
| Infinitif passé et gérondif composé (`l_it_infinitif_gerondif_composes`) | 690 | 548 | 16 | 93.0 | A | 6.0 | — |
| Prépositions et articles contractés (`l_it_prepositions`) | 664 | 544 | 19 | 93.0 | A | 6.0 | — |
| Les verbes et leurs prépositions (`l_it_verbes_prepositions`) | 699 | 555 | 16 | 93.0 | A | 6.0 | — |
| La voix passive (voce passiva) (`l_it_voix_passive`) | 713 | 588 | 14 | 93.0 | A | 6.0 | — |
| Les loisirs et les activités (`l_it_loisirs`) | 672 | 562 | 17 | 93.0 | A | 5.9 | — |
| Le passé composé (`l_it_passe_compose`) | 657 | 537 | 19 | 93.0 | A | 5.9 | — |
| Les pronoms relatifs (`l_it_pronoms_relatifs`) | 671 | 539 | 17 | 93.0 | A | 5.9 | — |
| Le subjonctif passé (congiuntivo passato) (`l_it_subjonctif_passe`) | 686 | 541 | 15 | 93.0 | A | 5.9 | — |
| Les animaux (`l_it_animaux`) | 573 | 445 | 25 | 93.0 | A | 5.8 | — |
| Les verbes irréguliers fréquents (`l_it_verbes_irreguliers`) | 634 | 504 | 20 | 93.0 | A | 5.8 | — |
| Les adjectifs et leur accord (`l_it_adjectifs`) | 639 | 507 | 16 | 93.0 | A | 5.6 | — |
| Les pronoms ci et ne (`l_it_ci_ne`) | 648 | 526 | 15 | 93.0 | A | 5.6 | — |
| Les connecteurs logiques (`l_it_connecteurs`) | 613 | 508 | 18 | 93.0 | A | 5.6 | — |
| Adjectifs et pronoms indéfinis (`l_it_indefinis`) | 604 | 493 | 19 | 93.0 | A | 5.6 | — |
| La période hypothétique (periodo ipotetico) (`l_it_periode_hypothetique`) | 673 | 511 | 12 | 93.0 | A | 5.6 | — |
| Les pronoms démonstratifs (`l_it_pronoms_demonstratifs`) | 640 | 506 | 16 | 93.0 | A | 5.6 | — |
| Les pronoms compléments indirects (`l_it_pronoms_indirects`) | 634 | 501 | 16 | 93.0 | A | 5.6 | — |
| Les pronoms possessifs (`l_it_pronoms_possessifs`) | 647 | 512 | 16 | 93.0 | A | 5.6 | — |
| Révision — débutant et bases (`l_it_revision_bases`) | 627 | 511 | 18 | 93.0 | A | 5.6 | — |
| Verbes à construction indirecte (`l_it_verbes_indirects`) | 639 | 500 | 16 | 93.0 | A | 5.6 | — |
| Les adverbes (`l_it_adverbes`) | 542 | 439 | 25 | 93.0 | A | 5.5 | — |
| Phrases simples et questions (`l_it_debutant_phrases_questions`) | 584 | 473 | 20 | 93.0 | A | 5.5 | — |
| La négation (`l_it_negation`) | 644 | 513 | 14 | 93.0 | A | 5.5 | — |
| Articles et pluriels (`l_it_debutant_articles_pluriels`) | 581 | 454 | 19 | 93.0 | A | 5.4 | — |
| Les expressions idiomatiques (`l_it_expressions_idiomatiques`) | 628 | 512 | 14 | 93.0 | A | 5.4 | — |
| Les faux amis (`l_it_faux_amis`) | 606 | 511 | 16 | 93.0 | A | 5.4 | — |
| Le futur simple (futuro semplice) (`l_it_futur_simple`) | 537 | 429 | 22 | 93.0 | A | 5.3 | — |
| L'imparfait (imperfetto) (`l_it_imparfait`) | 561 | 445 | 19 | 93.0 | A | 5.3 | — |
| La météo (`l_it_meteo`) | 572 | 466 | 18 | 93.0 | A | 5.3 | — |
| Les pronoms compléments directs (`l_it_pronoms_directs`) | 584 | 461 | 17 | 93.0 | A | 5.3 | — |
| Pronoms toniques et disjoints (`l_it_pronoms_toniques`) | 586 | 469 | 17 | 93.0 | A | 5.3 | — |
| Les achats (`l_it_achats`) | 566 | 454 | 18 | 93.0 | A | 5.2 | — |
| Le conditionnel passé (condizionale passato) (`l_it_conditionnel_passe`) | 588 | 467 | 15 | 93.0 | A | 5.2 | — |
| Verbes impersonnels et constructions avec si (`l_it_impersonnels_si`) | 592 | 466 | 15 | 93.0 | A | 5.2 | — |
| Le présent des verbes réguliers (`l_it_present_reguliers`) | 569 | 437 | 18 | 93.0 | A | 5.2 | — |
| Révision — grammaire avancée (`l_it_revision_grammaire`) | 571 | 441 | 17 | 93.0 | A | 5.2 | — |
| Les transports et se déplacer (`l_it_transports`) | 579 | 436 | 17 | 93.0 | A | 5.2 | — |
| Salutations et se présenter (`l_it_debutant_salutations`) | 526 | 415 | 20 | 93.0 | A | 5.1 | — |
| Le futur antérieur (futuro anteriore) (`l_it_futur_anterieur`) | 590 | 466 | 14 | 93.0 | A | 5.1 | — |
| Les verbes pronominaux (`l_it_verbes_reflechis`) | 573 | 465 | 16 | 93.0 | A | 5.1 | — |
| Le plus-que-parfait (trapassato prossimo) (`l_it_plus_que_parfait`) | 587 | 468 | 13 | 93.0 | A | 5.0 | — |
| Ordre des pronoms avec impératif et infinitif (`l_it_pronoms_imperatif_infinitif`) | 540 | 431 | 18 | 93.0 | A | 5.0 | — |
| Raconter au passé (`l_it_recit_passe`) | 520 | 396 | 19 | 93.0 | A | 5.0 | — |
| Au restaurant (`l_it_restaurant`) | 533 | 423 | 18 | 93.0 | A | 5.0 | — |
| L'impératif (imperativo) (`l_it_imperatif`) | 532 | 427 | 16 | 93.0 | A | 4.8 | — |
| Le passé simple et le plus-que-parfait littéraires (`l_it_passe_remoto`) | 481 | 369 | 20 | 93.0 | A | 4.8 | — |
| Registres de langue et politesse (`l_it_registres`) | 511 | 401 | 18 | 93.0 | A | 4.8 | — |
| Révision — vie quotidienne et culture (`l_it_revision_quotidien_culture`) | 512 | 400 | 18 | 93.0 | A | 4.8 | — |
| Révision — temps et modes (`l_it_revision_temps_modes`) | 507 | 400 | 18 | 93.0 | A | 4.8 | — |
| Superlatifs irréguliers et nuances (`l_it_superlatifs_irreguliers`) | 510 | 407 | 17 | 93.0 | A | 4.8 | — |
| Le gérondif (gerundio) (`l_it_gerondif`) | 487 | 396 | 18 | 93.0 | A | 4.7 | — |
| Le conditionnel présent (condizionale presente) (`l_it_conditionnel_present`) | 453 | 346 | 20 | 93.0 | A | 4.6 | — |
| Comparatifs et superlatifs (`l_it_comparatifs_superlatifs`) | 610 | 507 | 14 | 93.7 | A | 4.7 | — |
| Révision — vie pratique (`l_it_revision_vie_pratique`) | 505 | 412 | 18 | 94.4 | A | 3.8 | — |
| Prononciation — voyelles, rythme et variations (`l_it_prononciation_avancee`) | 367 | 146 | 40 | 97.2 | A | 2.2 | — |
| Alphabet et prononciation (`l_it_debutant_alphabet`) | 353 | 165 | 21 | 100.0 | A | 0.0 | — |

## Données complètes

Le fichier `docs/dev/lesson_quality_report.csv` contient les **571 leçons** avec toutes les métriques, triées par nombre de mots du cours décroissant. Il peut être filtré/trié dans un tableur (colonnes `mots_cours`, `entrees_fiche`, `score_qualite`, `priorite`, `note`, `problemes`).

