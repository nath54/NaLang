#!/usr/bin/env python3
"""Build the fr -> ko curriculum and exercise banks from existing course texts."""

from __future__ import annotations

import argparse
import copy
import json
import re
from pathlib import Path

try:
    from fr_kr_debutant_content import BEGINNER_LESSONS, BEGINNER_UNIT
    from fr_kr_manual_pairs import MANUAL_PAIRS
except ModuleNotFoundError:  # when run as ``python -m tools.build_fr_kr_content``
    from tools.fr_kr_debutant_content import BEGINNER_LESSONS, BEGINNER_UNIT
    from tools.fr_kr_manual_pairs import MANUAL_PAIRS

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "data"
COURSES = DATA / "cours" / "fr_kr"
EXERCISES = DATA / "exercises" / "fr_kr"
CURRICULUM = DATA / "curriculum" / "fr_kr.json"

MAX_EXERCISES_PER_LESSON = 12

UNITS = [
    BEGINNER_UNIT,
    {"id": "u1_alphabet_et_ecriture", "title": "Alphabet et écriture", "description": "Hangul, consonnes, voyelles, combinaisons et niveaux TOPIK."},
    {"id": "u2_prononciation", "title": "Prononciation", "description": "Sons de base et règles phonologiques."},
    {"id": "u3_grammaire_bases", "title": "Grammaire — les bases", "description": "Particules, ordre des mots, phrases simples et questions."},
    {"id": "u4_grammaire_avancee", "title": "Grammaire avancée", "description": "Comparaisons, causatives, passives, conditionnelles et temps."},
    {"id": "u5_parties_du_discours", "title": "Parties du discours", "description": "Adjectifs, adverbes, noms, numéraux, pronoms et verbes."},
    {"id": "u6_verbes_et_temps", "title": "Verbes et temps", "description": "Conjugaisons, modalités, politesse et structures spéciales."},
    {"id": "u7_expressions_et_culture", "title": "Expressions et culture", "description": "Culture coréenne, expressions courantes, onomatopées et proverbes."},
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
        "dst": "kr",
        "title": f"{lesson['title']} — exercices",
        "subtopics": lesson["subtopics"],
    }
    for lesson in BEGINNER_LESSONS
}

