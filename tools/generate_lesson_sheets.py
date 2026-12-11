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
        ("der Vater", "le père"),
        ("die Zeit", "le temps"),
        ("die Sonne", "le soleil"),
        ("die Straße", "la rue"),
        ("der Bach", "le ruisseau"),
        ("ich", "je"),
        ("die Schule", "l'école"),
        ("mein", "mon"),
        ("die Liebe", "l'amour"),
        ("neu", "nouveau"),
        ("sprechen", "parler"),
        ("die Stadt", "la ville"),
        ("schön", "beau"),
        ("das Mädchen", "la fille"),
        ("über", "au-dessus"),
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
        ("sich etwas ansehen", "regarder quelque chose"),
        ("ich sehe mir etwas an", "je regarde quelque chose"),
        ("du siehst dir etwas an", "tu regardes quelque chose"),
        ("Ich sehe mir einen Film an", "Je regarde un film"),
        ("Ich erinnere mich an dich", "Je me souviens de toi"),
        ("Er erinnert sich an seine Kindheit", "Il se souvient de son enfance"),
    ],
    "l_verbes_reflechis": [
        ("Ich interessiere mich für Musik", "Je m'intéresse à la musique"),
        ("Er wäscht sich", "Il se lave"),
        ("Wir amüsieren uns", "Nous nous amusons"),
        ("Sie freut sich", "Elle se réjouit"),
        ("Ich putze mir die Zähne", "Je me brosse les dents"),
        ("Du putzt dir die Zähne", "Tu te brosses les dents"),
        ("Er putzt sich die Zähne", "Il se brosse les dents"),
        ("Ich wache auf", "Je me réveille"),
        ("Du wachst auf", "Tu te réveilles"),
        ("Wir wachen auf", "Nous nous réveillons"),
        ("Ich erinnere mich an dich", "Je me souviens de toi"),
        ("Er erinnert sich an seine Kindheit", "Il se souvient de son enfance"),
        ("Sie erinnern sich an ihre Ferien", "Ils se souviennent de leurs vacances"),
    ],
    "l_pluriel": [
        ("die Hunde", "les chiens"),
        ("die Bücher", "les livres"),
        ("die Städte", "les villes"),
        ("die Kinder", "les enfants"),
        ("die Häuser", "les maisons"),
        ("die Wörter", "les mots"),
        ("die Frauen", "les femmes"),
        ("die Blumen", "les fleurs"),
        ("die Lehrerinnen", "les professeures"),
        ("die Autos", "les voitures"),
        ("die Hotels", "les hôtels"),
        ("die Parks", "les parcs"),
        ("Die Kinder spielen draußen", "Les enfants jouent dehors"),
        ("Die Blumen sind schön", "Les fleurs sont belles"),
        ("Wir haben zwei Autos", "Nous avons deux voitures"),
    ],
    "l_imperatif": [
        ("Komm her!", "Viens ici !"),
        ("Lest das Buch!", "Lisez le livre !"),
        ("Seien Sie nett!", "Soyez gentil !"),
        ("Trag!", "Porte !"),
        ("Trinkt!", "Buvez !"),
        ("Sei ruhig!", "Calme-toi !"),
        ("Gehen wir!", "Partons !"),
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
        ("Alles Gute", "Tous mes vœux"),
        ("Gute Besserung", "Prompt rétablissement"),
        ("Entschuldigung", "Excusez-moi"),
        ("Es tut mir leid", "Je suis désolé"),
        ("Leider", "Malheureusement"),
        ("Kein Problem", "Pas de problème"),
    ],
}

