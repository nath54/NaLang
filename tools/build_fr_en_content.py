#!/usr/bin/env python3
"""Build the fr -> en curriculum and exercise banks from existing course texts.

The legacy English course texts already live under ``data/cours/fr_en/``.
This script:

- extracts French/English example pairs from those texts;
- uses curated fallback pairs for lessons whose texts are mostly tables or
  explanations;
- writes ``data/exercises/fr_en/<course>.json``;
- writes/updates ``data/curriculum/fr_en.json``.

Lesson vocabulary sheets are not generated here; they must be handcrafted in
later content packs.

Run from the repository root:

    python tools/build_fr_en_content.py
    python tools/build_fr_en_content.py --apply
"""

from __future__ import annotations

import argparse
import copy
import json
import re
from pathlib import Path

try:
    from fr_en_debutant_content import BEGINNER_LESSONS, BEGINNER_UNIT
    from fr_en_manual_pairs import EXTRA_MANUAL_PAIRS
except ModuleNotFoundError:  # when run as ``python -m tools.build_fr_en_content``
    from tools.fr_en_debutant_content import BEGINNER_LESSONS, BEGINNER_UNIT
    from tools.fr_en_manual_pairs import EXTRA_MANUAL_PAIRS

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "data"
COURSES = DATA / "cours" / "fr_en"
EXERCISES = DATA / "exercises" / "fr_en"
CURRICULUM = DATA / "curriculum" / "fr_en.json"

MAX_EXERCISES_PER_LESSON = 12

UNITS = [
    BEGINNER_UNIT,
    {
        "id": "u1_prononciation",
        "title": "Prononciation",
        "description": "Alphabet, accentuation, intonation, liaisons et sons anglais.",
    },
    {
        "id": "u2_nombres",
        "title": "Nombres et expressions",
        "description": "Nombres cardinaux, ordinaux, dates, heures et quantités.",
    },
    {
        "id": "u3_grammaire_bases",
        "title": "Grammaire — les bases",
        "description": "Articles, adjectifs, pronoms, questions, négation et construction de phrase.",
    },
    {
        "id": "u4_grammaire_avancee",
        "title": "Grammaire avancée",
        "description": "Adverbes, comparaisons, verbes irréguliers, phrasal verbs et voix passive.",
    },
    {
        "id": "u5_indicatif",
        "title": "Conjugaison — indicatif",
        "description": "Présent, temps du passé, futurs et aspects continus/perfects.",
    },
    {
        "id": "u6_conditionnels",
        "title": "Conditionnels",
        "description": "Zero, First, Second, Third et conditionnels mixtes.",
    },
    {
        "id": "u7_modes_et_formes",
        "title": "Modes et formes verbales",
        "description": "Impératif, infinitif, gérondif et participes.",
    },
    {
        "id": "u8_vocabulaire_et_registres",
        "title": "Vocabulaire, expressions et registres",
        "description": "Expressions idiomatiques, faux amis et registres de langue.",
    },
]

BEGINNER_LESSON_ROWS = [
    (
        BEGINNER_UNIT["id"],
        lesson["id"],
        lesson["title"],
        lesson["course"],
    )
    for lesson in BEGINNER_LESSONS
]
BEGINNER_EXERCISES = {
    lesson["id"]: {
        "schema": 1,
        "lesson": lesson["id"],
        "src": "fr",
        "dst": "en",
        "title": f"{lesson['title']} — exercices",
        "subtopics": lesson["subtopics"],
    }
    for lesson in BEGINNER_LESSONS
}

