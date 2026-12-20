# Lesson vocabulary sheets — handcrafted curation plan

Lesson sheets (`data/fiches/lesson_fr_de_<lesson_id>.json`) are **handcrafted**,
not generated. Each sheet must stay tightly scoped to what the lesson actually
teaches so that validating it is a meaningful lesson milestone and its elements
count as mastered vocabulary in the statistics page.

## Curation rules

- Include only target elements of the lesson: vocabulary, table cells, key
  forms, and expressions explicitly taught.
- Do not include incidental words from example sentences unless the lesson
  teaches them as target vocabulary.
- For declension/conjugation tables, create one element per cell. Put the
  grammatical context on the French prompt side, e.g.
  `article défini masculin (nominatif)` -> `der`.
- Keep French prompts unambiguous inside a sheet (one source prompt must map to
  one German answer).
- Keep the sheet in schema v2 with `lesson` and `curriculum: "fr_de"` metadata.
- After editing a sheet, run:
  - `pytest -q tests/test_data.py`
  - the headless Godot tests if a Godot binary is available.

## Pack 1 — Débutant + bases (DONE)

- [x] `l_debutant_alphabet` — example words from the pronunciation lesson only
- [x] `l_debutant_salutations` — greetings and self-presentation phrases
- [x] `l_debutant_pronoms_verbes` — pronouns, essential verbs, `sein`/`haben` forms
- [x] `l_debutant_nombres` — all numbers shown + age/price/time expressions
- [x] `l_debutant_phrases_questions` — question words, yes/no, negation, core verbs and phrases
- [x] `l_debutant_genres_articles` — gender/article forms + basic noun vocabulary
- [x] `l_genres` — gender articles, noun examples and gender-rule examples
- [x] `l_cas` — every cell of the definite and indefinite article tables
- [x] `l_articles_definis` — definite article table cells (16)
- [x] `l_articles_indefinis` — indefinite article table cells + adjective agreement table cells

## Pack 2 — Noms et adjectifs (u2) (DONE)

- [x] `l_declinaisons_noms` — singular/plural noun declension cells + indefinite article table
- [x] `l_pluriel` — all plural forms listed + zero-article example
- [x] `l_noms_composes` — compound examples, their genders and plurals
- [x] `l_adjectifs_declinaisons` — both definite/indefinite adjective tables + special cases
- [x] `l_adjectifs_comparatifs` — base adjectives, regular/irregular comparatives and `als`
- [x] `l_adjectifs_superlatifs` — base adjectives, superlative forms and lesson examples

## Pack 3 — Pronoms (u3) (DONE)

- [x] `l_pronoms_personnels` — nominative/accusative/dative table cells for all persons
- [x] `l_pronoms_possessifs` — base stems, `mein` case table, agreement forms and idiomatic examples
- [x] `l_pronoms_reflechis` — accusative/dative table, reflexive verbs and lesson examples
- [x] `l_pronoms_relatifs` — all gender/number/case cells + lesson examples

## Pack 4 — Prépositions et conjonctions (u4) (DONE)

- [x] `l_prepositions_accusatif` — accusative prepositions + lesson example sentences
- [x] `l_prepositions_datif` — dative prepositions + lesson example sentences
- [x] `l_prepositions_mixtes` — mixed prepositions, `Wo?`/`Wohin?` and lesson examples
- [x] `l_conjonctions_coordonnantes` — coordinating conjunctions + lesson examples
- [x] `l_conjonctions_subordonnantes` — subordinating conjunctions + lesson examples

## Pack 5 — Verbes au présent (u5) (DONE)

- [x] `l_present` — `lernen`/`essen`/`können` conjugations + lesson examples
- [x] `l_preterit` — weak/strong conjugation tables, irregular verbs and examples
- [x] `l_parfait` — auxiliaries, participles, conjugation tables and examples
- [x] `l_futur_simple` — `werden` forms, infinitives and examples
- [x] `l_imperatif` — imperative forms and lesson examples
- [x] `l_verbes_modalite` — all six modal verbs’ present forms + usage examples
- [x] `l_verbes_particules_separables` — particles, key verbs and separation examples
- [x] `l_verbes_reflechis` — reflexive pronouns, verbs and lesson examples