# German display names for lesson sheets. The curriculum titles are French.
GERMAN_TITLES: dict[str, str] = {
    "l_debutant_alphabet": "Alphabet und Aussprache",
    "l_debutant_salutations": "Begrüßungen und sich vorstellen",
    "l_debutant_pronoms_verbes": "Pronomen und wichtige Verben",
    "l_debutant_nombres": "Zahlen und Alter",
    "l_debutant_phrases_questions": "Einfache Sätze und Fragen",
    "l_debutant_genres_articles": "Genus und Artikel (Anfänger)",
    "l_genres": "Genus",
    "l_cas": "Grammatische Fälle",
    "l_articles_definis": "Bestimmte Artikel",
    "l_articles_indefinis": "Unbestimmte Artikel",
    "l_declinaisons_noms": "Deklination der Nomen",
    "l_pluriel": "Plural",
    "l_noms_composes": "Komposita",
    "l_adjectifs_declinaisons": "Deklination der Adjektive",
    "l_adjectifs_comparatifs": "Komparativ",
    "l_adjectifs_superlatifs": "Superlativ",
    "l_pronoms_personnels": "Personalpronomen",
    "l_pronoms_possessifs": "Possessivpronomen",
    "l_pronoms_reflechis": "Reflexivpronomen",
    "l_pronoms_relatifs": "Relativpronomen",
    "l_prepositions_accusatif": "Präpositionen mit Akkusativ",
    "l_prepositions_datif": "Präpositionen mit Dativ",
    "l_prepositions_mixtes": "Wechselpräpositionen",
    "l_conjonctions_coordonnantes": "Koordinierende Konjunktionen",
    "l_conjonctions_subordonnantes": "Subordinierende Konjunktionen",
    "l_present": "Präsens",
    "l_preterit": "Präteritum",
    "l_parfait": "Perfekt",
    "l_futur_simple": "Futur I",
    "l_imperatif": "Imperativ",
    "l_verbes_modalite": "Modalverben",
    "l_verbes_particules_separables": "Trennbare Verben",
    "l_verbes_reflechis": "Reflexive Verben",
    "l_nombres_cardinaux": "Kardinalzahlen",
    "l_nombres_ordinaux": "Ordinalzahlen",
    "l_salutations": "Begrüßungen",
    "l_politesse": "Höflichkeit",
    "l_expressions_courantes": "Alltagsausdrücke",
    "l_conditionnel_1": "Konjunktiv I — indirekte Rede",
    "l_conditionnel_2": "Konjunktiv II — Höflichkeit und Wünsche",
    "l_futur_anterieur": "Futur II",
    "l_plus_que_parfait": "Plusquamperfekt",
    "l_subjonctif_1": "Konjunktiv I — Bildung",
    "l_subjonctif_2": "Konjunktiv II — Bildung",
    "l_infinitif": "Infinitiv",
    "l_participe_passe": "Partizip II",
    "l_participe_present": "Partizip I",
    "l_verbes_faibles": "Schwache Verben",
    "l_verbes_forts": "Starke Verben",
    "l_verbes_mixtes": "Gemischte Verben",
    "l_verbes_particules_inseparables": "Untrennbare Verben",
    "l_adverbes_lieu": "Ortsadverbien",
    "l_adverbes_maniere": "Art und Weise",
    "l_adverbes_temps": "Zeitadverbien",
    "l_articles_nuls": "Nullartikel",
    "l_construction_phrase": "Satzbau",
    "l_ordre_des_mots": "Wortstellung",
    "l_particules_modalite": "Modalpartikeln",
    "l_particules_negation": "Negationspartikeln",
    "l_prepositions_genitif": "Präpositionen mit Genitiv",
    "l_pronoms_demonstratifs": "Demonstrativpronomen",
    "l_pronoms_indefinis": "Indefinitpronomen",
    "l_expressions_quantite": "Mengenangaben",
    "l_proverbes": "Sprichwörter",
    "l_accentuation": "Akzentuierung",
    "l_alphabet": "Das Alphabet",
    "l_intonation": "Satzmelodie",
    "l_sons_specifiques": "Besondere Laute",
}

