#!/usr/bin/env python3
"""Build the fr -> es curriculum and exercise banks from existing course texts.

The legacy Spanish course texts already live under ``data/cours/fr_es/``.
This script:

- extracts French/Spanish example pairs from those texts;
- uses curated fallback pairs for grammar lessons whose texts are mostly tables;
- writes ``data/exercises/fr_es/<course>.json``;
- writes/updates ``data/curriculum/fr_es.json``.

Lesson vocabulary sheets are not generated here; they must be handcrafted in
later content packs.

Run from the repository root:

    python tools/build_fr_es_content.py
    python tools/build_fr_es_content.py --apply
"""

from __future__ import annotations

import argparse
import copy
import json
import re
from pathlib import Path

try:
    from fr_es_debutant_content import BEGINNER_LESSONS, BEGINNER_UNIT
except ModuleNotFoundError:  # when run as ``python -m tools.build_fr_es_content``
    from tools.fr_es_debutant_content import BEGINNER_LESSONS, BEGINNER_UNIT

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "data"
COURSES = DATA / "cours" / "fr_es"
EXERCISES = DATA / "exercises" / "fr_es"
CURRICULUM = DATA / "curriculum" / "fr_es.json"

MAX_EXERCISES_PER_LESSON = 12

UNITS = [
    BEGINNER_UNIT,
    {
        "id": "u1_prononciation",
        "title": "Prononciation",
        "description": "Alphabet, accentuation et sons spécifiques de l'espagnol.",
    },
    {
        "id": "u2_nombres",
        "title": "Nombres et quantités",
        "description": "Nombres cardinaux, ordinaux et expressions de quantité.",
    },
    {
        "id": "u3_grammaire_bases",
        "title": "Grammaire — les bases",
        "description": "Articles, adjectifs, pronoms, verbes, ser/estar, négation et questions.",
    },
    {
        "id": "u4_grammaire_avancee",
        "title": "Grammaire avancée",
        "description": "Adverbes, comparaisons, conjonctions, construction de phrase et prépositions.",
    },
    {
        "id": "u5_indicatif",
        "title": "Conjugaison — indicatif",
        "description": "Présent, temps du passé, futurs et conditionnels de l'indicatif.",
    },
    {
        "id": "u6_subjonctif",
        "title": "Conjugaison — subjonctif",
        "description": "Subjonctif présent, passé, imparfait, plus-que-parfait et futurs.",
    },
    {
        "id": "u7_modes_et_formes",
        "title": "Modes et formes verbales",
        "description": "Impératif, infinitif, gérondif et participes.",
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
        "dst": "es",
        "title": f"{lesson['title']} — exercices",
        "subtopics": lesson["subtopics"],
    }
    for lesson in BEGINNER_LESSONS
}

