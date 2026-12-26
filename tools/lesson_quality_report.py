#!/usr/bin/env python3
"""Evaluate the quality of every curriculum lesson and write inspection reports.

This is a read-only analysis tool for data/, docs/dev/ and build/: it never
modifies lessons, sheets or exercises. It combines structural heuristics
(explanatory prose, examples, structure, sheets, exercises) into a 0-100
quality score so bad/generated lessons can be prioritised for manual fixes.

Usage:
    python tools/lesson_quality_report.py
    python tools/lesson_quality_report.py --pair fr_it
"""

from __future__ import annotations

import argparse
import csv
import json
import re
import statistics
import unicodedata
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
TAG_RE = re.compile(r"\[[^\]]*\]")
CODE_RE = re.compile(r"\[code\](.*?)\[/code\]", re.S | re.I)
TITLE_RE = re.compile(r"\[font_size=30\](.*?)\[/font_size\]", re.S | re.I)
SECTION_RE = re.compile(r"\[font_size=24\](.*?)\[/font_size\]", re.S | re.I)
CENTER_SECTION_RE = re.compile(r"\[center\]\[b\]--.*?--\[/b\]\[/center\]", re.S | re.I)
KEY_BLOCK_RE = re.compile(r"\[font_size=20\].*$", re.S | re.I)
HEADING_RE = re.compile(r"\[font_size=(?:30|24|20)\](.*?)\[/font_size\]", re.S | re.I)
WORD_RE = re.compile(r"[A-Za-zÀ-ÖØ-öø-ÿ0-9\u00C0-\u024F']+")
INLINE_EXAMPLE_RE = re.compile(r"\bEx(?:emple)?\s*:", re.I)

ARTICLES = {
    "le", "la", "les", "un", "une", "des", "du", "au", "aux", "de",
    "the", "a", "an",
    "der", "die", "das", "den", "dem", "ein", "eine", "einen", "einem",
    "einer", "eines",
    "el", "los", "las", "unos", "unas",
    "il", "lo", "i", "gli", "uno",
}


def plain(text: str) -> str:
    return re.sub(r"\s+", " ", TAG_RE.sub(" ", text)).strip()


def visible_words(text: str) -> list[str]:
    return WORD_RE.findall(plain(text))


def normalize(text: str) -> str:
    value = plain(text).lower()
    value = unicodedata.normalize("NFKD", value)
    value = "".join(c for c in value if not unicodedata.combining(c))
    value = re.sub(
        r"[^a-z0-9\u00C0-\u024F\u3040-\u30ff\u4e00-\u9fff\uac00-\ud7af]+",
        " ",
        value,
    )
    return re.sub(r"\s+", " ", value).strip()


def strip_leading_article(normalized: str) -> str:
    parts = normalized.split()
    if len(parts) > 1 and parts[0] in ARTICLES:
        return " ".join(parts[1:])
    return normalized


def find_sheets(root: Path) -> dict[str, Path]:
    return {path.name: path for path in (root / "data" / "fiches").rglob("*.json")}