# Disambiguate French prompts that map to several German forms.
CONTEXT_HINTS: dict[str, dict[tuple[str, str], str]] = {
    "l_cas": {
        ("l'homme", "Der Mann"): "l'homme (sujet)",
        ("l'homme", "Den Mann"): "l'homme (objet direct)",
        ("à la femme", "Der Frau"): "à la femme (datif)",
        ("de la femme", "Der Frau"): "de la femme (génitif)",
    },
    "l_declinaisons_noms": {
        ("l'homme", "Der Mann"): "l'homme (nominatif)",
        ("l'homme", "Den Mann"): "l'homme (accusatif)",
        ("de l'homme", "Des Mannes"): "de l'homme (génitif)",
        ("le", "der"): "le (nominatif masculin)",
        ("le", "den"): "le (accusatif masculin)",
        ("la", "die"): "la (nominatif/accusatif féminin)",
        ("le/l'", "das"): "le/l' (nominatif/accusatif neutre)",
        ("au", "dem"): "au (datif masculin/neutre)",
        ("à la", "der"): "à la (datif féminin)",
        ("du", "des"): "du (génitif masculin/neutre)",
        ("de la", "der"): "de la (génitif féminin)",
        ("un", "ein"): "un (nominatif masculin/neutre)",
        ("une", "eine"): "une (nominatif/accusatif féminin)",
        ("à la femme", "Der Frau"): "à la femme (datif)",
        ("de la femme", "Der Frau"): "de la femme (génitif)",
    },
    "l_adjectifs_declinaisons": {
        ("l'homme grand", "der große Mann"): "l'homme grand (nominatif)",
        ("l'homme grand", "den großen Mann"): "l'homme grand (accusatif)",
        ("un homme grand", "ein großer Mann"): "un homme grand (nominatif)",
        ("un homme grand", "einen großen Mann"): "un homme grand (accusatif)",
        ("à la femme belle", "der schönen Frau"): "à la femme belle (datif)",
        ("de la femme belle", "der schönen Frau"): "de la femme belle (génitif)",
    },
    "l_articles_indefinis": {
        ("un homme", "ein Mann"): "un homme (nominatif)",
        ("un", "ein"): "un (nominatif)",
        ("un", "einen"): "un (accusatif)",
        ("un", "einem"): "un (datif)",
        ("d'un", "eines"): "d'un (génitif)",
        ("une", "eine"): "une (nominatif/accusatif)",
        ("une", "einer"): "une (datif/génitif)",
        ("d'une", "einer"): "d'une (génitif)",
        ("un / une", "ein"): "un / une (nominatif)",
        ("un / une", "einem"): "un / une (datif)",
        ("d'un / d'une", "eines"): "d'un / d'une (génitif)",
        ("un homme bon", "ein guter Mann"): "un homme bon (nominatif)",
        ("un homme bon", "einen guten Mann"): "un homme bon (accusatif)",
        ("un homme bon", "einem guten Mann"): "un homme bon (datif)",
        ("d'un homme bon", "eines guten Mannes"): "d'un homme bon (génitif)",
        ("une femme bonne", "eine gute Frau"): "une femme bonne (nominatif/accusatif)",
        ("une femme bonne", "einer guten Frau"): "une femme bonne (datif)",
        ("d'une femme bonne", "einer guten Frau"): "d'une femme bonne (génitif)",
        ("un enfant bon", "ein gutes Kind"): "un enfant bon (nominatif/accusatif)",
        ("un enfant bon", "einem guten Kind"): "un enfant bon (datif)",
    },
    "l_pronoms_personnels": {
        ("je", "ich"): "je (nominatif)",
        ("nous", "wir"): "nous (nominatif)",
        ("tu", "du"): "tu (nominatif)",
        ("ils", "sie"): "ils (nominatif)",
        ("il", "er"): "il (nominatif)",
        ("elle", "sie"): "elle (nominatif)",
        ("il/elle neutre", "es"): "il/elle neutre (nominatif)",
        ("vous", "ihr"): "vous (nominatif, pluriel informel)",
        ("ils/elles", "sie"): "ils/elles (nominatif)",
        ("vous - forme polie", "Sie"): "vous - forme polie (nominatif/accusatif)",
        ("me", "mich"): "me (accusatif)",
        ("te", "dich"): "te (accusatif)",
        ("le", "ihn"): "le (accusatif)",
        ("la", "sie"): "la (accusatif)",
        ("le/la neutre", "es"): "le/la neutre (accusatif)",
        ("nous", "uns"): "nous (accusatif/datif)",
        ("vous", "euch"): "vous (accusatif/datif)",
        ("les", "sie"): "les (accusatif)",
        ("me", "mir"): "me (datif)",
        ("te", "dir"): "te (datif)",
    },
    "l_pronoms_relatifs": {
        ("que", "den"): "que (accusatif masculin)",
        ("que", "die"): "que (accusatif féminin/pluriel)",
        ("que", "das"): "que (accusatif neutre)",
        ("dont", "dessen"): "dont (génitif masculin/neutre)",
        ("dont", "deren"): "dont (génitif féminin/pluriel)",
    },
    "l_politesse": {
        ("Pardon", "Entschuldigung"): "Pardon (s'excuser)",
        ("Pardon", "Verzeihung"): "Pardon (formel)",
        ("Merci beaucoup", "Danke schön"): "Merci beaucoup (courant)",
        ("Merci beaucoup", "Vielen Dank"): "Merci beaucoup (formel)",
    },
    "l_verbes_modalite": {
        ("je peux", "ich kann"): "je peux (capacité)",
        ("tu dois", "du musst"): "tu dois (obligation)",
        ("il veut", "er will"): "il veut",
        ("nous pouvons", "wir können"): "nous pouvons (capacité)",
        ("je dois", "ich muss"): "je dois (obligation)",
        ("il/elle/on doit", "er/sie/es muss"): "il/elle/on doit (obligation)",
        ("nous devons", "wir müssen"): "nous devons (obligation)",
        ("vous devez", "ihr müsst"): "vous devez (obligation)",
        ("ils/elles/Vous doivent", "sie/Sie müssen"): "ils/elles/vous doivent (obligation)",
        ("je dois", "ich soll"): "je dois (conseil / devoir moral)",
        ("tu dois", "du sollst"): "tu dois (conseil / devoir moral)",
        ("il/elle/on doit", "er/sie/es soll"): "il/elle/on doit (conseil / devoir moral)",
        ("nous devons", "wir sollen"): "nous devons (conseil / devoir moral)",
        ("vous devez", "ihr sollt"): "vous devez (conseil / devoir moral)",
        ("ils/elles/Vous doivent", "sie/Sie sollen"): "ils/elles/vous doivent (conseil / devoir moral)",
        ("tu peux", "du kannst"): "tu peux (capacité)",
        ("il/elle/on peut", "er/sie/es kann"): "il/elle/on peut (capacité)",
        ("vous pouvez", "ihr könnt"): "vous pouvez (capacité)",
        ("ils/elles/Vous peuvent", "sie/Sie können"): "ils/elles/vous peuvent (capacité)",
        ("j'ai la permission, je peux", "ich darf"): "j'ai la permission, je peux (permission)",
    },
}

