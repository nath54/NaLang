#!/usr/bin/env python3
"""Generate one vocabulary sheet per FR -> DE roadmap lesson.

The sheet is built from the lesson's exercises (curated sentences) and the
lesson text (vocabulary tables and examples). Some lessons have noisy source
formatting, so they use a small hand-written override below.

Usage:
    python tools/generate_lesson_sheets.py          # dry run
    python tools/generate_lesson_sheets.py --apply  # write files
"""

from __future__ import annotations

import argparse
import json
import re
import sys
import uuid
from pathlib import Path
from typing import Iterable

ROOT = Path(__file__).resolve().parent.parent
DATA = ROOT / "data"
CURRICULUM = DATA / "curriculum" / "fr_de.json"
COURSES = DATA / "cours" / "fr_de"
EXERCISES = DATA / "exercises" / "fr_de"
FICHES = DATA / "fiches"

CASE_LABELS = {
    "nominatif",
    "accusatif",
    "datif",
    "génitif",
    "genitif",
    "masculin",
    "féminin",
    "feminin",
    "neutre",
    "pluriel",
    "singulier",
}

# Lessons whose source text is too noisy for the generic parser.
OVERRIDES: dict[str, list[tuple[str, str]]] = {
    "l_debutant_alphabet": [
        ("wie", "comment"),
        ("Vater", "père"),
        ("Zeit", "temps"),
        ("Sonne", "soleil"),
        ("Straße", "rue"),
        ("Bach", "ruisseau"),
        ("ich", "je"),
        ("Schule", "école"),
        ("mein", "mon"),
        ("Liebe", "amour"),
        ("neu", "nouveau"),
        ("sprechen", "parler"),
        ("Stadt", "ville"),
        ("schön", "beau"),
        ("Mädchen", "la fille"),
        ("über", "au-dessus"),
        ("das", "le"),
        ("die", "la"),
    ],
    "l_debutant_pronoms_verbes": [
        ("ich", "je"),
        ("du", "tu"),
        ("er", "il"),
        ("sie", "elle"),
        ("es", "il / elle (neutre)"),
        ("wir", "nous"),
        ("ihr", "vous (pluriel informel)"),
        ("sie", "ils / elles"),
        ("Sie", "vous (formel)"),
        ("sein", "être"),
        ("haben", "avoir"),
        ("wohnen", "habiter"),
        ("kommen", "venir"),
        ("lernen", "apprendre"),
        ("Ich bin Schüler", "Je suis élève"),
        ("Du bist nett", "Tu es gentil"),
        ("Wir sind aus Frankreich", "Nous sommes de France"),
        ("Ich habe ein Buch", "J'ai un livre"),
        ("Ich lerne Deutsch", "J'apprends l'allemand"),
        ("Ich wohne in Berlin", "J'habite à Berlin"),
    ],
    "l_genres": [
        ("der Mann", "l'homme"),
        ("die Frau", "la femme"),
        ("das Kind", "l'enfant"),
        ("der Vater", "le père"),
        ("die Mutter", "la mère"),
        ("der Bruder", "le frère"),
        ("die Schwester", "la sœur"),
        ("der Hund", "le chien"),
        ("die Katze", "le chat"),
        ("das Haus", "la maison"),
        ("das Buch", "le livre"),
        ("die Schule", "l'école"),
        ("der Tisch", "la table"),
        ("das Fenster", "la fenêtre"),
        ("die Tür", "la porte"),
    ],
    "l_noms_composes": [
        ("die Wasserflasche", "la bouteille d'eau"),
        ("das Klassenzimmer", "la salle de classe"),
        ("die Erdbeertorte", "le gâteau aux fraises"),
        ("der Handschuh", "le gant"),
        ("das Bücherregal", "l'étagère à livres"),
        ("der Kühlschrank", "le réfrigérateur"),
        ("der Fahrstuhl", "l'ascenseur"),
        ("der Fußball", "le football"),
        ("das Haustier", "l'animal de compagnie"),
        ("der Sonnenuntergang", "le coucher du soleil"),
        ("die Geburtstagsfeier", "la fête d'anniversaire"),
        ("das Schlafzimmer", "la chambre à coucher"),
    ],
    "l_pronoms_reflechis": [
        ("ich wasche mich", "je me lave"),
        ("du wäschst dich", "tu te laves"),
        ("er/sie/es wäscht sich", "il/elle se lave"),
        ("wir waschen uns", "nous nous lavons"),
        ("ihr wascht euch", "vous vous lavez"),
        ("sie/Sie waschen sich", "ils/elles se lavent"),
        ("sich waschen", "se laver"),
        ("sich etwas ansehen", "se regarder quelque chose"),
        ("ich sehe mir etwas an", "je me regarde quelque chose"),
        ("du siehst dir etwas an", "tu te regardes quelque chose"),
        ("Ich sehe mir einen Film an", "Je me regarde un film"),
        ("Ich erinnere mich an dich", "Je me souviens de toi"),
        ("Er erinnert sich an seine Kindheit", "Il se souvient de son enfance"),
    ],
    "l_imperatif": [
        ("Komm her!", "Viens ici !"),
        ("Lest das Buch!", "Lisez le livre !"),
        ("Seien Sie nett!", "Soyez gentil !"),
        ("Trag!", "Porte !"),
        ("Trinkt!", "Buvez !"),
        ("Sei ruhig!", "Calme-toi !"),
        ("Lassen wir gehen!", "Partons !"),
        ("Öffnet das Fenster!", "Ouvrez la fenêtre !"),
        ("Mach deine Hausaufgaben!", "Fais tes devoirs !"),
        ("Schreibt das auf!", "Écrivez ça !"),
        ("Gehen wir ins Kino!", "Allons au cinéma !"),
        ("Bringt mir den Schlüssel!", "Apportez-moi la clé !"),
        ("Wasch dich!", "Lave-toi !"),
        ("Gebt mir das Buch!", "Donnez-moi le livre !"),
    ],
    "l_salutations": [
        ("Guten Morgen", "Bonjour (le matin)"),
        ("Guten Tag", "Bonjour"),
        ("Guten Abend", "Bonsoir"),
        ("Gute Nacht", "Bonne nuit"),
        ("Hallo", "Salut"),
        ("Tschüss", "Au revoir (informel)"),
        ("Auf Wiedersehen", "Au revoir (formel)"),
        ("Bis bald", "À bientôt"),
        ("Servus", "Salut (Bavière et Autriche)"),
        ("Grüß Gott", "Bonjour (Bavière et Autriche)"),
        ("Moin", "Bonjour (Nord de l'Allemagne)"),
        ("Frohe Weihnachten", "Joyeux Noël"),
        ("Frohes Neues Jahr", "Bonne année"),
        ("Alles Gute zum Geburtstag", "Bon anniversaire"),
        ("Danke", "Merci"),
    ],
    "l_politesse": [
        ("Entschuldigung", "Pardon"),
        ("Bitte", "S'il te plaît"),
        ("Bitte", "S'il vous plaît"),
        ("Vielen Dank", "Merci beaucoup"),
        ("Danke", "Merci"),
        ("Danke schön", "Merci beaucoup"),
        ("Es tut mir leid", "Je suis désolé"),
        ("Gern geschehen", "Avec plaisir"),
        ("Kein Problem", "Pas de problème"),
        ("Verzeihung", "Pardon"),
        ("Könnten Sie bitte", "Pourriez-vous s'il vous plaît"),
        ("Macht nichts", "Cela ne fait rien"),
        ("Schon gut", "C'est bon"),
        ("Wie geht es dir?", "Comment vas-tu ?"),
        ("Guten Morgen", "Bonjour (le matin)"),
        ("Guten Tag", "Bonjour"),
        ("Guten Abend", "Bonsoir"),
        ("Gute Nacht", "Bonne nuit"),
        ("Auf Wiedersehen", "Au revoir"),
        ("Bis bald", "À bientôt"),
    ],
    "l_expressions_courantes": [
        ("Wo ist der Bahnhof?", "Où est la gare ?"),
        ("Wie viel kostet das?", "Combien ça coûte ?"),
        ("Ich weiß nicht", "Je ne sais pas"),
        ("Ich möchte einen Kaffee", "Je voudrais un café"),
        ("Guten Morgen", "Bonjour (le matin)"),
        ("Guten Tag", "Bonjour"),
        ("Guten Abend", "Bonsoir"),
        ("Gute Nacht", "Bonne nuit"),
        ("Auf Wiedersehen", "Au revoir"),
        ("Tschüss", "Salut"),
        ("Bis bald", "À bientôt"),
        ("Bis später", "À plus tard"),
        ("Danke", "Merci"),
        ("Vielen Dank", "Merci beaucoup"),
        ("Bitte", "S'il vous plaît"),
        ("Alles Gute", "Tout de bon"),
        ("Gute Besserung", "Prompt rétablissement"),
        ("Entschuldigung", "Excusez-moi"),
        ("Es tut mir leid", "Je suis désolé"),
        ("Leider", "Malheureusement"),
        ("Kein Problem", "Pas de problème"),
    ],
}

