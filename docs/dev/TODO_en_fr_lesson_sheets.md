# en→fr lesson vocabulary sheets — handcrafted curation plan

Lesson sheets (`data/fiches/lesson_en_fr_<lesson_id>.json`) are **handcrafted**,
not generated. Each sheet must stay tightly scoped to what the lesson actually
teaches so that validating it is a meaningful lesson milestone and its elements
count as mastered vocabulary in the statistics page.

## Curation rules

- Include only target elements of the lesson: vocabulary, table cells, key
  forms, and expressions explicitly taught.
- Do not include incidental words from example sentences unless the lesson
  teaches them as target vocabulary.
- For declension/conjugation tables, create one element per cell. Put the
  grammatical context on the English prompt side, e.g.
  `je (parler)` -> `parle`.
- Keep English prompts unambiguous inside a sheet (one source prompt must map
  to one French answer).
- Keep the sheet in schema v2 with `lesson` and `curriculum: "en_fr"` metadata.
- `tools/build_en_fr_content.py` only writes the curriculum and exercises; it
  must not overwrite these sheets.
- After editing a sheet, run:
  - `pytest -q tests/test_data.py`
  - the headless Godot tests if a Godot binary is available.

## Pack 1 — Beginner (u0) (DONE)

- [x] `l_debutant_alphabet` — all 26 letter names + accent/sound/silent-letter example words
- [x] `l_debutant_greetings` — greetings, introductions, origin/living phrases and dialogue extras
- [x] `l_debutant_pronouns_verbs` — pronouns, essential verb conjugations, `parler` and common `-er` verbs
- [x] `l_debutant_numbers` — numbers 0–1000, age and everyday number phrases
- [x] `l_debutant_sentences` — affirmative/negative sentences, question forms, question words and short answers
- [x] `l_debutant_gender_articles` — gender examples, definite/indefinite articles, plurals, gender clues and adjective agreement

## Pack 2 — The Basics: Gender, Number, Articles (u1) (DONE)

- [x] `l_genres` — gender examples, ending clues, people nouns and agreement examples
- [x] `l_pluriel` — regular/irregular plural forms, plural articles and adjective plurals
- [x] `l_articles_definis` — article forms, elision, general ideas, body parts and contractions
- [x] `l_articles_indefinis` — article forms, negation `de`, professions and “one”
- [x] `l_articles_partitifs_contractes` — partitive forms, quantities, negation and contracted articles

## Pack 3 — Nouns and Adjectives (u2) (DONE)

- [x] `l_adjectifs_accord` — all agreement tables, irregular forms and color examples
- [x] `l_adjectifs_placement` — post-noun, BAGS, meaning-changing and multi-adjective examples
- [x] `l_adjectifs_comparatifs` — structures, irregular comparatives and noun comparisons
- [x] `l_adjectifs_superlatifs` — formation, position, irregular forms and `de` examples

## Pack 4 — Pronouns (u3) (DONE)

- [x] `l_pronoms_personnels` — subject/stress pronoun tables, preposition/emphasis/comparison examples
- [x] `l_pronoms_objets` — direct/indirect pronoun tables, placement, negation and double-pronoun examples
- [x] `l_pronoms_possessifs` — adjective/pronoun tables, vowel forms and lesson examples
- [x] `l_pronoms_reflechis` — pronoun table, common verbs, negation, passé composé and meaning contrasts
- [x] `l_pronoms_relatifs` — `qui`/`que`/`où`/`dont` roles and lesson examples
- [x] `l_pronoms_demonstratifs` — adjective/pronoun tables, `-ci`/`-là` and relative-clause examples

## Pack 5 — Present-Tense Verbs (u4) (DONE)

- [x] `l_present_er` — `parler` endings, common `-er` verbs, spelling changes and questions
- [x] `l_present_ir` — `finir`/`vendre` endings, common `-ir`/`-re` verbs and examples
- [x] `l_present_irreguliers` — all essential/modal verbs plus key forms of the remaining irregular verbs
- [x] `l_imperatif` — regular/irregular/reflexive/negative imperatives and politeness examples
- [x] `l_verbes_pronominautes` — pronouns, `se lever`, common verbs, negation, passé composé and imperative

## Pack 6 — Past, Future and Sentence Building (u5–u7) (DONE)

- [x] `l_passe_compose` — auxiliary choices, participles, agreement, negation and time expressions
- [x] `l_imparfait` — endings, `être` stem, uses, contrast with passé composé and negation
- [x] `l_futur_proche` — `aller` + infinitive examples, negation, questions and time expressions
- [x] `l_futur_simple` — regular forms, irregular stems, uses, negation and contrast examples
- [x] `l_negation_questions` — negative expressions, question forms, word order, pronouns and adverbs
- [x] `l_prepositions_conjonctions` — prepositions, place forms, conjunctions and fixed expressions

## Pack 7 — Advanced Tenses, Modes, Quantities and Idioms (u8–u10) (DONE)

- [x] `l_passe_recent` — formation examples, negation, uses, contrast and time expressions
- [x] `l_plus_que_parfait` — `avoir`/`être` forms, uses, time words, negation and contrast
- [x] `l_conditionnel` — regular/irregular stems, uses, negation and conditional sentences
- [x] `l_subjonctif` — regular/irregular forms, triggers, examples and negation
- [x] `l_quantites` — partitives, quantity expressions, containers, negation and quantity adverbs
- [x] `l_idiomes_proverbes` — idioms, body idioms, proverbs and natural expressions