def analyze_lesson(
    root: Path,
    pair: str,
    unit_title: str,
    lesson: dict,
    sheet_map: dict[str, Path],
) -> dict:
    src, dst = pair.split("_", 1)
    course_rel = str(lesson.get("course", ""))
    course_path = root / "data" / "cours" / pair / course_rel
    text = course_path.read_text(encoding="utf-8") if course_path.is_file() else ""

    code_blocks = CODE_RE.findall(text)
    text_no_code = CODE_RE.sub(" ", text)

    title_match = TITLE_RE.search(text_no_code)
    title_text = plain(title_match.group(1)) if title_match else ""
    del title_text

    # Intro: after title until the first real section heading.
    section_matches = list(SECTION_RE.finditer(text_no_code))
    center_sections = list(CENTER_SECTION_RE.finditer(text_no_code))
    first_section_pos = [m.start() for m in section_matches + center_sections]
    intro_raw = (
        text_no_code[: min(first_section_pos)]
        if first_section_pos
        else text_no_code
    )
    intro_raw = TITLE_RE.sub(" ", intro_raw)
    intro_words = visible_words(intro_raw)

    # Body prose: remove code, headings and the final key-points summary.
    key_match = KEY_BLOCK_RE.search(text_no_code)
    key_text = plain(key_match.group(0)) if key_match else ""
    body_raw = text_no_code
    if key_match:
        body_raw = body_raw[: key_match.start()] + " " + body_raw[key_match.end() :]
    body_raw = HEADING_RE.sub(" ", body_raw)
    body_text = plain(body_raw)
    if not key_match:
        fallback = re.search(
            r"(Points cl[ée]s|Wichtige Erkenntnisse|Key takeaways|Puntos clave|重要|핵심).*$",
            body_text,
            re.S | re.I,
        )
        if fallback:
            key_text = fallback.group(0)
            body_text = body_text[: fallback.start()]
    body_words = WORD_RE.findall(body_text)
    body_sentences = [
        sentence.strip()
        for sentence in re.split(r"[.!?]+", body_text)
        if len(WORD_RE.findall(sentence)) >= 4
    ]

    all_words = visible_words(text)
    code_lines: list[str] = []
    translated_code_lines = 0
    for code_block in code_blocks:
        for line in code_block.splitlines():
            stripped = line.strip()
            if not stripped:
                continue
            code_lines.append(stripped)
            if "[color=#008000]" in stripped or re.search(
                r"\([^)]*\)",
                plain(stripped),
            ):
                translated_code_lines += 1
    inline_examples = len(INLINE_EXAMPLE_RE.findall(plain(text_no_code)))
    example_count = translated_code_lines + inline_examples
    section_count = len(section_matches) + len(center_sections)

    # Lesson sheet.
    sheet_elems = 0
    sheet_alignment = 0.0
    sheet_duplicates = 0
    sheet_path = sheet_map.get(str(lesson.get("sheet", "")))
    if sheet_path is not None:
        sheet_data = json.loads(sheet_path.read_text(encoding="utf-8"))
        elements = sheet_data.get("elements", {})
        if isinstance(elements, dict):
            sheet_elems = len(elements)
            seen: set[tuple[str, ...]] = set()
            matched = 0
            normalized_course = normalize(text)
            for element in elements.values():
                if not isinstance(element, dict):
                    continue
                values: list[str] = []
                for lang in (src, dst):
                    raw = element.get(lang, [])
                    if isinstance(raw, list):
                        values.extend(str(item) for item in raw)
                if not values:
                    continue
                key = tuple(sorted(normalize(item) for item in values))
                if key in seen:
                    sheet_duplicates += 1
                seen.add(key)
                for value in values:
                    nv = normalize(value)
                    if not nv:
                        continue
                    if nv in normalized_course or strip_leading_article(nv) in normalized_course:
                        matched += 1
                        break
            if sheet_elems:
                sheet_alignment = matched / float(sheet_elems)

    # Exercises.
    exercises = 0
    subtopics = 0
    exercise_explanations = 0
    invalid_exercises = 0
    prompt_duplicates = 0
    choice_duplicates = 0
    exercise_types: Counter[str] = Counter()
    prompts: list[str] = []
    exercise_rel = str(lesson.get("exercises", ""))
    exercise_path = root / "data" / "exercises" / pair / exercise_rel
    if exercise_rel and exercise_path.is_file():
        exercise_data = json.loads(exercise_path.read_text(encoding="utf-8"))
        raw_subtopics = exercise_data.get("subtopics", [])
        if isinstance(raw_subtopics, list):
            subtopics = len(raw_subtopics)
            for subtopic in raw_subtopics:
                if not isinstance(subtopic, dict):
                    continue
                raw_exercises = subtopic.get("exercises", [])
                if not isinstance(raw_exercises, list):
                    continue
                for exercise in raw_exercises:
                    if not isinstance(exercise, dict):
                        continue
                    exercises += 1
                    ex_type = str(exercise.get("type", "?"))
                    exercise_types[ex_type] += 1
                    if str(exercise.get("explanation", "")).strip():
                        exercise_explanations += 1
                    prompts.append(normalize(str(exercise.get("prompt", ""))))
                    if ex_type == "mcq":
                        choices = exercise.get("choices", [])
                        answer = exercise.get("answer", -1)
                        try:
                            answer_int = int(answer)
                        except (TypeError, ValueError):
                            answer_int = -1
                        if not isinstance(choices, list) or not (
                            0 <= answer_int < len(choices)
                        ):
                            invalid_exercises += 1
                        if isinstance(choices, list):
                            normalized_choices = [normalize(str(c)) for c in choices]
                            if len(set(normalized_choices)) != len(normalized_choices):
                                choice_duplicates += 1
                    elif ex_type in ("cloze", "typing"):
                        answers = exercise.get("answer", [])
                        if not answers or (
                            isinstance(answers, list)
                            and all(not str(item).strip() for item in answers)
                        ):
                            invalid_exercises += 1
                    else:
                        invalid_exercises += 1
    prompt_duplicates = len(prompts) - len(set(prompts))
    type_count = len(exercise_types)
    explanation_ratio = (
        exercise_explanations / float(exercises) if exercises else 0.0
    )
    total_words = len(all_words)

    red_flags: list[str] = []
    if not text.strip():
        red_flags.append("cours manquant")
    if len(body_words) < 20:
        red_flags.append("aucune explication réelle")
    elif len(body_words) < 50:
        red_flags.append("explication très maigre")
    if not intro_words:
        red_flags.append("pas d'introduction")
    if sheet_elems == 0:
        red_flags.append("pas de fiche")
    if exercises == 0:
        red_flags.append("pas d'exercices")
    if total_words < 180:
        red_flags.append("cours très court")
    if sheet_elems > 0 and sheet_alignment < 0.4:
        red_flags.append("fiche mal couverte par le cours")
    if invalid_exercises:
        red_flags.append("exercices invalides")
    if "\ufffd" in text:
        red_flags.append("caractère de remplacement UTF-8")
    if re.search(r"\bTODO\b|Lorem ipsum|\bXXX\b|\?\?\?", text):
        red_flags.append("texte factice")
    if prompt_duplicates > 0:
        red_flags.append("questions répétées")
    if sheet_duplicates > 0:
        red_flags.append("éléments de fiche dupliqués")

    # Heuristic score (0..100).
    explanation = 50.0 * (
        min(1.0, len(body_words) / 160.0) * 0.65
        + min(1.0, len(body_sentences) / 7.0) * 0.35
    )
    content = 20.0 * (
        min(1.0, total_words / 300.0) * 0.40
        + min(1.0, example_count / 10.0) * 0.35
        + min(1.0, section_count / 3.0) * 0.25
    )
    sheet_score = 10.0 * (
        (0.4 if sheet_elems > 0 else 0.0)
        + 0.6 * min(1.0, sheet_alignment / 0.8)
    )
    exercises_score = 10.0 * (
        min(1.0, exercises / 8.0) * 0.35
        + min(1.0, type_count / 2.0) * 0.20
        + explanation_ratio * 0.25
        + (0.20 if invalid_exercises == 0 and exercises > 0 else 0.0)
    )
    presentation = 10.0 * (
        (0.3 if key_text else 0.0)
        + (0.3 if intro_words else 0.0)
        + 0.4
    )
    if invalid_exercises:
        presentation -= 3.0
    presentation = max(0.0, presentation)

    score = explanation + content + sheet_score + exercises_score + presentation

    if len(body_words) < 20:
        score = min(score, 38.0)
    elif len(body_words) < 50:
        score = min(score, 48.0)
    if sheet_elems > 0 and sheet_alignment < 0.4 and len(body_words) < 80:
        score = min(score, 50.0)
    score = max(0.0, min(100.0, score))

    if score >= 85.0:
        grade = "A"
    elif score >= 70.0:
        grade = "B"
    elif score >= 55.0:
        grade = "C"
    elif score >= 45.0:
        grade = "D"
    else:
        grade = "F"

    priority = (100.0 - score) * (total_words + 10.0 * sheet_elems) / 1000.0
    return {
        "pair": pair,
        "unit": unit_title,
        "lesson_id": str(lesson.get("id", "")),
        "title": str(lesson.get("title", "")),
        "course": course_rel,
        "difficulty": lesson.get("difficulty"),
        "course_words": total_words,
        "body_prose_words": len(body_words),
        "body_sentences": len(body_sentences),
        "intro_words": len(intro_words),
        "sections": section_count,
        "code_lines": len(code_lines),
        "example_count": example_count,
        "sheet_elems": sheet_elems,
        "sheet_alignment": round(sheet_alignment, 3),
        "sheet_duplicates": sheet_duplicates,
        "exercises": exercises,
        "subtopics": subtopics,
        "exercise_types": ",".join(sorted(exercise_types.keys())),
        "exercise_explanations": exercise_explanations,
        "invalid_exercises": invalid_exercises,
        "prompt_duplicates": prompt_duplicates,
        "choice_duplicates": choice_duplicates,
        "score": round(score, 1),
        "grade": grade,
        "priority": round(priority, 1),
        "flags": red_flags,
    }