LESSONS = BEGINNER_LESSON_ROWS + [
    # u1 — prononciation
    ("u1_prononciation", "l_en_alphabet", "L'alphabet anglais", "Prononciation/Alphabet.txt"),
    ("u1_prononciation", "l_en_accentuation", "L'accentuation anglaise", "Prononciation/Accentuation.txt"),
    ("u1_prononciation", "l_en_intonation", "L'intonation", "Prononciation/Intonation.txt"),
    ("u1_prononciation", "l_en_liaisons", "Les liaisons", "Prononciation/Liaisons.txt"),
    ("u1_prononciation", "l_en_sons_consonantiques", "Les sons consonantiques", "Prononciation/Sons_Consonantiques.txt"),
    ("u1_prononciation", "l_en_sons_vocaliques", "Les sons vocaliques", "Prononciation/Sons_Vocaliques.txt"),
    # u2 — nombres
    ("u2_nombres", "l_en_nombres_cardinaux", "Les nombres cardinaux", "Nombres/Cardinaux.txt"),
    ("u2_nombres", "l_en_nombres_ordinaux", "Les nombres ordinaux", "Nombres/Ordinaux.txt"),
    ("u2_nombres", "l_en_dates_heures", "Les dates et les heures", "Nombres/Dates_et_Heures.txt"),
    ("u2_nombres", "l_en_expressions_quantite", "Les expressions de quantité", "Nombres/Expressions_de_quantite.txt"),
    # u3 — bases
    ("u3_grammaire_bases", "l_en_articles", "Les articles anglais", "Grammaire/Articles.txt"),
    ("u3_grammaire_bases", "l_en_adjectifs", "Les adjectifs anglais", "Grammaire/Adjectifs.txt"),
    ("u3_grammaire_bases", "l_en_pronoms_personnels", "Les pronoms personnels", "Grammaire/Pronoms_Personnels.txt"),
    ("u3_grammaire_bases", "l_en_pronoms_demonstratifs", "Les pronoms démonstratifs", "Grammaire/Pronoms_Demonstratifs.txt"),
    ("u3_grammaire_bases", "l_en_questions", "Les questions", "Grammaire/Questions.txt"),
    ("u3_grammaire_bases", "l_en_negation", "La négation", "Grammaire/Negation.txt"),
    ("u3_grammaire_bases", "l_en_conjonctions", "Les conjonctions", "Grammaire/Conjonctions.txt"),
    ("u3_grammaire_bases", "l_en_construction_phrase", "La construction de la phrase", "Grammaire/Construction_de_la_phrase.txt"),
    ("u3_grammaire_bases", "l_en_prepositions", "Les prépositions", "Grammaire/Prepositions.txt"),
    # u4 — grammaire avancée
    ("u4_grammaire_avancee", "l_en_adverbes", "Les adverbes", "Grammaire/Adverbes.txt"),
    ("u4_grammaire_avancee", "l_en_comparatifs_superlatifs", "Comparatifs et superlatifs", "Grammaire/Comparatifs_et_Superlatifs.txt"),
    ("u4_grammaire_avancee", "l_en_verbes_irreguliers", "Les verbes irréguliers", "Grammaire/Verbes_Irreguliers.txt"),
    ("u4_grammaire_avancee", "l_en_phrasal_verbs", "Les phrasal verbs", "Grammaire/Phrasal_Verbs.txt"),
    ("u4_grammaire_avancee", "l_en_voix_passive", "La voix passive", "Grammaire/Voix_Passive.txt"),
    # u5 — indicatif
    ("u5_indicatif", "l_en_present_simple", "Le présent simple", "Conjugaison/Indicatif/Present_Simple.txt"),
    ("u5_indicatif", "l_en_present_continuous", "Le présent continu", "Conjugaison/Indicatif/Present_Continuous.txt"),
    ("u5_indicatif", "l_en_present_perfect", "Le present perfect", "Conjugaison/Indicatif/Present_Perfect.txt"),
    ("u5_indicatif", "l_en_present_perfect_continuous", "Le present perfect continu", "Conjugaison/Indicatif/Present_Perfect_Continuous.txt"),
    ("u5_indicatif", "l_en_past_simple", "Le passé simple", "Conjugaison/Indicatif/Past_Simple.txt"),
    ("u5_indicatif", "l_en_past_continuous", "Le passé continu", "Conjugaison/Indicatif/Past_Continuous.txt"),
    ("u5_indicatif", "l_en_past_perfect", "Le past perfect", "Conjugaison/Indicatif/Past_Perfect.txt"),
    ("u5_indicatif", "l_en_past_perfect_continuous", "Le past perfect continu", "Conjugaison/Indicatif/Past_Perfect_Continuous.txt"),
    ("u5_indicatif", "l_en_future_simple", "Le futur simple", "Conjugaison/Indicatif/Future_Simple.txt"),
    ("u5_indicatif", "l_en_future_continuous", "Le futur continu", "Conjugaison/Indicatif/Future_Continuous.txt"),
    ("u5_indicatif", "l_en_future_perfect", "Le futur antérieur", "Conjugaison/Indicatif/Future_Perfect.txt"),
    ("u5_indicatif", "l_en_future_perfect_continuous", "Le futur antérieur continu", "Conjugaison/Indicatif/Future_Perfect_Continuous.txt"),
    # u6 — conditionnels
    ("u6_conditionnels", "l_en_zero_conditional", "Le zero conditional", "Conjugaison/Conditionnels/Zero_Conditional.txt"),
    ("u6_conditionnels", "l_en_first_conditional", "Le first conditional", "Conjugaison/Conditionnels/First_Conditional.txt"),
    ("u6_conditionnels", "l_en_second_conditional", "Le second conditional", "Conjugaison/Conditionnels/Second_Conditional.txt"),
    ("u6_conditionnels", "l_en_third_conditional", "Le third conditional", "Conjugaison/Conditionnels/Third_Conditional.txt"),
    ("u6_conditionnels", "l_en_mixed_conditionals", "Les conditionnels mixtes", "Conjugaison/Conditionnels/Mixed_Conditionals.txt"),
    # u7 — modes et formes
    ("u7_modes_et_formes", "l_en_imperatif", "L'impératif", "Conjugaison/Imperatif/Imperatif.txt"),
    ("u7_modes_et_formes", "l_en_infinitif", "L'infinitif", "Conjugaison/Formes/Infinitif.txt"),
    ("u7_modes_et_formes", "l_en_gerondif", "Le gérondif", "Conjugaison/Formes/Gerondif.txt"),
    ("u7_modes_et_formes", "l_en_participe_passe", "Le participe passé", "Conjugaison/Formes/Participe_Passe.txt"),
    ("u7_modes_et_formes", "l_en_participe_present", "Le participe présent", "Conjugaison/Formes/Participe_Present.txt"),
    # u8 — vocabulaire et registres
    ("u8_vocabulaire_et_registres", "l_en_expressions_idiomatiques", "Les expressions idiomatiques", "Vocabulaire_et_Expressions/Expressions_Idiomatiques.txt"),
    ("u8_vocabulaire_et_registres", "l_en_faux_amis", "Les faux amis", "Vocabulaire_et_Expressions/Faux_Amis.txt"),
    ("u8_vocabulaire_et_registres", "l_en_registres_de_langue", "Les registres de langue", "Vocabulaire_et_Expressions/Registres_de_Langue.txt"),
]