LESSONS = BEGINNER_LESSON_ROWS + [
    # u1 — prononciation
    ("u1_prononciation", "l_es_alphabet", "L'alphabet espagnol", "Prononciation/Alphabet.txt"),
    ("u1_prononciation", "l_es_accentuation", "L'accentuation espagnole", "Prononciation/Accentuation.txt"),
    ("u1_prononciation", "l_es_sons_specifiques", "Les sons spécifiques de l'espagnol", "Prononciation/Sons_Specifiques.txt"),
    # u2 — nombres
    ("u2_nombres", "l_es_nombres_cardinaux", "Les nombres cardinaux", "Nombres/Cardinaux.txt"),
    ("u2_nombres", "l_es_nombres_ordinaux", "Les nombres ordinaux", "Nombres/Ordinaux.txt"),
    ("u2_nombres", "l_es_expressions_quantite", "Les expressions de quantité", "Nombres/Expressions_de_quantite.txt"),
    # u3 — bases
    ("u3_grammaire_bases", "l_es_articles", "Les articles espagnols", "Grammaire/Articles.txt"),
    ("u3_grammaire_bases", "l_es_adjectifs", "Les adjectifs espagnols", "Grammaire/Adjectifs.txt"),
    ("u3_grammaire_bases", "l_es_pronoms_personnels", "Les pronoms personnels", "Grammaire/Pronoms_Personnels.txt"),
    ("u3_grammaire_bases", "l_es_pronoms_demonstratifs", "Les pronoms démonstratifs", "Grammaire/Pronoms_Demonstratifs.txt"),
    ("u3_grammaire_bases", "l_es_verbes", "Les verbes espagnols", "Grammaire/Verbes.txt"),
    ("u3_grammaire_bases", "l_es_ser_estar", "Ser vs Estar", "Grammaire/Ser_vs_Estar.txt"),
    ("u3_grammaire_bases", "l_es_negation", "La négation", "Grammaire/Negation.txt"),
    ("u3_grammaire_bases", "l_es_questions", "Les questions", "Grammaire/Questions.txt"),
    # u4 — grammaire avancée
    ("u4_grammaire_avancee", "l_es_adverbes", "Les adverbes", "Grammaire/Adverbes.txt"),
    ("u4_grammaire_avancee", "l_es_comparatifs_superlatifs", "Comparatifs et superlatifs", "Grammaire/Comparatifs_et_Superlatifs.txt"),
    ("u4_grammaire_avancee", "l_es_conjonctions", "Les conjonctions", "Grammaire/Conjonctions.txt"),
    ("u4_grammaire_avancee", "l_es_construction_phrase", "La construction de la phrase", "Grammaire/Construction_de_la_phrase.txt"),
    ("u4_grammaire_avancee", "l_es_prepositions", "Les prépositions", "Grammaire/Prepositions.txt"),
    ("u4_grammaire_avancee", "l_es_por_para", "Por vs Para", "Grammaire/Por_vs_Para.txt"),
    # u5 — indicatif
    ("u5_indicatif", "l_es_present", "Le présent de l'indicatif", "Conjugaison/Indicatif/Present.txt"),
    ("u5_indicatif", "l_es_imparfait", "L'imparfait de l'indicatif", "Conjugaison/Indicatif/Imparfait.txt"),
    ("u5_indicatif", "l_es_passe_compose", "Le passé composé de l'indicatif", "Conjugaison/Indicatif/Passe_Compose.txt"),
    ("u5_indicatif", "l_es_passe_simple", "Le passé simple de l'indicatif", "Conjugaison/Indicatif/Passe_Simple.txt"),
    ("u5_indicatif", "l_es_plus_que_parfait", "Le plus-que-parfait de l'indicatif", "Conjugaison/Indicatif/Plus_Que_Parfait.txt"),
    ("u5_indicatif", "l_es_futur_simple", "Le futur simple de l'indicatif", "Conjugaison/Indicatif/Futur_Simple.txt"),
    ("u5_indicatif", "l_es_futur_anterieur", "Le futur antérieur de l'indicatif", "Conjugaison/Indicatif/Futur_Anterieur.txt"),
    ("u5_indicatif", "l_es_conditionnel_present", "Le conditionnel présent", "Conjugaison/Indicatif/Conditionnel_Present.txt"),
    ("u5_indicatif", "l_es_conditionnel_passe", "Le conditionnel passé", "Conjugaison/Indicatif/Conditionnel_Passe.txt"),
    # u6 — subjonctif
    ("u6_subjonctif", "l_es_subjonctif_present", "Le présent du subjonctif", "Conjugaison/Subjonctif/Present.txt"),
    ("u6_subjonctif", "l_es_subjonctif_passe", "Le passé du subjonctif", "Conjugaison/Subjonctif/Passe.txt"),
    ("u6_subjonctif", "l_es_subjonctif_imparfait", "L'imparfait du subjonctif", "Conjugaison/Subjonctif/Imparfait.txt"),
    ("u6_subjonctif", "l_es_subjonctif_plus_que_parfait", "Le plus-que-parfait du subjonctif", "Conjugaison/Subjonctif/Plus_Que_Parfait.txt"),
    ("u6_subjonctif", "l_es_subjonctif_futur", "Le futur du subjonctif", "Conjugaison/Subjonctif/Futur.txt"),
    ("u6_subjonctif", "l_es_subjonctif_futur_anterieur", "Le futur antérieur du subjonctif", "Conjugaison/Subjonctif/Futur_Anterieur.txt"),
    # u7 — modes et formes
    ("u7_modes_et_formes", "l_es_imperatif", "L'impératif", "Conjugaison/Imperatif/Imperatif.txt"),
    ("u7_modes_et_formes", "l_es_infinitif", "L'infinitif", "Conjugaison/Formes/Infinitif.txt"),
    ("u7_modes_et_formes", "l_es_gerondif", "Le gérondif", "Conjugaison/Formes/Le_Gerondif.txt"),
    ("u7_modes_et_formes", "l_es_participe_passe", "Le participe passé", "Conjugaison/Formes/Participe_Passe.txt"),
    ("u7_modes_et_formes", "l_es_participe_present", "Le participe présent", "Conjugaison/Formes/Participe_Present.txt"),
]