def analyze_all(root: Path = ROOT) -> list[dict]:
    sheet_map = find_sheets(root)
    records: list[dict] = []
    for curriculum_path in sorted((root / "data" / "curriculum").glob("*.json")):
        pair = curriculum_path.stem
        curriculum = json.loads(curriculum_path.read_text(encoding="utf-8"))
        for unit in curriculum.get("units", []):
            if not isinstance(unit, dict):
                continue
            for lesson in unit.get("lessons", []):
                if not isinstance(lesson, dict):
                    continue
                records.append(
                    analyze_lesson(
                        root,
                        pair,
                        str(unit.get("title", "")),
                        lesson,
                        sheet_map,
                    )
                )
    return records


CSV_COLUMNS = [
    ("paire", "pair"),
    ("unite", "unit"),
    ("lecon_id", "lesson_id"),
    ("titre", "title"),
    ("difficulte", "difficulty"),
    ("mots_cours", "course_words"),
    ("mots_explication", "body_prose_words"),
    ("phrases_explication", "body_sentences"),
    ("intro_mots", "intro_words"),
    ("sections", "sections"),
    ("lignes_code", "code_lines"),
    ("exemples", "example_count"),
    ("entrees_fiche", "sheet_elems"),
    ("alignement_fiche", "sheet_alignment"),
    ("exercices", "exercises"),
    ("sous_themes", "subtopics"),
    ("types_exercices", "exercise_types"),
    ("exercices_expliques", "exercise_explanations"),
    ("exercices_invalides", "invalid_exercises"),
    ("score_qualite", "score"),
    ("note", "grade"),
    ("priorite", "priority"),
    ("problemes", "flags"),
]