## Pack 6 — Nombres et expressions (u6) (DONE)

- [x] `l_nombres_cardinaux` — all cardinal numbers shown in the lesson
- [x] `l_nombres_ordinaux` — all ordinal tables + lesson example sentences
- [x] `l_salutations` — basic, regional and occasion salutations
- [x] `l_politesse` — polite formulas, responses and lesson examples
- [x] `l_expressions_courantes` — greetings, thanks, apologies, idioms and examples

## Pack 7 — Conjugaison avancée (u7) (DONE)

- [x] `l_conditionnel_1` — Konjunktiv I forms for `machen`/`sein`/`haben` + examples
- [x] `l_conditionnel_2` — Konjunktiv II auxiliaries, participles and examples
- [x] `l_futur_anterieur` — Futur II `haben`/`sein` tables + examples
- [x] `l_plus_que_parfait` — verbs, participles and Plusquamperfekt examples
- [x] `l_subjonctif_1` — Konjunktiv I formation tables + examples
- [x] `l_subjonctif_2` — Konjunktiv II tables for `kommen`/`sehen`/auxiliaries + examples
- [x] `l_infinitif` — infinitive verbs, modal/other verbs and `zu` examples
- [x] `l_participe_passe` — regular/irregular/mixed participles + examples
- [x] `l_participe_present` — Partizip I forms, substantivized forms and examples
- [x] `l_verbes_faibles` — present/preterite tables, participles and examples
- [x] `l_verbes_forts` — strong verb present/preterite/participle tables
- [x] `l_verbes_mixtes` — mixed verb infinitives, present/preterite tables, participles and examples
- [x] `l_verbes_particules_inseparables` — inseparable-prefix verbs and examples

## Pack 8 — Grammaire avancée (u8) (DONE)

- [x] `l_adverbes_lieu` — simple/compound place adverbs + lesson examples
- [x] `l_adverbes_maniere` — formation, common manner adverbs + lesson examples
- [x] `l_adverbes_temps` — time adverbs, compound adverbs + lesson examples
- [x] `l_articles_nuls` — article omission examples and exceptions
- [x] `l_construction_phrase` — word-order rules, conjunctions and lesson examples
- [x] `l_ordre_des_mots` — complement order, key expressions and lesson examples
- [x] `l_particules_modalite` — modal particles + contextual example sentences
- [x] `l_particules_negation` — `nicht`/`kein` rules, declension cells and examples
- [x] `l_prepositions_genitif` — genitive prepositions + lesson phrases
- [x] `l_pronoms_demonstratifs` — `dieser`/`jener` table cells + lesson examples
- [x] `l_pronoms_indefinis` — indefinite pronouns + lesson examples

## Pack 9 — Expressions, quantités, prononciation (u9) (DONE)

- [x] `l_expressions_quantite` — numbers, quantity expressions and lesson examples
- [x] `l_proverbes` — proverbs, contextual examples and `Vorsicht!`
- [x] `l_accentuation` — example words + unstressed prefixes
- [x] `l_alphabet` — all lesson example words for the 26 letters and special characters
- [x] `l_intonation` — lesson statement/question/exclamation examples
- [x] `l_sons_specifiques` — example words for each sound + lesson sentences

All 68 fr→de lesson sheets are now handcrafted.

## Lesson validation flow

After finishing the lesson exercises, the user is sent to a validation session
for the lesson sheet. Answers are stored in `Tracking` under the lesson sheet id,
so validated elements appear in the statistics page as worked/mastered
vocabulary. Lesson mastery combines exercise mastery and sheet mastery, so the
sheet validation is part of completing a lesson.