PHONETIC_FR = {"choos", "moyn"}


def strip_bbcode(text: str) -> str:
    text = re.sub(r"\[/?[^\]]+\]", "", text)
    return text.replace("\u00a0", " ")


def clean(text: str) -> str:
    text = strip_bbcode(text)
    text = re.sub(r"\s+", " ", text).strip()
    text = text.strip(" .,;:")
    text = re.sub(
        r"\s*-\s*(COD|COI|accusatif|datif|nominatif|génitif)\s*$",
        "",
        text,
        flags=re.IGNORECASE,
    )
    text = re.sub(r"^[a-zA-Z]\)\s*", "", text)
    text = re.sub(r"^\d+\.\s*", "", text)
    return text.strip(" .,;:")


def is_phonetic(french: str) -> bool:
    lower = french.lower()
    if "prononciation" in lower:
        return True
    if lower in PHONETIC_FR:
        return True
    if lower.startswith(("goo", "tsa", "chtr", "zer", "grue", "vir ")):
        return True
    if "tsvaï" in lower or "hab-en" in lower:
        return True
    return bool(
        re.search(r"[a-z]+-[a-z]+", lower)
        and not re.search(r"[àâäéèêëîïôöùûüÿç]", lower)
    )


def valid_pair(german: str, french: str) -> tuple[str, str] | None:
    german = clean(german)
    french = clean(french)
    if not german or not french or german.lower() == french.lower():
        return None
    if len(german) > 200 or len(french) > 200:
        return None
    if len(german) < 2 or len(french) < 2:
        return None
    if is_phonetic(french):
        return None
    if any(label in german.lower() for label in CASE_LABELS):
        return None
    if french.lower() in CASE_LABELS:
        return None
    if german.startswith("[") or german.endswith("]"):
        return None
    if "__________" in german or "__________" in french:
        return None
    if "Exemple" in german or "Exemple" in french:
        return None
    if "littéralement" in french:
        return None
    if "->" in german:
        german = german.split("->")[-1].strip()
    if "→" in german:
        german = german.split("→")[-1].strip()
    if german.lower() == "gemacht":
        return None
    if " - " in french and german.lower() in french.lower():
        return None
    return german, french