MANUAL_PAIRS: dict[str, list[tuple[str, str]]] = {
    "l_en_alphabet": [
        ("pomme", "apple"), ("ballon", "ball"), ("chat", "cat"), ("chien", "dog"),
        ("éléphant", "elephant"), ("poisson", "fish"), ("girafe", "giraffe"),
        ("maison", "house"), ("glace", "ice"), ("gelée", "jelly"),
        ("cerf-volant", "kite"), ("lion", "lion"), ("singe", "monkey"),
        ("nid", "nest"), ("orange", "orange"), ("crayon", "pencil"),
        ("reine", "queen"), ("lapin", "rabbit"), ("soleil", "sun"),
        ("tigre", "tiger"), ("parapluie", "umbrella"), ("violon", "violin"),
        ("fenêtre", "window"), ("xylophone", "xylophone"), ("jaune", "yellow"),
        ("zèbre", "zebra"),
    ],
    "l_en_questions": [
        ("Es-tu heureux ?", "Are you happy?"),
        ("Sait-elle nager ?", "Can she swim?"),
        ("Aimes-tu la pizza ?", "Do you like pizza?"),
        ("Est-il allé au magasin ?", "Did he go to the store?"),
        ("Qui es-tu ?", "Who are you?"),
        ("Qu'est-ce que c'est ?", "What is this?"),
        ("Où allons-nous ?", "Where are we going?"),
        ("Quand commence le film ?", "When does the movie start?"),
        ("Pourquoi es-tu en retard ?", "Why are you late?"),
        ("Comment fais-tu cela ?", "How do you do this?"),
        ("Que peux-tu voir ?", "What can you see?"),
        ("Où habite-t-elle ?", "Where does she live?"),
        ("Pourquoi m'as-tu appelé ?", "Why did you call me?"),
        ("Il pleut, n'est-ce pas ?", "It is raining, isn't it?"),
        ("Tu as fini, n'est-ce pas ?", "You have finished, haven't you?"),
    ],
    "l_en_construction_phrase": [
        ("Elle court.", "She runs."),
        ("Ils mangent.", "They eat."),
        ("Il lit un livre.", "He reads a book."),
        ("Ils courent rapidement.", "They run quickly."),
        ("Elle est assise sur la chaise.", "She sits on the chair."),
        ("Est-ce que tu manges ?", "Do you eat?"),
        ("Est-il ici ?", "Is he here?"),
        ("Est-ce qu'elle court ?", "Does she run?"),
        ("Ils ne mangent pas.", "They do not eat."),
        ("Je", "I"),
        ("Tu / Vous", "You"),
        ("Il / Elle", "He / She"),
        ("Nous", "We"),
        ("Ils / Elles", "They"),
    ],
    "l_en_phrasal_verbs": [
        ("tomber en panne", "break down"), ("se lever", "get up"),
        ("venir", "come over"), ("découvrir", "find out"),
        ("abandonner", "give up"), ("reporter", "put off"),
        ("éteindre", "turn off"), ("prendre soin de", "look after"),
        ("rendre (un devoir)", "hand in"), ("refuser", "turn down"),
        ("manquer de", "run out of"), ("installer", "set up"),
        ("décoller", "take off"), ("enlever (un vêtement)", "take off"),
    ],
}