PAIR_OVERRIDES_PATH = DATA / "lesson_pair_overrides.json"


def _load_pair_overrides() -> dict[str, list[tuple[str, str]]]:
    if not PAIR_OVERRIDES_PATH.exists():
        return {}
    raw = json.loads(PAIR_OVERRIDES_PATH.read_text(encoding="utf-8"))
    overrides: dict[str, list[tuple[str, str]]] = {}
    for lesson_id, pairs in raw.items():
        overrides[str(lesson_id)] = [
            (str(german), str(french)) for german, french in pairs
        ]
    return overrides


PAIR_OVERRIDES = _load_pair_overrides()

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
        r"\[color=#0000FF\]([^[]*?)\[font_size=18\]\((.*?)\)\[/font_size\]\[/color\]",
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
    elif lesson_id in PAIR_OVERRIDES:
        candidates = list(PAIR_OVERRIDES[lesson_id])
    else:
        candidates = extract_exercises(EXERCISES / lesson["exercises"])
        candidates.extend(
            extract_text((COURSES / lesson["course"]).read_text(encoding="utf-8"))
        )

    hints = CONTEXT_HINTS.get(lesson_id, {})
    seen: set[tuple[str, str]] = set()
    result: list[tuple[str, str]] = []
    for german, french in candidates:
        french = hints.get((french, german), french)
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
        "name": {
            "fr": lesson["title"],
            "de": GERMAN_TITLES.get(lesson["id"], lesson["title"]),
        },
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