def add_pair(pairs: list[tuple[str, str]], german: str, french: str) -> None:
    pair = valid_pair(german, french)
    if pair is not None:
        pairs.append(pair)


def parse_list(text: str) -> Iterable[tuple[str, str]]:
    for part in re.split(r",\s*", text):
        match = re.match(r"^(.+?)\s*\(([^()]*)\)", part.strip())
        if match:
            yield match.group(1), match.group(2)


def parse_code_block(block: str) -> list[tuple[str, str]]:
    pairs: list[tuple[str, str]] = []
    block = strip_bbcode(block)
    for raw_line in block.splitlines():
        line = raw_line.strip()
        if not line or "prononciation" in line.lower():
            continue
        line = re.sub(r"^[•\-]\s*", "", line)
        if line.lower().startswith("comme par exemple"):
            continue

        match = re.match(r"^([A-Za-zÀ-ÿ]+)\s*:\s*(.+)$", line)
        if match and match.group(1).lower() in CASE_LABELS:
            for german, french in parse_list(match.group(2)):
                add_pair(pairs, german, french)
            continue

        match = re.match(r"^Exemples?\s*:\s*(.+)$", line, re.IGNORECASE)
        if match:
            right = match.group(1).strip()
            inner = re.match(r"^(.+?)\s*\(([^()]*)\)", right)
            if inner:
                add_pair(pairs, inner.group(1), inner.group(2))
            continue

        # French (German): e.g. "Manger (essen):"
        match = re.match(r"^(.+?)\s*\(([^()]+)\)\s*:$", line)
        if match:
            add_pair(pairs, match.group(2), match.group(1))
            continue

        # Pronunciation mapping: "w -> v wie (vi) = comment"
        found = False
        for inner in re.finditer(
            r"([A-Za-zÄÖÜäöüß]+)\s*\([^)]*\)\s*=\s*([^;]+)", line
        ):
            add_pair(pairs, inner.group(1), inner.group(2))
            found = True
        if found:
            continue

        if "=" in line:
            german, french = line.split("=", 1)
            add_pair(pairs, german, french)
            continue

        match = re.match(r"^(.+?)\s*\(([^()]*)\)", line)
        if match:
            add_pair(pairs, match.group(1), match.group(2))
            continue

        if ":" in line:
            french, german = line.split(":", 1)
            if german.strip() and not german.strip().startswith("("):
                add_pair(pairs, german, french)
    return pairs