MANUAL_PAIRS.update(EXTRA_MANUAL_PAIRS)


def strip_bbcode(text: str) -> str:
    return re.sub(r"\[/?[^\]]+\]", "", text).replace("\u00a0", " ")


def clean_text(text: str) -> str:
    cleaned = strip_bbcode(text)
    cleaned = re.sub(r"\s+", " ", cleaned).strip()
    cleaned = re.sub(r"^(?:Ex\s*:|Exemple\s*:|Example\s*:)\s*", "", cleaned, flags=re.IGNORECASE)
    cleaned = re.sub(r"^[•\-–—]\s*", "", cleaned)
    cleaned = re.sub(r"^\d+(?:\.\d+)*\s*[-–—]\s*", "", cleaned)
    cleaned = re.sub(r"\s*-\s*(COD|COI|sujet|objet)\s*$", "", cleaned, flags=re.IGNORECASE)
    # Remove duplicated trailing French gloss inside the target span.
    cleaned = re.sub(r"\s*\.?\s*\([^()]*\)\s*$", "", cleaned)
    return cleaned.strip().strip(" .,;:")


def valid_pair(source: str, target: str) -> tuple[str, str] | None:
    source = clean_text(source)
    target = clean_text(target)
    if not source or not target:
        return None
    if source.lower() == target.lower():
        return None
    if len(source) < 2 or len(target) < 2:
        return None
    if len(source) > 180 or len(target) > 180:
        return None
    for text in (source, target):
        if any(token in text for token in ("__________", "=>", "->", "→")):
            return None
        if "prononciation" in text.lower():
            return None
        if "exemple" in text.lower():
            return None
        if text.lower() in {"ex", "ex :", "ex:"}:
            return None
        if text.startswith("[") or text.endswith("]"):
            return None
    if "e.g." in source.lower() or "e.g." in target.lower():
        return None
    if source.count("(") != source.count(")") or target.count("(") != target.count(")"):
        return None
    return source, target


def extract_pairs(course_path: Path) -> list[tuple[str, str]]:
    text = course_path.read_text(encoding="utf-8")
    pairs: list[tuple[str, str]] = []

    def add(target: str, source: str) -> None:
        pair = valid_pair(source, target)
        if pair is not None and pair not in pairs:
            pairs.append(pair)

    for match in re.finditer(
        r"\[color=#?(?:0000FF|blue)\](.*?)\[/color\]\s*"
        r"\[color=#?(?:008000|green)\][\(\[]?(.*?)[\)\]]?\[/color\]",
        text,
        re.DOTALL | re.IGNORECASE,
    ):
        add(match.group(1), match.group(2))

    for match in re.finditer(
        r"\[color=#?(?:0000FF|blue)\](.*?)\[/color\]",
        text,
        re.DOTALL | re.IGNORECASE,
    ):
        inner = strip_bbcode(match.group(1)).strip()
        inline = re.match(
            r"^(?:Ex\s*:\s*)?(.*?)\s*\(([^()]*)\)\s*$",
            inner,
            re.DOTALL | re.IGNORECASE,
        )
        if inline:
            add(inline.group(1), inline.group(2))

    for block in re.findall(r"\[code\](.*?)\[/code\]", text, re.DOTALL | re.IGNORECASE):
        for raw_line in block.splitlines():
            line = raw_line.strip()
            if not line:
                continue
            match = re.search(
                r"^(.*?)\[color=#?(?:008000|green)\][\(\[]?(.*?)[\)\]]?\[/color\]",
                line,
                re.DOTALL | re.IGNORECASE,
            )
            if match:
                add(match.group(1), match.group(2))
                continue
            if "=" in line and "[color" not in line:
                left, right = line.split("=", 1)
                add(left, right)
    return pairs