LESSONS = BEGINNER_LESSON_ROWS + [
    # u1 — alphabet et écriture
    ("u1_alphabet_et_ecriture", "l_kr_hangul_consonnes", "Les consonnes du Hangul", "Alphabet_et_Ecriture/Hangul/Consonnes.txt"),
    ("u1_alphabet_et_ecriture", "l_kr_hangul_voyelles", "Les voyelles du Hangul", "Alphabet_et_Ecriture/Hangul/Voyelles.txt"),
    ("u1_alphabet_et_ecriture", "l_kr_hangul_combinaisons", "Les combinaisons du Hangul", "Alphabet_et_Ecriture/Hangul/Combinaisons.txt"),
    ("u1_alphabet_et_ecriture", "l_kr_hangul_regles_ecriture", "Les règles d'écriture du Hangul", "Alphabet_et_Ecriture/Hangul/Regles_d_ecriture.txt"),
    ("u1_alphabet_et_ecriture", "l_kr_topik_i", "Niveau TOPIK I", "Alphabet_et_Ecriture/Niveaux/TOPIK_I.txt"),
    ("u1_alphabet_et_ecriture", "l_kr_topik_ii", "Niveau TOPIK II", "Alphabet_et_Ecriture/Niveaux/TOPIK_II.txt"),
    # u2 — prononciation
    ("u2_prononciation", "l_kr_prononciation_consonnes", "Les consonnes de base", "Prononciation/Sons_de_Base/Consonnes.txt"),
    ("u2_prononciation", "l_kr_prononciation_voyelles", "Les voyelles de base", "Prononciation/Sons_de_Base/Voyelles.txt"),
    ("u2_prononciation", "l_kr_assimilation", "L'assimilation", "Prononciation/Regles_Phonologiques/Assimilation.txt"),
    ("u2_prononciation", "l_kr_palatalisation", "La palatalisation", "Prononciation/Regles_Phonologiques/Palatalization.txt"),
    ("u2_prononciation", "l_kr_sons_difficiles", "Les sons difficiles", "Prononciation/Regles_Phonologiques/Sons_Difficiles.txt"),
    # u3 — grammaire de base
    ("u3_grammaire_bases", "l_kr_particule_sujet", "La particule de sujet 이/가", "Grammaire/Particules/Sujet_i_ga.txt"),
    ("u3_grammaire_bases", "l_kr_particule_theme", "La particule de thème 은/는", "Grammaire/Particules/Theme_eun_neun.txt"),
    ("u3_grammaire_bases", "l_kr_particule_objet", "La particule d'objet 을/를", "Grammaire/Particules/Objet_eul_reul.txt"),
    ("u3_grammaire_bases", "l_kr_particule_lieu", "La particule de lieu 에/에서", "Grammaire/Particules/Lieu_e_eseo.txt"),
    ("u3_grammaire_bases", "l_kr_ordre_des_mots", "L'ordre des mots", "Grammaire/Structure_de_Base/Ordre_des_Mots.txt"),
    ("u3_grammaire_bases", "l_kr_phrases_simples", "Les phrases simples", "Grammaire/Structure_de_Base/Phrases_Simples.txt"),
    ("u3_grammaire_bases", "l_kr_questions", "Les questions", "Grammaire/Structure_de_Base/Questions.txt"),
    # u4 — grammaire avancée
    ("u4_grammaire_avancee", "l_kr_comparaisons", "Les comparaisons", "Grammaire/Structures_Avancees/Comparaisons.txt"),
    ("u4_grammaire_avancee", "l_kr_causatives", "Les constructions causatives", "Grammaire/Structures_Avancees/Constructions_Causatives.txt"),
    ("u4_grammaire_avancee", "l_kr_passives", "Les constructions passives", "Grammaire/Structures_Avancees/Constructions_Passives.txt"),
    ("u4_grammaire_avancee", "l_kr_conditionnelles", "Les phrases conditionnelles", "Grammaire/Structures_Avancees/Phrases_Conditionnelles.txt"),
    ("u4_grammaire_avancee", "l_kr_aspect_progressif", "L'aspect progressif", "Grammaire/Temps_et_Aspect/Aspect_Progressif.txt"),
    ("u4_grammaire_avancee", "l_kr_present", "Le présent", "Grammaire/Temps_et_Aspect/Present.txt"),
    ("u4_grammaire_avancee", "l_kr_passe", "Le passé", "Grammaire/Temps_et_Aspect/Passe.txt"),
    ("u4_grammaire_avancee", "l_kr_futur", "Le futur", "Grammaire/Temps_et_Aspect/Futur.txt"),
    # u5 — parties du discours
    ("u5_parties_du_discours", "l_kr_adjectifs", "Les adjectifs", "Parties_du_Discours/Adjectifs.txt"),
    ("u5_parties_du_discours", "l_kr_adverbes", "Les adverbes", "Parties_du_Discours/Adverbes.txt"),
    ("u5_parties_du_discours", "l_kr_noms", "Les noms", "Parties_du_Discours/Noms.txt"),
    ("u5_parties_du_discours", "l_kr_numeraux", "Les numéraux", "Parties_du_Discours/Numeraux.txt"),
    ("u5_parties_du_discours", "l_kr_pronoms", "Les pronoms", "Parties_du_Discours/Pronoms.txt"),
    ("u5_parties_du_discours", "l_kr_verbes", "Les verbes", "Parties_du_Discours/Verbes.txt"),
    # u6 — verbes et temps
    ("u6_verbes_et_temps", "l_kr_verbes_reguliers", "Les verbes réguliers", "Verbes_et_Temps/Conjugaisons/Verbes_Reguliers.txt"),
    ("u6_verbes_et_temps", "l_kr_verbes_irreguliers", "Les verbes irréguliers", "Verbes_et_Temps/Conjugaisons/Verbes_Irreguliers.txt"),
    ("u6_verbes_et_temps", "l_kr_adjectifs_verbaux", "Les adjectifs verbaux", "Verbes_et_Temps/Conjugaisons/Adjectifs_Verbaux.txt"),
    ("u6_verbes_et_temps", "l_kr_capacite", "La capacité (을/ㄹ 수 있다)", "Verbes_et_Temps/Modalites/Capacite_su_issda.txt"),
    ("u6_verbes_et_temps", "l_kr_necessite", "La nécessité (야 되다)", "Verbes_et_Temps/Modalites/Necessite_ya_doeda.txt"),
    ("u6_verbes_et_temps", "l_kr_permission", "La permission (도 되다)", "Verbes_et_Temps/Modalites/Permission_do_doeda.txt"),
    ("u6_verbes_et_temps", "l_kr_possibilite", "La possibilité (으/ㄹ 수 있다)", "Verbes_et_Temps/Modalites/Possibilite_r_su_issda.txt"),
    ("u6_verbes_et_temps", "l_kr_forme_familiere", "La forme familière 아요/어요", "Verbes_et_Temps/Niveaux_de_Politesse/Forme_Familiere_ayo_eoyo.txt"),
    ("u6_verbes_et_temps", "l_kr_forme_honorifique", "La forme honorifique", "Verbes_et_Temps/Niveaux_de_Politesse/Forme_Honorifique.txt"),
    ("u6_verbes_et_temps", "l_kr_forme_intime", "La forme intime 아/어", "Verbes_et_Temps/Niveaux_de_Politesse/Forme_Intime_a_eo.txt"),
    ("u6_verbes_et_temps", "l_kr_forme_polie", "La forme polie ㅂ니다/습니다", "Verbes_et_Temps/Niveaux_de_Politesse/Forme_Polie_bnida_seubnida.txt"),
    ("u6_verbes_et_temps", "l_kr_constructions_go", "Les constructions en -고", "Verbes_et_Temps/Structures_Speciales/Constructions_en_go.txt"),
    ("u6_verbes_et_temps", "l_kr_constructions_seo", "Les constructions en -서", "Verbes_et_Temps/Structures_Speciales/Constructions_en_seo.txt"),
    ("u6_verbes_et_temps", "l_kr_verbes_composes", "Les verbes composés", "Verbes_et_Temps/Structures_Speciales/Verbes_Composes.txt"),
    # u7 — expressions et culture
    ("u7_expressions_et_culture", "l_kr_culture_etiquette", "L'étiquette coréenne", "Culture/etiquette.txt"),
    ("u7_expressions_et_culture", "l_kr_culture_fetes", "Les fêtes traditionnelles", "Culture/Fetes_Traditionnelles.txt"),
    ("u7_expressions_et_culture", "l_kr_culture_histoire", "Histoire de la langue coréenne", "Culture/Histoire_de_la_Langue.txt"),
    ("u7_expressions_et_culture", "l_kr_culture_kpop", "K-Pop et culture moderne", "Culture/K-Pop_et_Culture_Moderne.txt"),
    ("u7_expressions_et_culture", "l_kr_expressions_courantes", "Les expressions courantes", "Expressions_Idiomatiques/Expressions_Courantes.txt"),
    ("u7_expressions_et_culture", "l_kr_onomatopees", "Les onomatopées", "Expressions_Idiomatiques/Onomatopees.txt"),
    ("u7_expressions_et_culture", "l_kr_proverbes", "Les proverbes coréens", "Expressions_Idiomatiques/Proverbes.txt"),
]