def write_csv(records: list[dict], path: Path) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    ordered = sorted(records, key=lambda r: (-r["course_words"], r["pair"], r["lesson_id"]))
    with path.open("w", encoding="utf-8", newline="") as handle:
        writer = csv.writer(handle)
        writer.writerow([label for label, _ in CSV_COLUMNS])
        for record in ordered:
            row = []
            for _, key in CSV_COLUMNS:
                value = record.get(key)
                if key == "flags":
                    value = "; ".join(value) if value else ""
                row.append(value)
            writer.writerow(row)


def pair_summary(records: list[dict]) -> list[dict]:
    result = []
    for pair in sorted({r["pair"] for r in records}):
        rows = [r for r in records if r["pair"] == pair]
        result.append(
            {
                "pair": pair,
                "count": len(rows),
                "avg_score": statistics.mean(r["score"] for r in rows),
                "grade_counts": Counter(r["grade"] for r in rows),
                "avg_course_words": statistics.mean(r["course_words"] for r in rows),
                "avg_body_words": statistics.mean(r["body_prose_words"] for r in rows),
                "avg_sheet": statistics.mean(r["sheet_elems"] for r in rows),
                "avg_alignment": statistics.mean(r["sheet_alignment"] for r in rows),
                "low_quality": sum(1 for r in rows if r["grade"] in ("D", "F")),
            }
        )
    return result