def extract_text(text: str) -> list[tuple[str, str]]:
    pairs: list[tuple[str, str]] = []
    for block in re.findall(r"\[code\](.*?)\[/code\]", text, re.DOTALL):
        pairs.extend(parse_code_block(block))

    patterns = [
        r"\[color=#0000FF\](.*?)\[/color\]\s*\[color=#008000\]\((.*?)\)\[/color\]",
        r"\[color=#FF0000\](.*?)\[/color\]\s*\[color=#008000\]\((.*?)\)\[/color\]",
        r"\[color=#0000FF\](.*?)\[font_size=18\]\((.*?)\)\[/font_size\]\[/color\]",
        r"\[b\](.*?)\[/b\]\s*\[font_size=18\]\((.*?)\)\[/font_size\]",
    ]
    for pattern in patterns:
        for match in re.finditer(pattern, text, re.DOTALL):
            german = re.split(r"\s*\(", strip_bbcode(match.group(1)))[0]
            add_pair(pairs, german, match.group(2))
    return pairs


def extract_exercises(path: Path) -> list[tuple[str, str]]:
    pairs: list[tuple[str, str]] = []
    data = json.loads(path.read_text(encoding="utf-8"))
    for subtopic in data.get("subtopics", []):
        for exercise in subtopic.get("exercises", []):
            if exercise.get("type") != "typing":
                continue
            answer = exercise.get("answer", [])
            if not answer:
                continue
            prompt = exercise.get("prompt", "")
            patterns = [
                r"Traduire\s*:\s*(.+)",
                r"[ÉE]crire\s+«\s*(.+?)\s*»\s+en allemand",
                r"Comment dit-on\s+«\s*(.+?)\s*»\s*\?",
            ]
            for pattern in patterns:
                match = re.match(pattern, prompt)
                if match:
                    add_pair(pairs, answer[0], match.group(1))
                    break
    return pairs


def lesson_pairs(lesson: dict) -> list[tuple[str, str]]:
    lesson_id = lesson["id"]
    if lesson_id in OVERRIDES:
        candidates = list(OVERRIDES[lesson_id])
    else:
        candidates = extract_exercises(EXERCISES / lesson["exercises"])
        candidates.extend(
            extract_text((COURSES / lesson["course"]).read_text(encoding="utf-8"))
        )

    seen: set[tuple[str, str]] = set()
    result: list[tuple[str, str]] = []
    for german, french in candidates:
        key = (german.lower(), french.lower())
        if key in seen:
            continue
        seen.add(key)
        result.append((german, french))
        if len(result) >= 20:
            break
    return result


def make_sheet(lesson: dict, pairs: list[tuple[str, str]]) -> dict:
    elements = {}
    for german, french in pairs:
        element_id = uuid.uuid5(
            uuid.NAMESPACE_URL,
            f"nalang:{lesson['id']}:{german}:{french}",
        ).hex
        elements[element_id] = {
            "importance": {"default": 0.5},
            "fr": [french],
            "de": [german],
        }
    return {
        "schema": 2,
        "id": "lesson_fr_de_" + lesson["id"],
        "name": {"fr": lesson["title"], "de": lesson["title"]},
        "langs": ["fr", "de"],
        "lesson": lesson["id"],
        "curriculum": "fr_de",
        "elements": elements,
    }


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--apply", action="store_true", help="write the files")
    args = parser.parse_args()

    curriculum = json.loads(CURRICULUM.read_text(encoding="utf-8"))
    if curriculum.get("src") != "fr" or curriculum.get("dst") != "de":
        print("This script only handles the fr_de curriculum.", file=sys.stderr)
        return 2

    total = 0
    for unit in curriculum["units"]:
        for lesson in unit["lessons"]:
            pairs = lesson_pairs(lesson)
            if len(pairs) < 8:
                print(
                    f"ERROR {lesson['id']}: only {len(pairs)} pairs",
                    file=sys.stderr,
                )
                return 1
            sheet_name = "lesson_fr_de_" + lesson["id"] + ".json"
            lesson["sheet"] = sheet_name
            sheet = make_sheet(lesson, pairs)
            total += 1
            print(f"{lesson['id']}: {len(pairs)} elements -> data/fiches/{sheet_name}")
            if args.apply:
                (FICHES / sheet_name).write_text(
                    json.dumps(sheet, ensure_ascii=False, indent="\t") + "\n",
                    encoding="utf-8",
                    newline="\n",
                )

    if args.apply:
        CURRICULUM.write_text(
            json.dumps(curriculum, ensure_ascii=False, indent="\t") + "\n",
            encoding="utf-8",
            newline="\n",
        )
        print(f"Wrote {total} sheets and updated {CURRICULUM.relative_to(ROOT)}")
    else:
        print(f"Dry run: {total} sheets would be written (use --apply)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
