#!/usr/bin/env python3
"""Generate exercises for the FR -> DE courses that are not yet in the curriculum.

The script is deterministic and idempotent:
- exercises are written to ``data/exercises/fr_de/<course>.json``
- lesson pair overrides are written to ``data/lesson_pair_overrides.json``
- missing units are appended to ``data/curriculum/fr_de.json``

Run without ``--apply`` to preview.
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DATA = ROOT / "data"
COURSES = DATA / "cours" / "fr_de"
EXERCISES = DATA / "exercises" / "fr_de"
CURRICULUM = DATA / "curriculum" / "fr_de.json"
PAIR_OVERRIDES = DATA / "lesson_pair_overrides.json"

sys.path.insert(0, str(ROOT / "tools"))
import generate_lesson_sheets as sheets  # noqa: E402


def lesson(
    unit: str,
    lesson_id: str,
    title: str,
    course: str,
    prerequisites: list[str],
) -> dict:
    return {
        "unit": unit,
        "id": lesson_id,
        "title": title,
        "course": course,
        "exercises": Path(course).with_suffix(".json").as_posix(),
        "prerequisites": prerequisites,
        "sheet": f"lesson_fr_de_{lesson_id}.json",
    }


UNITS = [
    {
        "id": "u7_conjugaison_avancee",
        "title": "Conjugaison avancée — modes et temps",
        "description": (
            "Conditionnel, futur antérieur, plus-que-parfait, subjonctif, "
            "infinitif et participes."
        ),
    },
    {
        "id": "u8_grammaire_avancee",
        "title": "Grammaire avancée — adverbes, articles et ordre des mots",
        "description": (
            "Adverbes, articles nuls, construction de la phrase, particules "
            "et pronoms."
        ),
    },
    {
        "id": "u9_expressions_et_prononciation",
        "title": "Expressions, quantités et prononciation",
        "description": (
            "Quantités, proverbes, accentuation, alphabet, intonation et sons "
            "spécifiques."
        ),
    },
]

LESSONS = [
    # u7 — conjugaison avancée
    lesson(
        "u7_conjugaison_avancee",
        "l_conditionnel_1",
        "Conditionnel I",
        "Conjugaison/Conditionnel/Conditionnel_I.txt",
        ["l_expressions_courantes"],
    ),
    lesson(
        "u7_conjugaison_avancee",
        "l_conditionnel_2",
        "Conditionnel II",
        "Conjugaison/Conditionnel/Conditionnel_II.txt",
        ["l_conditionnel_1"],
    ),
    lesson(
        "u7_conjugaison_avancee",
        "l_futur_anterieur",
        "Futur antérieur",
        "Conjugaison/Indicatif/Futur_Anterieur.txt",
        ["l_conditionnel_2"],
    ),
    lesson(
        "u7_conjugaison_avancee",
        "l_plus_que_parfait",
        "Plus-que-parfait",
        "Conjugaison/Indicatif/Plus_Que_Parfait.txt",
        ["l_futur_anterieur"],
    ),
    lesson(
        "u7_conjugaison_avancee",
        "l_subjonctif_1",
        "Subjonctif I",
        "Conjugaison/Subjonctif/Subjonctif_I.txt",
        ["l_plus_que_parfait"],
    ),
    lesson(
        "u7_conjugaison_avancee",
        "l_subjonctif_2",
        "Subjonctif II",
        "Conjugaison/Subjonctif/Subjonctif_II.txt",
        ["l_subjonctif_1"],
    ),
    lesson(
        "u7_conjugaison_avancee",
        "l_infinitif",
        "Infinitif",
        "Conjugaison/Formes/Infinitif.txt",
        ["l_subjonctif_2"],
    ),
    lesson(
        "u7_conjugaison_avancee",
        "l_participe_passe",
        "Participe passé",
        "Conjugaison/Formes/Participe_Passe.txt",
        ["l_infinitif"],
    ),
    lesson(
        "u7_conjugaison_avancee",
        "l_participe_present",
        "Participe présent",
        "Conjugaison/Formes/Participe_Present.txt",
        ["l_participe_passe"],
    ),
    lesson(
        "u7_conjugaison_avancee",
        "l_verbes_faibles",
        "Verbes faibles",
        "Conjugaison/Types_de_Verbes/Verbes_Faibles.txt",
        ["l_participe_present"],
    ),
    lesson(
        "u7_conjugaison_avancee",
        "l_verbes_forts",
        "Verbes forts",
        "Conjugaison/Types_de_Verbes/Verbes_Forts.txt",
        ["l_verbes_faibles"],
    ),
    lesson(
        "u7_conjugaison_avancee",
        "l_verbes_mixtes",
        "Verbes mixtes",
        "Conjugaison/Types_de_Verbes/Verbes_Mixtes.txt",
        ["l_verbes_forts"],
    ),
    lesson(
        "u7_conjugaison_avancee",
        "l_verbes_particules_inseparables",
        "Verbes à particules inséparables",
        "Conjugaison/Types_de_Verbes/Verbes_a_Particules_Inseparables.txt",
        ["l_verbes_mixtes"],
    ),
    # u8 — grammaire avancée
    lesson(
        "u8_grammaire_avancee",
        "l_adverbes_lieu",
        "Adverbes de lieu",
        "Grammaire/Adverbes/Lieu.txt",
        ["l_verbes_particules_inseparables"],
    ),
    lesson(
        "u8_grammaire_avancee",
        "l_adverbes_maniere",
        "Adverbes de manière",
        "Grammaire/Adverbes/Maniere.txt",
        ["l_adverbes_lieu"],
    ),
    lesson(
        "u8_grammaire_avancee",
        "l_adverbes_temps",
        "Adverbes de temps",
        "Grammaire/Adverbes/Temps.txt",
        ["l_adverbes_maniere"],
    ),
    lesson(
        "u8_grammaire_avancee",
        "l_articles_nuls",
        "Articles nuls",
        "Grammaire/Articles/Articles_Nuls.txt",
        ["l_adverbes_temps"],
    ),
    lesson(
        "u8_grammaire_avancee",
        "l_construction_phrase",
        "Construction de la phrase",
        "Grammaire/Bases/Construction_de_la_phrase.txt",
        ["l_articles_nuls"],
    ),
    lesson(
        "u8_grammaire_avancee",
        "l_ordre_des_mots",
        "Ordre des mots",
        "Grammaire/Bases/Ordre_des_mots.txt",
        ["l_construction_phrase"],
    ),
    lesson(
        "u8_grammaire_avancee",
        "l_particules_modalite",
        "Particules de modalité",
        "Grammaire/Particules/Particules_de_modalite.txt",
        ["l_ordre_des_mots"],
    ),
    lesson(
        "u8_grammaire_avancee",
        "l_particules_negation",
        "Particules de négation",
        "Grammaire/Particules/Particules_de_negation.txt",
        ["l_particules_modalite"],
    ),
    lesson(
        "u8_grammaire_avancee",
        "l_prepositions_genitif",
        "Prépositions avec le génitif",
        "Grammaire/Prepositions/Avec_Genitif.txt",
        ["l_particules_negation"],
    ),
    lesson(
        "u8_grammaire_avancee",
        "l_pronoms_demonstratifs",
        "Pronoms démonstratifs",
        "Grammaire/Pronoms/Demonstratifs.txt",
        ["l_prepositions_genitif"],
    ),
    lesson(
        "u8_grammaire_avancee",
        "l_pronoms_indefinis",
        "Pronoms indéfinis",
        "Grammaire/Pronoms/Indefinis.txt",
        ["l_pronoms_demonstratifs"],
    ),
    # u9 — expressions et prononciation
    lesson(
        "u9_expressions_et_prononciation",
        "l_expressions_quantite",
        "Expressions de quantité",
        "Nombres/Expressions_de_Quantite.txt",
        ["l_pronoms_indefinis"],
    ),
    lesson(
        "u9_expressions_et_prononciation",
        "l_proverbes",
        "Proverbes",
        "Expressions_Idiomatiques/Proverbes.txt",
        ["l_expressions_quantite"],
    ),
    lesson(
        "u9_expressions_et_prononciation",
        "l_accentuation",
        "Accentuation",
        "Prononciation/Accentuation.txt",
        ["l_proverbes"],
    ),
    lesson(
        "u9_expressions_et_prononciation",
        "l_alphabet",
        "Alphabet",
        "Prononciation/Alphabet.txt",
        ["l_accentuation"],
    ),
    lesson(
        "u9_expressions_et_prononciation",
        "l_intonation",
        "Intonation",
        "Prononciation/Intonation.txt",
        ["l_alphabet"],
    ),
    lesson(
        "u9_expressions_et_prononciation",
        "l_sons_specifiques",
        "Sons spécifiques",
        "Prononciation/Sons_Specifiques.txt",
        ["l_intonation"],
    ),
]

# Pairs are (German, French).
MANUAL_PAIRS: dict[str, list[tuple[str, str]]] = {
    "l_conditionnel_1": [
        ("ich mache", "je fasse"),
        ("du machest", "tu fasses"),
        ("er/sie/es mache", "il/elle fasse"),
        ("wir machen", "nous fassions"),
        ("ihr machet", "vous fassiez"),
        ("sie/Sie machen", "ils/elles fassent"),
        ("ich sei", "je sois"),
        ("du seiest", "tu sois"),
        ("er/sie/es sei", "il/elle soit"),
        ("wir seien", "nous soyons"),
        ("ihr seiet", "vous soyez"),
        ("sie/Sie seien", "ils/elles soient"),
        ("Er sagte, er gehe morgen ins Kino.", "Il a dit qu'il irait au cinéma demain."),
        ("Es sei denn, dass das Wetter schlecht werde.", "À moins que le temps ne se gâte."),
        ("Er sagte, er habe Zeit.", "Il a dit qu'il avait du temps."),
        ("Er sagte, er hätte Zeit.", "Il a dit qu'il aurait du temps."),
    ],
    "l_participe_present": [
        ("lernend", "apprenant"),
        ("spielend", "jouant"),
        ("arbeitend", "travaillant"),
        ("laufend", "courant"),
        ("Der lernende Schüler", "L'élève qui apprend"),
        ("Der Spielende", "Le joueur"),
        ("Die Arbeitende", "La travailleuse"),
        ("Das Laufende", "Le coureur"),
        ("Der bellende Hund", "Le chien qui aboie"),
        ("Eine laufende Frau", "Une femme qui court"),
        ("Das Buch gehört dem Lesenden", "Le livre appartient au lecteur"),
        ("Der Hund, bellend, lief weg", "Le chien, aboyant, s'est enfui"),
    ],
    "l_subjonctif_1": [
        ("ich mache", "je fasse"),
        ("du machest", "tu fasses"),
        ("er/sie/es mache", "il/elle fasse"),
        ("wir machen", "nous fassions"),
        ("ihr machet", "vous fassiez"),
        ("sie/Sie machen", "ils/elles fassent"),
        ("ich habe", "j'aie"),
        ("du habest", "tu aies"),
        ("er/sie/es habe", "il/elle ait"),
        ("wir haben", "nous ayons"),
        ("ihr habet", "vous ayez"),
        ("sie/Sie haben", "ils/elles aient"),
        ("Er sagte, er sei glücklich.", "Il a dit qu'il était heureux."),
        ("Er lebe hoch!", "Qu'il vive longtemps !"),
    ],
    "l_verbes_mixtes": [
        ("denken", "penser"),
        ("bringen", "apporter"),
        ("wissen", "savoir"),
        ("kennen", "connaître"),
        ("brennen", "brûler"),
        ("nennen", "nommer"),
        ("rennen", "courir"),
        ("ich denke", "je pense"),
        ("du denkst", "tu penses"),
        ("er/sie denkt", "il/elle pense"),
        ("wir denken", "nous pensons"),
        ("ihr denkt", "vous pensez"),
        ("sie denken", "ils/elles pensent"),
        ("ich dachte", "je pensais"),
        ("du dachtest", "tu pensais"),
        ("er/sie dachte", "il/elle pensait"),
        ("wir dachten", "nous pensions"),
        ("ihr dachtet", "vous pensiez"),
        ("sie dachten", "ils/elles pensaient"),
        ("gedacht", "pensé"),
        ("gebracht", "apporté"),
        ("gewusst", "su"),
        ("gekannt", "connu"),
        ("gebrannt", "brûlé"),
        ("genannt", "nommé"),
        ("gerannt", "couru"),
    ],
    "l_proverbes": [
        ("Der Apfel fällt nicht weit vom Stamm.", "Tel père, tel fils."),
        ("Morgenstund hat Gold im Mund.", "L'avenir appartient à ceux qui se lèvent tôt."),
        ("Wer anderen eine Grube gräbt, fällt selbst hinein.", "Tel est pris qui croyait prendre."),
        ("Eine Hand wäscht die andere.", "Un service en vaut un autre."),
        ("Übung macht den Meister.", "C'est en forgeant qu'on devient forgeron."),
        ("Ich habe lange geübt; Übung macht den Meister!", "J'ai beaucoup pratiqué ; c'est en forgeant qu'on devient forgeron !"),
        ("Vorsicht! Wer anderen eine Grube gräbt, fällt selbst hinein.", "Attention ! Tel est pris qui croyait prendre."),
        ("Keine Sorge, eine Hand wäscht die andere.", "Ne t'inquiète pas, un service en vaut un autre."),
    ],
    "l_construction_phrase": [
        ("Ich gehe ins Kino.", "Je vais au cinéma."),
        ("Er liest ein Buch.", "Il lit un livre."),
        ("Ich will einen Film sehen.", "Je veux voir un film."),
        ("Er hat das Haus verlassen.", "Il a quitté la maison."),
        ("Gehen Sie ins Kino?", "Allez-vous au cinéma ?"),
        ("Liest du ein Buch?", "Lis-tu un livre ?"),
        ("Wann kommst du?", "Quand viens-tu ?"),
        ("Wo wohnt er?", "Où habite-t-il ?"),
        ("Ich weiß, dass er ins Kino geht.", "Je sais qu'il va au cinéma."),
        ("Er sagt, dass er ein Buch liest.", "Il dit qu'il lit un livre."),
        ("Er fährt jeden Tag mit dem Bus zur Arbeit.", "Il va tous les jours au travail en bus."),
        ("Wir haben gestern wegen des Wetters zu Hause geblieben.", "Nous sommes restés hier à la maison à cause du temps."),
    ],
    "l_prepositions_genitif": [
        ("Angesichts der Tatsache", "en vue de la réalité"),
        ("Während des Unterrichts", "pendant le cours"),
        ("Trotz des Regens", "malgré la pluie"),
        ("Wegen des Unfalls", "à cause de l'accident"),
        ("Innerhalb der Stadt", "à l'intérieur de la ville"),
        ("Außerhalb des Gebäudes", "en dehors du bâtiment"),
        ("Während des Jahres", "pendant l'année"),
        ("Wegen des Wetters", "à cause du temps"),
        ("Angesichts der Flüchtlingskrise", "en vue de la crise des réfugiés"),
        ("Innerhalb einer Woche", "dans une semaine"),
        ("Trotz ihrer Bemühungen", "malgré ses efforts"),
    ],
    "l_accentuation": [
        ("Wasser", "eau"),
        ("Hausaufgabe", "devoir à la maison"),
        ("verstehen", "comprendre"),
        ("aufstehen", "se lever"),
        ("Restaurant", "restaurant"),
        ("Bücherschrank", "bibliothèque (meuble)"),
        ("hochwertig", "de haute qualité"),
        ("Betonung", "accentuation"),
        ("Silbe", "syllabe"),
        ("Akzent", "accent"),
    ],
    "l_alphabet": [
        ("Apfel", "pomme"),
        ("Brot", "pain"),
        ("Café", "café"),
        ("Deutsch", "allemand"),
        ("Elefant", "éléphant"),
        ("Fisch", "poisson"),
        ("Garten", "jardin"),
        ("Haus", "maison"),
        ("Insel", "île"),
        ("Jahr", "année"),
        ("Katze", "chat"),
        ("Lampe", "lampe"),
        ("Mann", "homme"),
        ("Nacht", "nuit"),
        ("Obst", "fruit"),
        ("Polizei", "police"),
        ("Quelle", "source"),
        ("Reise", "voyage"),
        ("Straße", "rue"),
        ("Äpfel", "pommes"),
    ],
    "l_verbes_forts": [
        ("sehen", "voir"),
        ("ich sehe", "je vois"),
        ("du siehst", "tu vois"),
        ("er/sie/es sieht", "il/elle voit"),
        ("ich sah", "je voyais"),
        ("du sahst", "tu voyais"),
        ("gesehen", "vu"),
        ("lesen", "lire"),
        ("ich lese", "je lis"),
        ("du liest", "tu lis"),
        ("ich las", "je lisais"),
        ("gelesen", "lu"),
        ("schreiben", "écrire"),
        ("ich schreibe", "j'écris"),
        ("du schreibst", "tu écris"),
        ("ich schrieb", "j'écrivais"),
        ("geschrieben", "écrit"),
        ("singen", "chanter"),
        ("ich singe", "je chante"),
        ("ich sang", "je chantais"),
        ("gesungen", "chanté"),
        ("nehmen", "prendre"),
        ("ich nehme", "je prends"),
        ("du nimmst", "tu prends"),
        ("ich nahm", "je prenais"),
        ("genommen", "pris"),
    ],
    "l_adverbes_maniere": [
        ("klugerweise", "intelligemment"),
        ("schnell", "rapidement"),
        ("vorsichtigerweise", "prudemment"),
        ("leise", "silencieusement"),
        ("glücklicherweise", "heureusement"),
        ("traurigerweise", "tristement"),
        ("notgedrungen", "par nécessité"),
        ("übungsweise", "par exercice"),
        ("zufällig", "par hasard"),
        ("gut", "bien"),
        ("schnell", "vite"),
        ("langsam", "lentement"),
        ("laut", "fort"),
        ("leise", "doucement"),
        ("freundlich", "amicalement"),
        ("natürlich", "naturellement"),
        ("Er hat es klugerweise gemacht.", "Il l'a fait intelligemment."),
        ("Er spricht ruhig.", "Il parle calmement."),
        ("Langsam fuhren sie weiter.", "Ils continuèrent lentement."),
        ("Er hat es sorgfältig gemacht.", "Il l'a fait soigneusement."),
    ],
    "l_ordre_des_mots": [
        ("Morgen gehe ich in die Stadt.", "Demain, je vais en ville."),
        ("Weil er müde ist", "Parce qu'il est fatigué"),
        ("Das Buch, das er liest", "Le livre qu'il lit"),
        ("Ich fahre morgen mit dem Zug nach Berlin.", "Je vais à Berlin en train demain."),
        ("Nach Berlin fahre ich morgen mit dem Zug.", "À Berlin, je vais en train demain."),
        ("Ich gehe morgen in die Stadt.", "Je vais en ville demain."),
        ("Er bleibt zu Hause, weil er müde ist.", "Il reste à la maison parce qu'il est fatigué."),
        ("Das Buch, das er liest, ist interessant.", "Le livre qu'il lit est intéressant."),
        ("Kannst du mir helfen?", "Peux-tu m'aider ?"),
        ("Wo wohnst du?", "Où habites-tu ?"),
        ("Ich weiß, dass er kommt.", "Je sais qu'il vient."),
        ("Wann kommst du nach Hause?", "Quand rentres-tu à la maison ?"),
    ],
    "l_particules_negation": [
        ("Ich spreche nicht", "Je ne parle pas"),
        ("Er ist nicht glücklich", "Il n'est pas heureux"),
        ("Sie arbeitet heute nicht", "Elle ne travaille pas aujourd'hui"),
        ("Lies das Buch nicht", "Ne lis pas le livre"),
        ("Er hat das Buch nicht gelesen", "Il n'a pas lu le livre"),
        ("Ich habe kein Buch", "Je n'ai pas de livre"),
        ("Du hast keine Zeit", "Tu n'as pas de temps"),
        ("Er hat keinen Hund", "Il n'a pas de chien"),
        ("Kein Mann", "aucun homme (nominatif)"),
        ("Keinen Mann", "aucun homme (accusatif)"),
        ("Keine Frau", "aucune femme (nominatif)"),
        ("Keine Frau", "aucune femme (accusatif)"),
        ("Kein Buch", "aucun livre (nominatif)"),
        ("Kein Buch", "aucun livre (accusatif)"),
        ("Ich habe keinen einzigen Freund", "Je n'ai pas un seul ami"),
        ("Er hat nie gelogen", "Il n'a jamais menti"),
        ("Sie hat keine Freunde", "Elle n'a pas d'amis"),
        ("Ich bin nicht müde", "Je ne suis pas fatigué"),
        ("Ich habe kein Geld", "Je n'ai pas d'argent"),
        ("Es gibt nichts", "Il n'y a rien"),
    ],
    "l_pronoms_demonstratifs": [
        ("dieser", "ce (nominatif masculin)"),
        ("diese", "cette (nominatif féminin)"),
        ("dieses", "ce (nominatif neutre)"),
        ("diese", "ces (nominatif pluriel)"),
        ("diesen", "ce (accusatif masculin)"),
        ("diese", "cette (accusatif féminin)"),
        ("dieses", "ce (accusatif neutre)"),
        ("diese", "ces (accusatif pluriel)"),
        ("diesem", "à ce (datif masculin)"),
        ("dieser", "à cette (datif féminin)"),
        ("diesem", "à ce (datif neutre)"),
        ("diesen", "à ces (datif pluriel)"),
        ("dieses", "de ce (génitif masculin)"),
        ("dieser", "de cette (génitif féminin)"),
        ("dieses", "de ce (génitif neutre)"),
        ("dieser", "de ces (génitif pluriel)"),
        ("jener", "celui-là (nominatif masculin)"),
        ("jene", "celle-là (nominatif féminin)"),
        ("jenes", "celui-là (nominatif neutre)"),
        ("jene", "ceux-là (nominatif pluriel)"),
        ("Jenes Haus gehört meiner Tante.", "Cette maison-là appartient à ma tante."),
        ("Ich mag diesen Kuchen, nicht jenen.", "J'aime ce gâteau-ci, pas celui-là."),
        ("Dieses Buch ist interessant, aber jenes ist langweilig.", "Ce livre-ci est intéressant, mais celui-là est ennuyeux."),
        ("Jener Herr dort drüben ist der Direktor.", "Cet homme là-bas est le directeur."),
    ],
    "l_verbes_particules_inseparables": [
        ("besuchen", "visiter"),
        ("empfehlen", "recommander"),
        ("entdecken", "découvrir"),
        ("erklären", "expliquer"),
        ("genießen", "profiter"),
        ("missverstehen", "mal comprendre"),
        ("vergessen", "oublier"),
        ("zerstören", "détruire"),
        ("Wir besuchen morgen den Zoo.", "Nous visitons le zoo demain."),
        ("Ich erkläre das Problem.", "J'explique le problème."),
        ("Wir haben das Schloss entdeckt.", "Nous avons découvert le château."),
        ("Er misst den Tisch.", "Il mesure la table."),
        ("Er missversteht die Aufgabe.", "Il comprend mal la tâche."),
        ("Der Hund zerbeißt den Schuh.", "Le chien déchire la chaussure avec ses dents."),
    ],
}

BAD_FRENCH = {
    "est",
    "poli",
    "formel",
    "sujet + auxiliaire",
    "haben/sein",
    "incorrect en allemand",
    "eins",
    "tsvai",
    "drai",
    "fir",
    "fuenf",
    "zeks",
    "ziiben",
    "aht",
    "noin",
    "tsen",
}

GERMAN_MARKERS = {
    "ich",
    "er",
    "sie",
    "wir",
    "ihr",
    "der",
    "die",
    "das",
    "den",
    "dem",
    "ein",
    "eine",
    "einen",
    "einem",
    "eines",
    "und",
    "nicht",
    "ist",
    "sind",
    "habe",
    "hat",
    "gibt",
    "jemand",
    "niemand",
    "etwas",
    "nichts",
    "irgendwo",
    "nirgendwo",
    "kann",
    "muss",
    "will",
    "sein",
    "im",
    "mit",
    "zu",
    "nach",
    "von",
    "für",
    "auf",
    "aus",
    "bei",
    "um",
}

SKIP_FRENCH: dict[str, set[str]] = {}

SKIP_PAIRS: dict[str, set[tuple[str, str]]] = {}


def words(text: str) -> set[str]:
    return set(re.findall(r"[A-Za-zÄÖÜäöüß]+", text.lower()))


def is_good_pair(german: str, french: str) -> bool:
    german = german.strip()
    french = french.strip()
    if not german or not french:
        return False
    if german.lower() == french.lower():
        return False
    if len(german) > 200 or len(french) > 200:
        return False
    for text in (german, french):
        if any(char in text for char in "()[]/"):
            return False
        if any(token in text for token in ("=>", "->", "→", "__________")):
            return False
    if french.lower() in BAD_FRENCH:
        return False
    if french.lower().startswith(("ex :", "ex:")):
        return False
    if german.endswith("-"):
        return False
    if ("?" in german) != ("?" in french):
        return False
    if ("!" in german) != ("!" in french):
        return False
    if words(german) & GERMAN_MARKERS and words(french) & GERMAN_MARKERS:
        return False
    return True


def pairs_for(lesson_data: dict) -> list[tuple[str, str]]:
    lesson_id = lesson_data["id"]
    if lesson_id in MANUAL_PAIRS:
        return list(MANUAL_PAIRS[lesson_id])

    course_path = COURSES / lesson_data["course"]
    if not course_path.exists():
        raise SystemExit(f"missing course: {course_path}")
    raw_pairs = sheets.extract_text(course_path.read_text(encoding="utf-8"))
    skip_french = SKIP_FRENCH.get(lesson_id, set())
    skip_pairs = SKIP_PAIRS.get(lesson_id, set())
    return [
        (german, french)
        for german, french in raw_pairs
        if is_good_pair(german, french)
        and french.lower() not in skip_french
        and (german, french) not in skip_pairs
    ]


def grouped_pairs(lesson_data: dict) -> list[tuple[str, list[str]]]:
    """Return one entry per French prompt, with every accepted German answer."""
    grouped: dict[str, list[str]] = {}
    for german, french in pairs_for(lesson_data):
        german = german.strip()
        french = french.strip()
        if not german or not french:
            continue
        answers = grouped.setdefault(french, [])
        if german not in answers:
            answers.append(german)
    return [(french, answers) for french, answers in grouped.items()]


def make_exercise_file(lesson_data: dict) -> dict:
    groups = grouped_pairs(lesson_data)
    if len(groups) < 8:
        raise SystemExit(
            f"{lesson_data['id']}: only {len(groups)} usable pairs (need at least 8)"
        )
    groups = groups[:20]
    exercises = []
    for index, (french, answers) in enumerate(groups, start=1):
        explanation = "Traduire en allemand."
        if len(answers) > 1:
            explanation = "Traduire en allemand. Plusieurs réponses sont acceptées."
        exercises.append(
            {
                "id": f"{lesson_data['id']}_ex_{index:02d}",
                "type": "typing",
                "prompt": french,
                "answer": answers,
                "explanation": explanation,
            }
        )
    return {
        "schema": 1,
        "lesson": lesson_data["id"],
        "src": "fr",
        "dst": "de",
        "title": f"{lesson_data['title']} — exercices",
        "subtopics": [
            {
                "id": f"{lesson_data['id']}_sub_01",
                "title": "Traductions",
                "exercises": exercises,
            }
        ],
    }


def override_pairs(lesson_data: dict) -> list[list[str]]:
    return [[answers[0], french] for french, answers in grouped_pairs(lesson_data)[:20]]


def update_curriculum(lessons: list[dict]) -> dict:
    curriculum = json.loads(CURRICULUM.read_text(encoding="utf-8"))
    existing_units = {unit["id"] for unit in curriculum["units"]}
    existing_lessons = {
        lesson["id"]: lesson
        for unit in curriculum["units"]
        for lesson in unit["lessons"]
    }

    for unit_def in UNITS:
        if unit_def["id"] not in existing_units:
            curriculum["units"].append(
                {
                    "id": unit_def["id"],
                    "title": unit_def["title"],
                    "description": unit_def["description"],
                    "lessons": [],
                }
            )
            existing_units.add(unit_def["id"])

    units_by_id = {unit["id"]: unit for unit in curriculum["units"]}
    for lesson_data in lessons:
        target = units_by_id[lesson_data["unit"]]
        payload = {
            "id": lesson_data["id"],
            "title": lesson_data["title"],
            "course": lesson_data["course"],
            "exercises": lesson_data["exercises"],
            "prerequisites": lesson_data["prerequisites"],
            "sheet": lesson_data["sheet"],
        }
        if lesson_data["id"] in existing_lessons:
            existing_lessons[lesson_data["id"]].update(payload)
        else:
            target["lessons"].append(payload)
            existing_lessons[lesson_data["id"]] = payload
    return curriculum


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true", help="write files")
    args = parser.parse_args()

    exercise_files = {}
    overrides = {}
    for lesson_data in LESSONS:
        exercise_files[lesson_data["id"]] = make_exercise_file(lesson_data)
        overrides[lesson_data["id"]] = override_pairs(lesson_data)

    curriculum = update_curriculum(LESSONS)

    print(f"{len(LESSONS)} lessons")
    for lesson_data in LESSONS:
        groups = grouped_pairs(lesson_data)
        print(f"  {lesson_data['id']}: {len(groups)} prompts, {min(len(groups), 20)} exercises")

    if not args.apply:
        print("\nDry run. Use --apply to write files.")
        return 0

    for lesson_data in LESSONS:
        path = EXERCISES / lesson_data["exercises"]
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(
            json.dumps(exercise_files[lesson_data["id"]], ensure_ascii=False, indent="\t")
            + "\n",
            encoding="utf-8",
        )
        print(f"wrote {path.relative_to(ROOT)}")

    PAIR_OVERRIDES.write_text(
        json.dumps(overrides, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )
    print(f"wrote {PAIR_OVERRIDES.relative_to(ROOT)}")

    CURRICULUM.write_text(
        json.dumps(curriculum, ensure_ascii=False, indent="\t") + "\n",
        encoding="utf-8",
    )
    print(f"wrote {CURRICULUM.relative_to(ROOT)}")
    print("\nNext: python tools/generate_lesson_sheets.py --apply")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
