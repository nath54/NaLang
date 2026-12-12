# TODO — en → fr course

> Roadmap for the English → French learning path.
>
> The goal is a course comparable to the existing `fr → de` path: a curriculum manifest,
> BBCode lessons, exercise banks, and one vocabulary sheet per lesson.

## Legend

- `[x]` done
- `[ ]` to do
- **P0** blocking for the first usable version
- **P1** important for parity with `fr → de`
- **P2** polish / later extension

---

## Phase 0 — scaffolding

- [x] Create the en→fr roadmap document (this file).
- [x] Generalize `tests/test_data.py` so every `<src>_<dst>` pair is validated, not only
      `fr_de`.
- [x] Add `en_fr` to the test coverage and README language section.
- [x] Verify that the course explorer and roadmap load `data/cours/en_fr/` and
      `data/curriculum/en_fr.json` without code changes (same layout and manifest schema as
      `fr_de`; validated by the data tests).

## Phase 1 — beginner unit (`u0_debutant`) — P0

Target: six lessons that can be used immediately by an English-speaking beginner.

- [x] `l_debutant_alphabet` — French alphabet, accents, and pronunciation.
- [x] `l_debutant_greetings` — greetings, introductions, `tu` vs `vous`.
- [x] `l_debutant_pronouns_verbs` — subject pronouns and `être`, `avoir`, `aller`, `faire`.
- [x] `l_debutant_numbers` — numbers 0–1000 and talking about age.
- [x] `l_debutant_sentences` — simple sentences, negation, and questions.
- [x] `l_debutant_gender_articles` — masculine/feminine and basic articles.
- [x] Write the six course texts under `data/cours/en_fr/Debutant/`.
- [x] Write matching exercise banks under `data/exercises/en_fr/Debutant/`.
- [x] Create `data/curriculum/en_fr.json` with unit `u0_debutant`.
- [x] Generate `data/fiches/lesson_en_fr_*.json` sheets with `en`/`fr` elements.
- [x] Run `python -m pytest tests -q` and `python data/verify_errors.py`.
- [ ] Run a Godot headless smoke test (Godot is not installed on the current PATH).

## Phase 2 — core grammar — P1

- [x] Gender and plural rules (`u1_bases`).
- [x] Definite, indefinite, partitive, and contracted articles (`u1_bases`).
- [x] Adjective agreement, placement, comparatives, and superlatives (`u2_noms_adjectifs`).
- [x] Subject, object, possessive, reflexive, relative, and demonstrative pronouns
      (`u3_pronoms`).
- [x] Present tense of regular `-er`, `-ir`, `-re` verbs and common irregular verbs
      (`u4_verbes_present`).
- [x] Imperative and pronominal verbs (`u4_verbes_present`).

## Phase 3 — tenses and advanced grammar — P1

- [x] Passé composé and agreement of the past participle.
- [x] Imparfait.
- [x] Passé récent.
- [x] Futur simple and futur proche.
- [x] Plus-que-parfait, conditionnel, and subjonctif.
- [x] Negation, question formation, and word order.
- [x] Prepositions, conjunctions, and relative clauses.
- [x] Numbers and quantities.
- [x] Idioms and proverbs.
- [x] Pronunciation and liaison.

## Phase 4 — parity and polish — P2

- [x] Reach a roadmap comparable to `fr → de` in lesson count: 72 French-relevant lessons
      in 35 units (units are smaller and thematic compared with `fr_de`).
- [x] Add core thematic vocabulary lessons (food, travel, work, family, health, shopping).
- [x] Add additional thematic vocabulary lessons (weather, hobbies, technology).
- [x] Add remaining advanced grammar: indefinite pronouns, future antérieur, subjonctif passé,
      advanced relative clauses, conditionnel passé, and participe passé.
- [x] Add French-specific distinctions: y/en, pronoun order, c'est vs il est,
      savoir vs connaître, temps/fois and duration nouns, bon vs bien, advanced negation,
      and interrogative words.
- [ ] Add literary tenses: passé simple, passé antérieur, and imparfait du subjonctif.
- [ ] Add faux amis, informal/spoken register, and French writing conventions.
- [ ] Add francophone variants and specialized vocabulary (education, housing, banking,
      environment, politics, media).
- [x] Confirm early en/fr vocabulary sheets: the existing base sheets already include
      English and French, and every lesson now has its own generated sheet.
- [x] Update `README.md` with the en→fr course.
- [ ] Add screenshots or a short walkthrough if useful.

---

## Commands

```bash
# Validate shipped data
python -m pytest tests -q
python data/verify_errors.py

# Regenerate the en→fr curriculum, exercises, and sheets
python tools/build_en_fr_content.py --apply

# Headless Godot smoke test
godot --headless --path . --quit
```