## Pack 8 — Pronunciation, Adverbs, Passive, Verb Forms (u11–u14) (DONE)

- [x] `l_prononciation_liaison` — liaison/elision examples, nasal words, silent letters and rhythm sentences
- [x] `l_adverbes` — formation, irregular/time/place/manner adverbs and placement examples
- [x] `l_nombres_dates_heures` — large numbers, ordinals, days, months, dates, time and time expressions
- [x] `l_voix_passive` — formation, tenses, agreement, `par`/`de` agents, passive vocabulary and examples
- [x] `l_discours_indirect` — tense shifts, reported questions/commands, time/place changes and examples
- [x] `l_gerondif_participe` — `-ant` forms, gerund/present participle examples, adjectives and expressions

## Pack 9 — Thematic Vocabulary (u15–u21) (DONE)

- [x] `l_nourriture` — meals, foods, drinks, restaurant phrases and quantities
- [x] `l_achats` — shops, clothes, sizes/colors, payment and shopping phrases
- [x] `l_voyages` — transport, tickets/stations, hotel, directions and examples
- [x] `l_travail` — jobs, workplace, work patterns/verbs, job search and examples
- [x] `l_famille` — immediate/extended family, in-laws, relationships and examples
- [x] `l_sante` — body parts, symptoms, doctor vocabulary, emergencies and examples
- [x] `l_meteo` — weather words, phrases, seasons, forecast items and examples
- [x] `l_loisirs` — sports, arts/culture, other leisure activities, verbs and examples
- [x] `l_technologie` — devices, internet, social media, verbs and expressions

## Pack 10 — Advanced Grammar and Structures (u22–u30) (DONE)

- [x] `l_pronoms_indefinis` — people/things/quantity pronouns, examples and negative use
- [x] `l_futur_anterieur` — `avoir`/`être` forms, usage, suppositions, time markers and contrast
- [x] `l_subjonctif_passe` — `avoir`/`être` forms, usage, concession and present/past contrast
- [x] `l_propositions_relatives` — `qui`/`que`/`dont`/`où`, `lequel` forms, contractions and `ce qui/que/dont`
- [x] `l_politesse_expressions` — polite basics, excuses, requests, everyday expressions and social phrases
- [x] `l_infinitif` — preposition + infinitive, periphrases, infinitive subjects/objects and patterns
- [x] `l_adjectifs_possessifs_demonstratifs` — possessive/demonstrative tables, examples and usage
- [x] `l_duree_temps` — `depuis`/`pendant`/`il y a`/`dans`/`en`/`pour` and time expressions
- [x] `l_pays_villes` — cities/feminine/masculine/plural countries, origin prepositions and examples
- [x] `l_conditionnel_passe` — `avoir`/`être` forms, unreal past, regrets, suppositions and patterns

## Pack 11 — Participles, Advanced Pronouns, Distinctions (u31–u35) (DONE)

- [x] `l_participe_passe` — regular/irregular participles, agreement rules, passive/adjective/reflexive uses
- [x] `l_pronoms_y_en` — `y`/`en` replacements, quantities, placement, infinitives and imperatives
- [x] `l_ordre_pronoms` — pronoun order, affirmative/negative imperatives, compound tenses and infinitives
- [x] `l_cest_il_est` — `c'est`/`ce sont`, `il est`, contrast cases and common phrases
- [x] `l_savoir_connaitre` — uses, present forms, contrast and expressions/examples
- [x] `l_bon_bien` — adjective/adverb uses, contrast, expressions, comparatives and examples
- [x] `l_temps_fois_journee` — `temps`/`fois`, jour/journée, an/année, soir/soirée, matin/matinée and expressions
- [x] `l_negation_avancee` — `ne...que`, `ne...ni...ni`, compound negation, `pas de` and literary forms
- [x] `l_interrogatifs` — `quel`, `lequel`, `qu'est-ce qui/que`, `si`, `aussi` and `non plus`

## Pack 12 — Literary Tenses, Register and Francophonie (u36–u43) (DONE)

- [x] `l_passe_simple` — regular/irregular forms, usage, imparfait contrast and passé composé contrast
- [x] `l_passe_anterieur` — `avoir`/`être` forms, usage, contrast, spoken/literary pairs and agreement
- [x] `l_imparfait_subjonctif` — regular/irregular forms, usage and literary/modern contrast
- [x] `l_faux_amis` — noun/adverb false friends, verbs, expressions and examples
- [x] `l_francais_familier` — dropped `ne`, `on`, contractions, slang, verlan and examples
- [x] `l_conventions_ecriture` — punctuation spacing, typography, formal/informal correspondence
- [x] `l_variantes_francophones` — numbers, vocabulary differences, pronunciation and regions
- [x] `l_vocabulaire_specialise` — education, housing/banking, environment, politics/media and examples

All 80 en→fr lesson sheets are now handcrafted.

## Lesson validation flow

The same generic flow as fr→de applies: after finishing lesson exercises, the
user validates the lesson sheet. Answers are stored in `Tracking` under the
lesson sheet id, so validated elements appear in the statistics page as
worked/mastered vocabulary. Lesson mastery combines exercise mastery and sheet
mastery.