# Curated pairs for lessons whose source texts are mostly grammar tables or
# have too few complete French/Spanish example pairs.
MANUAL_PAIRS: dict[str, list[tuple[str, str]]] = {
    "l_es_construction_phrase": [
        ("Marie mange une pomme.", "María come una manzana."),
        ("Le garçon lit un livre.", "El niño lee un libro."),
        ("Je veux voir un film.", "Quiero ver una película."),
        ("Nous sommes allés au cinéma.", "Fuimos al cine."),
        ("Elle est à la maison.", "Ella está en casa."),
        ("Il parle espagnol.", "Él habla español."),
        ("Ils habitent à Madrid.", "Ellos viven en Madrid."),
        ("Demain, nous irons à la plage.", "Mañana iremos a la playa."),
    ],
    "l_es_imperatif": [
        ("Viens ici.", "Ven aquí."),
        ("Parle plus lentement.", "Habla más despacio."),
        ("Parlez plus lentement.", "Hablen más despacio."),
        ("Mangeons ensemble.", "Comamos juntos."),
        ("Ne fume pas ici.", "No fumes aquí."),
        ("Ne fumez pas ici.", "No fumen aquí."),
        ("Lève-toi tôt.", "Levántate temprano."),
    ],
    "l_es_infinitif": [
        ("parler", "hablar"),
        ("manger", "comer"),
        ("vivre", "vivir"),
        ("Je veux apprendre l'espagnol.", "Quiero aprender español."),
        ("Il faut étudier.", "Hay que estudiar."),
        ("Après avoir mangé, nous partirons.", "Después de comer, nos iremos."),
        ("Avant de partir, appelle-moi.", "Antes de irte, llámame."),
    ],
    "l_es_gerondif": [
        ("en parlant", "hablando"),
        ("en mangeant", "comiendo"),
        ("en vivant", "viviendo"),
        ("Je suis en train de lire.", "Estoy leyendo."),
        ("Elle est en train de manger.", "Ella está comiendo."),
        ("Nous sommes en train d'étudier.", "Estamos estudiando."),
        ("Il est en train de dormir.", "Él está durmiendo."),
    ],
    "l_es_participe_passe": [
        ("parlé", "hablado"),
        ("mangé", "comido"),
        ("vécu", "vivido"),
        ("J'ai parlé avec María.", "He hablado con María."),
        ("Nous avons mangé à midi.", "Hemos comido al mediodía."),
        ("Ils sont partis hier.", "Se fueron ayer."),
        ("Elle est arrivée tôt.", "Ella llegó temprano."),
    ],
    "l_es_participe_present": [
        ("parlant", "hablando"),
        ("mangeant", "comiendo"),
        ("vivant", "viviendo"),
        ("étant", "siendo"),
        ("ayant", "habiendo"),
        ("En arrivant, il a vu le professeur.", "Al llegar, vio al profesor."),
        ("En marchant, elle écoute de la musique.", "Caminando, ella escucha música."),
    ],
    "l_es_passe_compose": [
        ("J'ai étudié l'espagnol.", "He estudiado español."),
        ("Nous avons vu un film.", "Hemos visto una película."),
        ("Ils sont arrivés ce matin.", "Han llegado esta mañana."),
        ("Elle a écrit une lettre.", "Ella ha escrito una carta."),
        ("Cette semaine, Pablo a commencé un régime végétarien.", "Esta semana, Pablo ha empezado una dieta vegetariana."),
        ("Mon petit frère est né il y a quelques jours.", "Mi hermano pequeño ha nacido hace unos días."),
    ],
    "l_es_passe_simple": [
        ("Il parla longtemps.", "Habló mucho tiempo."),
        ("Nous mangeâmes ensemble.", "Comimos juntos."),
        ("Elle finit son devoir.", "Ella terminó su tarea."),
        ("Ils partirent hier.", "Se fueron ayer."),
        ("Valentina et Lucas jouèrent aux échecs hier soir.", "Valentina y Lucas jugaron ajedrez anoche."),
    ],
    "l_es_plus_que_parfait": [
        ("J'avais déjà mangé.", "Ya había comido."),
        ("Il était parti avant nous.", "Se había ido antes que nosotros."),
        ("Nous avions étudié.", "Habíamos estudiado."),
        ("Elle avait fini son travail.", "Ella había terminado su trabajo."),
        ("Paula avait beaucoup pleuré pendant le déménagement.", "Paula había llorado mucho durante la mudanza."),
    ],
    "l_es_futur_anterieur": [
        ("Quand tu arriveras, j'aurai déjà mangé.", "Cuando llegues, ya habré comido."),
        ("Dans une heure, il sera parti.", "En una hora, se habrá ido."),
        ("Avant demain, nous aurons fini.", "Antes de mañana, habremos terminado."),
        ("Tu auras reçu mon message.", "Habrás recibido mi mensaje."),
        ("Il aura probablement oublié ses affaires.", "Probablemente habrá olvidado sus cosas."),
    ],
    "l_es_futur_simple": [
        ("Je parlerai avec elle demain.", "Hablaré con ella mañana."),
        ("Nous irons au parc.", "Iremos al parque."),
        ("Ils finiront leur travail.", "Terminarán su trabajo."),
        ("Tu seras content.", "Estarás contento."),
        ("Demain je mangerai des churros.", "Mañana comeré churros."),
        ("Bianca ne pourra pas finir ses devoirs demain.", "Bianca no podrá terminar su tarea mañana."),
    ],
    "l_es_conditionnel_passe": [
        ("J'aurais étudié davantage.", "Habría estudiado más."),
        ("Nous serions partis plus tôt.", "Habríamos salido antes."),
        ("Elle aurait voulu venir.", "Ella habría querido venir."),
        ("Nous aurions pu être plus attentifs en classe.", "Habríamos podido estar más atentos en clase."),
    ],
    "l_es_subjonctif_passe": [
        ("J'espère que tu aies réussi.", "Espero que hayas aprobado."),
        ("Il doute que nous soyons arrivés.", "Duda que hayamos llegado."),
        ("Bien qu'elle soit partie.", "Aunque ella se haya ido."),
        ("Je ne crois pas qu'il ait menti.", "No creo que haya mentido."),
        ("Il espère que tout se soit bien passé.", "Espera que todo haya ido bien."),
    ],
    "l_es_subjonctif_plus_que_parfait": [
        ("Bien qu'il eût mangé.", "Aunque hubiera comido."),
        ("Je ne pensais pas qu'elle fût arrivée.", "No pensaba que ella hubiera llegado."),
        ("Si j'avais su, je serais venu.", "Si lo hubiera sabido, habría venido."),
        ("Il aurait aimé que tu aies envoyé une carte.", "Le habría gustado que hubieras mandado una postal."),
    ],
    "l_es_subjonctif_futur_anterieur": [
        ("Quand il sera arrivé, nous partirons.", "Cuando haya llegado, nos iremos."),
        ("Dès que tu auras fini, appelle-moi.", "En cuanto hayas terminado, llámame."),
        ("Lorsque nous aurons mangé, nous sortirons.", "Cuando hayamos comido, saldremos."),
        ("Quand elle aura compris, elle répondra.", "Cuando haya entendido, responderá."),
    ],
}