def write_markdown(records: list[dict], path: Path) -> None:
    total = len(records)
    grades = Counter(r["grade"] for r in records)
    avg_score = statistics.mean(r["score"] for r in records)
    lines: list[str] = []
    lines.append("# NaLang — Rapport qualité des leçons")
    lines.append("")
    lines.append(
        f"Analyse automatique de **{total} leçons** réparties sur "
        f"**{len({r['pair'] for r in records})} paires de langues**."
    )
    lines.append("")
    lines.append("## Méthode")
    lines.append("")
    lines.append(
        "Le score qualité est une heuristique sur 100 points calculée à partir du "
        "contenu réel des fichiers `data/cours`, `data/fiches` et `data/exercices` :"
    )
    lines.append("")
    lines.append("- **Explication / pédagogie (50 pts)** : prose explicative hors blocs de code, hors titres et hors résumé final, nombre de phrases explicatives.")
    lines.append("- **Contenu et exemples (20 pts)** : volume total du cours, nombre d'exemples bilingues ou de traductions, nombre de sections.")
    lines.append("- **Fiche de vocabulaire (10 pts)** : présence d'une fiche et alignement entre les entrées de la fiche et le contenu du cours (les articles en tête sont ignorés).")
    lines.append("- **Exercices (10 pts)** : nombre d'exercices, diversité des types, présence d'explications, validité des réponses.")
    lines.append("- **Présentation (10 pts)** : introduction, résumé final, absence de défauts bloquants.")
    lines.append("")
    lines.append(
        "Des plafonds volontaires signalent les leçons sans véritable explication : "
        "**< 20 mots de prose → note F maximum**, **< 50 mots → D maximum**. "
        "La colonne `priorite` combine le manque de qualité et la taille de la leçon "
        "(`(100 - score) × (mots du cours + 10 × entrées de fiche) / 1000`) pour "
        "prioriser les corrections."
    )
    lines.append("")
    lines.append("### Barème")
    lines.append("")
    lines.append("| Note | Score | Interprétation |")
    lines.append("|---|---:|---|")
    lines.append("| A | 85–100 | Très bonne qualité, probablement à conserver telle quelle |")
    lines.append("| B | 70–84 | Bonne leçon, améliorations mineures |")
    lines.append("| C | 55–69 | Leçon moyenne, à enrichir |")
    lines.append("| D | 45–54 | Leçon faible, explication ou exemples insuffisants |")
    lines.append("| F | < 45 | Leçon très faible / générée sans explication réelle, à refaire en priorité |")
    lines.append("")
    lines.append("## Vue d'ensemble")
    lines.append("")
    lines.append(f"- Score moyen : **{avg_score:.1f}/100**")
    lines.append(
        "- Répartition des notes : "
        + " · ".join(f"**{g}**: {grades.get(g, 0)}" for g in ("A", "B", "C", "D", "F"))
    )
    lines.append("")
    lines.append("| Paire | Leçons | Score moyen | A | B | C | D | F | Mots cours moy. | Prose moy. | Fiche moy. | Align. fiche |")
    lines.append("|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|")
    for row in pair_summary(records):
        gc = row["grade_counts"]
        lines.append(
            f"| {row['pair']} | {row['count']} | {row['avg_score']:.1f} | "
            f"{gc.get('A', 0)} | {gc.get('B', 0)} | {gc.get('C', 0)} | "
            f"{gc.get('D', 0)} | {gc.get('F', 0)} | "
            f"{row['avg_course_words']:.1f} | {row['avg_body_words']:.1f} | "
            f"{row['avg_sheet']:.1f} | {row['avg_alignment']:.2f} |"
        )
    lines.append("")
    lines.append("## Top 50 des leçons à corriger en priorité")
    lines.append("")
    lines.append(
        "Trié par `priorite` (gravité × volume). Les leçons déjà correctes sont "
        "volontairement absentes de cette liste."
    )
    lines.append("")
    lines.append("| Rang | Paire | Leçon | Mots cours | Fiche | Prose | Score | Note | Priorité | Problèmes |")
    lines.append("|---:|---|---|---:|---:|---:|---:|---|---:|---|")
    for rank, record in enumerate(
        sorted(records, key=lambda r: (-r["priority"], r["score"], r["pair"], r["lesson_id"]))[:50],
        1,
    ):
        flags = ", ".join(record["flags"]) or "—"
        title = record["title"].replace("|", "\\|")
        lines.append(
            f"| {rank} | {record['pair']} | {title} (`{record['lesson_id']}`) | "
            f"{record['course_words']} | {record['sheet_elems']} | "
            f"{record['body_prose_words']} | {record['score']:.1f} | "
            f"{record['grade']} | {record['priority']:.1f} | {flags} |"
        )
    lines.append("")
    lines.append("## Top 30 des leçons les plus longues (tri par nombre de mots du cours)")
    lines.append("")
    lines.append("| Rang | Paire | Leçon | Mots cours | Prose | Fiche | Score | Note |")
    lines.append("|---:|---|---|---:|---:|---:|---:|---|")
    for rank, record in enumerate(
        sorted(records, key=lambda r: (-r["course_words"], r["pair"], r["lesson_id"]))[:30],
        1,
    ):
        title = record["title"].replace("|", "\\|")
        lines.append(
            f"| {rank} | {record['pair']} | {title} (`{record['lesson_id']}`) | "
            f"{record['course_words']} | {record['body_prose_words']} | "
            f"{record['sheet_elems']} | {record['score']:.1f} | {record['grade']} |"
        )
    lines.append("")
    lines.append("## Top 30 des fiches les plus grosses (nombre d'entrées de fiche)")
    lines.append("")
    lines.append("| Rang | Paire | Leçon | Entrées fiche | Mots cours | Prose | Score | Note |")
    lines.append("|---:|---|---|---:|---:|---:|---:|---|")
    for rank, record in enumerate(
        sorted(
            records,
            key=lambda r: (-r["sheet_elems"], -r["course_words"], r["pair"], r["lesson_id"]),
        )[:30],
        1,
    ):
        title = record["title"].replace("|", "\\|")
        lines.append(
            f"| {rank} | {record['pair']} | {title} (`{record['lesson_id']}`) | "
            f"{record['sheet_elems']} | {record['course_words']} | "
            f"{record['body_prose_words']} | {record['score']:.1f} | {record['grade']} |"
        )
    lines.append("")
    fr_it = [r for r in records if r["pair"] == "fr_it"]
    if fr_it:
        lines.append("## Détail complet `fr_it`")
        lines.append("")
        lines.append("| Leçon | Mots cours | Prose | Fiche | Score | Note | Priorité | Problèmes |")
        lines.append("|---|---:|---:|---:|---:|---|---:|---|")
        for record in sorted(
            fr_it,
            key=lambda r: (r["score"], -r["priority"], r["lesson_id"]),
        ):
            title = record["title"].replace("|", "\\|")
            flags = ", ".join(record["flags"]) or "—"
            lines.append(
                f"| {title} (`{record['lesson_id']}`) | {record['course_words']} | "
                f"{record['body_prose_words']} | {record['sheet_elems']} | "
                f"{record['score']:.1f} | {record['grade']} | "
                f"{record['priority']:.1f} | {flags} |"
            )
        lines.append("")
    lines.append("## Données complètes")
    lines.append("")
    lines.append(
        "Le fichier `docs/dev/lesson_quality_report.csv` contient les **571 leçons** "
        "avec toutes les métriques, triées par nombre de mots du cours décroissant. "
        "Il peut être filtré/trié dans un tableur (colonnes `mots_cours`, "
        "`entrees_fiche`, `score_qualite`, `priorite`, `note`, `problemes`)."
    )
    lines.append("")
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text("\n".join(lines) + "\n", encoding="utf-8")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--pair", help="only print/show one pair (e.g. fr_it)")
    parser.add_argument("--csv", default=str(ROOT / "docs" / "dev" / "lesson_quality_report.csv"))
    parser.add_argument("--md", default=str(ROOT / "docs" / "dev" / "LESSON_QUALITY_REPORT.md"))
    parser.add_argument("--json", action="store_true", help="print raw JSON to stdout")
    args = parser.parse_args()

    records = analyze_all(ROOT)
    if args.pair:
        records = [record for record in records if record["pair"] == args.pair]
    if args.json:
        print(json.dumps(records, ensure_ascii=False, indent=2))
        return 0

    write_csv(records, Path(args.csv))
    write_markdown(records, Path(args.md))

    print(f"Lessons analyzed: {len(records)}")
    print(f"CSV: {args.csv}")
    print(f"Markdown: {args.md}")
    print("Grade distribution:", dict(Counter(record["grade"] for record in records)))
    for row in pair_summary(records):
        print(
            f"{row['pair']}: {row['count']} lessons, avg {row['avg_score']:.1f}/100, "
            f"low quality D/F={row['low_quality']}"
        )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