def lesson_pairs(lesson_id: str, course: str) -> list[tuple[str, str]]:
    if lesson_id in MANUAL_PAIRS:
        pairs = []
        for source, target in MANUAL_PAIRS[lesson_id]:
            pair = valid_pair(source, target)
            if pair is not None and pair not in pairs:
                pairs.append(pair)
        return pairs
    course_path = COURSES / course
    if not course_path.is_file():
        raise SystemExit(f"missing course: {course_path}")
    return extract_pairs(course_path)


def make_exercise_file(lesson_id: str, title: str, course: str) -> dict:
    if lesson_id in BEGINNER_EXERCISES:
        payload = copy.deepcopy(BEGINNER_EXERCISES[lesson_id])
        for subtopic_index, subtopic in enumerate(
            payload["subtopics"],
            start=1,
        ):
            for exercise_index, exercise in enumerate(
                subtopic["exercises"],
                start=1,
            ):
                exercise["id"] = (
                    f"{lesson_id}_s{subtopic_index:02d}_ex{exercise_index:02d}"
                )
        return payload
    pairs = lesson_pairs(lesson_id, course)
    if not pairs:
        raise SystemExit(f"{lesson_id}: no usable French/English pairs")
    selected = pairs[:MAX_EXERCISES_PER_LESSON]
    exercises = []
    for index, (source, target) in enumerate(selected, start=1):
        exercises.append({
            "id": f"{lesson_id}_ex_{index:02d}",
            "type": "typing",
            "prompt": source,
            "answer": [target],
            "explanation": "Traduire en anglais.",
        })
    return {
        "schema": 1,
        "lesson": lesson_id,
        "src": "fr",
        "dst": "en",
        "title": f"{title} — exercices",
        "subtopics": [{
            "id": f"{lesson_id}_sub_01",
            "title": "Traductions et exemples",
            "exercises": exercises,
        }],
    }


def build_curriculum() -> dict:
    units_by_id = {
        unit["id"]: {
            "id": unit["id"],
            "title": unit["title"],
            "description": unit["description"],
            "lessons": [],
        }
        for unit in UNITS
    }
    previous_lesson_id = ""
    for unit_id, lesson_id, title, course in LESSONS:
        course_path = COURSES / course
        if not course_path.is_file():
            raise SystemExit(f"missing course: {course_path}")
        lesson = {
            "id": lesson_id,
            "title": title,
            "course": course,
            "exercises": Path(course).with_suffix(".json").as_posix(),
            "prerequisites": [previous_lesson_id] if previous_lesson_id else [],
        }
        sheet_path = DATA / "fiches" / f"lesson_fr_en_{lesson_id}.json"
        if sheet_path.is_file():
            lesson["sheet"] = sheet_path.name
        units_by_id[unit_id]["lessons"].append(lesson)
        previous_lesson_id = lesson_id
    return {
        "schema": 1,
        "src": "fr",
        "dst": "en",
        "units": [units_by_id[unit["id"]] for unit in UNITS],
    }


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true", help="write files")
    args = parser.parse_args()

    exercise_files: dict[str, dict] = {}
    for unit_id, lesson_id, title, course in LESSONS:
        del unit_id
        exercise_files[lesson_id] = make_exercise_file(lesson_id, title, course)

    curriculum = build_curriculum()
    print(f"{len(LESSONS)} lessons in {len(UNITS)} units")
    for unit_id, lesson_id, title, course in LESSONS:
        del unit_id, title
        if lesson_id in BEGINNER_EXERCISES:
            count = sum(
                len(subtopic["exercises"])
                for subtopic in BEGINNER_EXERCISES[lesson_id]["subtopics"]
            )
            print(f"  {lesson_id}: manual beginner exercises ({count})")
            continue
        pairs = lesson_pairs(lesson_id, course)
        print(f"  {lesson_id}: {len(pairs)} pairs, {min(len(pairs), MAX_EXERCISES_PER_LESSON)} exercises")

    if not args.apply:
        print("\nDry run. Use --apply to write files.")
        return 0

    for unit_id, lesson_id, title, course in LESSONS:
        del unit_id, title
        path = EXERCISES / Path(course).with_suffix(".json")
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(
            json.dumps(exercise_files[lesson_id], ensure_ascii=False, indent="\t") + "\n",
            encoding="utf-8",
        )

    CURRICULUM.parent.mkdir(parents=True, exist_ok=True)
    CURRICULUM.write_text(
        json.dumps(curriculum, ensure_ascii=False, indent="\t") + "\n",
        encoding="utf-8",
    )
    print(f"\nwrote {CURRICULUM.relative_to(ROOT)} and {len(LESSONS)} exercise files")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