def strip_bbcode(text: str) -> str:
    text = re.sub(r"\[/?[^\]]+\]", "", text)
    return text.replace("\u00a0", " ")


def clean_text(text: str) -> str:
    cleaned = strip_bbcode(text)
    cleaned = re.sub(r"\s+", " ", cleaned).strip()
    cleaned = re.sub(r"^(?:Ex\s*:|Exemple\s*:)\s*", "", cleaned, flags=re.IGNORECASE)
    cleaned = re.sub(r"^[•\-–—]\s*", "", cleaned)
    cleaned = re.sub(r"^\d+(?:\.\d+)*\s*[-–—]\s*", "", cleaned)
    cleaned = re.sub(r"\s*-\s*(COD|COI|sujet|objet)\s*$", "", cleaned, flags=re.IGNORECASE)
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

    # Adjacent blue/green spans: target (Spanish) followed by source (French).
    for match in re.finditer(
        r"\[color=#?(?:0000FF|blue)\](.*?)\[/color\]\s*"
        r"\[color=#?(?:008000|green)\][\(\[]?(.*?)[\)\]]?\[/color\]",
        text,
        re.DOTALL | re.IGNORECASE,
    ):
        add(match.group(1), match.group(2))

    # Blue spans containing "Spanish (French)" examples.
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

    # Lines in code blocks ending with a green French gloss.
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
                if not re.search(
                    r"\b(yo|tu|él|ella|nosotros|vosotros|ellos|ellas|usted|ustedes)\b",
                    left.lower(),
                ):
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
        raise SystemExit(f"{lesson_id}: no usable French/Spanish pairs")
    selected = pairs[:MAX_EXERCISES_PER_LESSON]
    exercises = []
    for index, (source, target) in enumerate(selected, start=1):
        exercises.append({
            "id": f"{lesson_id}_ex_{index:02d}",
            "type": "typing",
            "prompt": source,
            "answer": [target],
            "explanation": "Traduire en espagnol.",
        })
    return {
        "schema": 1,
        "lesson": lesson_id,
        "src": "fr",
        "dst": "es",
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
        sheet_path = DATA / "fiches" / f"lesson_fr_es_{lesson_id}.json"
        if sheet_path.is_file():
            lesson["sheet"] = sheet_path.name
        units_by_id[unit_id]["lessons"].append(lesson)
        previous_lesson_id = lesson_id
    return {
        "schema": 1,
        "src": "fr",
        "dst": "es",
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