def strip_bbcode(text: str) -> str:
    return re.sub(r"\[/?[^\]]+\]", "", text).replace("\u00a0", " ")


def clean_text(text: str) -> str:
    cleaned = strip_bbcode(text)
    cleaned = re.sub(r"\s+", " ", cleaned).strip()
    cleaned = re.sub(r"^(?:Ex\s*:|Exemple\s*:|Example\s*:)\s*", "", cleaned, flags=re.IGNORECASE)
    cleaned = re.sub(r"^[•\-–—]\s*", "", cleaned)
    cleaned = re.sub(r"^\d+(?:\.\d+)*\s*[-–—]\s*", "", cleaned)
    cleaned = re.sub(r"\s*-\s*(COD|COI|sujet|objet)\s*$", "", cleaned, flags=re.IGNORECASE)
    cleaned = re.sub(r"\s*\.?\s*\([^()]*\)\s*$", "", cleaned)
    return cleaned.strip().strip(" .,;:")


def valid_pair(source: str, target: str) -> tuple[str, str] | None:
    source = clean_text(source)
    target = clean_text(target)
    if not source or not target:
        return None
    if source.lower() == target.lower():
        return None
    if len(source) < 2 or len(target) < 1:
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
        raise SystemExit(f"{lesson_id}: no usable French/Korean pairs")
    selected = pairs[:MAX_EXERCISES_PER_LESSON]
    exercises = []
    for index, (source, target) in enumerate(selected, start=1):
        exercises.append({
            "id": f"{lesson_id}_ex_{index:02d}",
            "type": "typing",
            "prompt": source,
            "answer": [target],
            "explanation": "Traduire en coréen.",
        })
    return {
        "schema": 1,
        "lesson": lesson_id,
        "src": "fr",
        "dst": "kr",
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
        sheet_path = DATA / "fiches" / f"lesson_fr_kr_{lesson_id}.json"
        if sheet_path.is_file():
            lesson["sheet"] = sheet_path.name
        units_by_id[unit_id]["lessons"].append(lesson)
        previous_lesson_id = lesson_id
    return {
        "schema": 1,
        "src": "fr",
        "dst": "kr",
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
