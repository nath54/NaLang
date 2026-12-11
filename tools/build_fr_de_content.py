#!/usr/bin/env python3
"""Generate the fr->de curriculum and exercise banks.

The course texts already exist under data/cours/fr_de/.
This script creates:
  - data/curriculum/fr_de.json
  - data/exercises/fr_de/<same relative path>.json

Run from the repository root:
  python tools/build_fr_de_content.py
"""

from __future__ import annotations

import json
from pathlib import Path

from add_cloze_translations import TRANSLATIONS as CLOZE_TRANSLATIONS

ROOT = Path(__file__).resolve().parents[1]
COURSES_DIR = ROOT / "data" / "cours" / "fr_de"
EXERCISES_DIR = ROOT / "data" / "exercises" / "fr_de"
CURRICULUM_PATH = ROOT / "data" / "curriculum" / "fr_de.json"


def mcq(prompt: str, choices: list[str], answer: int, explanation: str) -> dict:
    return {
        "type": "mcq",
        "prompt": prompt,
        "choices": choices,
        "answer": answer,
        "explanation": explanation,
    }


def cloze(prompt: str, answer: str | list[str], explanation: str) -> dict:
    if isinstance(answer, str):
        answer = [answer]
    return {
        "type": "cloze",
        "prompt": prompt,
        "answer": answer,
        "explanation": explanation,
    }


def typing(prompt: str, answer: str | list[str], explanation: str) -> dict:
    if isinstance(answer, str):
        answer = [answer]
    return {
        "type": "typing",
        "prompt": prompt,
        "answer": answer,
        "explanation": explanation,
    }


def sub(subtopic_id: str, title: str, exercises: list[dict]) -> dict:
    return {"id": subtopic_id, "title": title, "exercises": exercises}


LESSONS = [
    {
        "id": "l_debutant_alphabet",
        "title": "Alphabet et prononciation",
        "course": "Debutant/Alphabet_et_Prononciation.txt",
        "subtopics": [
            sub("sons", "Sons principaux", [
                mcq("Comment se prononce le « w » allemand ?", ["Comme un v", "Comme un w", "Comme un f"], 0, "En allemand, w se prononce comme le v français : wie → vi."),
                mcq("Comment se prononce le « z » allemand ?", ["ts", "z", "s"], 0, "z se prononce ts : Zeit → tsaïte."),
                cloze("Le « ß » correspond à ___.", "ss", "ß note le son ss."),
                mcq("« sch » se prononce...", ["ch", "sk", "s"], 0, "sch se prononce comme le ch français : Schule → choule."),
            ]),
            sub("umlauts", "Umlauts", [
                mcq("« ä » se prononce comme...", ["è", "a", "é"], 0, "ä est proche du è français."),
                cloze("« schön » signifie ___.", "beau", "schön = beau."),
                typing("Traduire : au-dessus", "über", "über = au-dessus."),
                typing("Traduire : la fille", "das Mädchen", "Mädchen est neutre : das Mädchen. On apprend toujours le nom avec son article."),
            ]),
            sub("alphabet", "Alphabet", [
                mcq("Combien de lettres de base compte l'alphabet allemand ?", ["26", "24", "28"], 0, "L'alphabet allemand utilise les 26 lettres latines, plus ä, ö, ü et ß."),
                cloze("La lettre « ß » s'appelle ___.", "eszett", "ß = eszett."),
                typing("Écrire « école » en allemand.", "Schule", "Schule = école."),
            ]),
        ],
    },
    {
        "id": "l_debutant_salutations",
        "title": "Salutations et se présenter",
        "course": "Debutant/Salutations_et_Se_Presenter.txt",
        "subtopics": [
            sub("salutations", "Salutations", [
                mcq("Bonjour le matin = ___", ["Guten Morgen", "Guten Abend", "Gute Nacht"], 0, "Le matin → Guten Morgen."),
                mcq("Bonsoir = ___", ["Guten Abend", "Guten Morgen", "Hallo"], 0, "Le soir → Guten Abend."),
                cloze("Au revoir = ___.", "Auf Wiedersehen", "Formule de départ → Auf Wiedersehen."),
                typing("Traduire : Salut !", "Hallo!", "Salutation informelle → Hallo!"),
            ]),
            sub("presentation", "Se présenter", [
                mcq("Comment demander le nom (informel) ?", ["Wie heißt du?", "Wie geht es dir?", "Woher kommst du?"], 0, "Nom → Wie heißt du?"),
                cloze("Je m'appelle Anna. = ___.", "Ich heiße Anna.", "Se présenter → Ich heiße Anna."),
                typing("Traduire : Je viens de France.", "Ich komme aus Frankreich.", "Venir de → kommen aus."),
                typing("Traduire : Où habites-tu ?", "Wo wohnst du?", "Habiter → wohnen."),
            ]),
            sub("politesse", "Politesse", [
                mcq("Comment vas-tu ? = ___", ["Wie geht es dir?", "Wie heißt du?", "Wo wohnst du?"], 0, "Comment ça va → Wie geht es dir?"),
                cloze("Enchanté(e). = ___.", "Freut mich.", "Formule de présentation → Freut mich."),
                typing("Traduire : Merci, bien.", "Danke, gut.", "Réponse à Wie geht es dir? → Danke, gut."),
            ]),
        ],
    },
    {
        "id": "l_debutant_pronoms_verbes",
        "title": "Pronoms et verbes essentiels",
        "course": "Debutant/Pronoms_et_Verbes_Essentiels.txt",
        "subtopics": [
            sub("pronoms", "Pronoms", [
                mcq("« wir » signifie...", ["nous", "vous", "ils"], 0, "wir = nous."),
                mcq("« ihr » signifie...", ["vous (pluriel informel)", "ils", "elle"], 0, "ihr = vous, pluriel informel."),
                cloze("« ich » signifie ___.", "je", "ich = je."),
                typing("Traduire : elle", "sie", "sie = elle (ou ils/elles selon le contexte)."),
            ]),
            sub("sein_haben", "sein et haben", [
                mcq("ich ___ Schüler.", ["bin", "bist", "ist"], 0, "sein : ich bin."),
                cloze("du ___ ein Buch.", "hast", "haben : du hast."),
                cloze("er ___ nett.", "ist", "sein : er ist."),
                typing("Traduire : Nous sommes en Allemagne.", "Wir sind in Deutschland.", "sein : wir sind."),
            ]),
            sub("verbes", "Verbes réguliers", [
                mcq("ich ___ in Berlin.", ["wohne", "wohnst", "wohnt"], 0, "wohnen : ich wohne."),
                cloze("du ___ Deutsch.", "lernst", "lernen : du lernst."),
                cloze("er ___ aus Spanien.", "kommt", "kommen : er kommt."),
                typing("Traduire : J'apprends l'allemand.", "Ich lerne Deutsch.", "lernen = apprendre."),
            ]),
        ],
    },
    {
        "id": "l_debutant_nombres",
        "title": "Nombres et âge",
        "course": "Debutant/Nombres_et_Age.txt",
        "subtopics": [
            sub("0_12", "De 0 à 12", [
                mcq("3 = ___", ["drei", "vier", "zwei"], 0, "drei = trois."),
                cloze("5 = ___.", "fünf", "fünf = cinq."),
                cloze("12 = ___.", "zwölf", "zwölf = douze."),
                typing("Traduire : sept", "sieben", "sieben = sept."),
            ]),
            sub("13_99", "De 13 à 99", [
                mcq("21 = ___", ["einundzwanzig", "zwanzigundeins", "zweiundzwanzig"], 0, "21 = einundzwanzig (un + et + vingt)."),
                cloze("32 = ___.", "zweiunddreißig", "32 = zweiunddreißig."),
                cloze("40 = ___.", "vierzig", "40 = vierzig."),
                typing("Traduire : 54", "vierundfünfzig", "54 = vierundfünfzig."),
            ]),
            sub("age", "L'âge", [
                mcq("J'ai 20 ans. = ___", ["Ich bin zwanzig Jahre alt.", "Ich habe zwanzig Jahre.", "Ich bin zwanzig."], 0, "En allemand, on utilise sein pour l'âge : Ich bin ... Jahre alt."),
                cloze("Wie alt ___ du?", "bist", "Question sur l'âge → Wie alt bist du?"),
                typing("Traduire : J'ai dix ans.", "Ich bin zehn Jahre alt.", "sein + Jahre alt."),
            ]),
        ],
    },
    {
        "id": "l_debutant_phrases_questions",
        "title": "Phrases simples et questions",
        "course": "Debutant/Phrases_Simples_et_Questions.txt",
        "subtopics": [
            sub("affirmatif", "Phrases affirmatives", [
                mcq("Quelle phrase est correcte ?", ["Ich trinke Wasser.", "Ich Wasser trinke.", "Trinke ich Wasser."], 0, "Le verbe est en deuxième position : Ich trinke Wasser."),
                cloze("Anna ___ Deutsch.", "lernt", "lernen : Anna lernt."),
                typing("Traduire : Nous habitons à Berlin.", "Wir wohnen in Berlin.", "wohnen + in + ville."),
            ]),
            sub("questions", "Questions", [
                mcq("Comment demander « Où habites-tu ? »", ["Wo wohnst du?", "Was wohnst du?", "Wann wohnst du?"], 0, "Où → wo."),
                cloze("___ kommst du?", "Woher", "D'où → woher."),
                typing("Traduire : Bois-tu de l'eau ?", "Trinkst du Wasser?", "Question fermée : verbe en première position."),
                typing("Traduire : Pourquoi apprends-tu l'allemand ?", "Warum lernst du Deutsch?", "Pourquoi → warum."),
            ]),
            sub("negation", "Négation", [
                mcq("Je n'ai pas de temps. = ___", ["Ich habe keine Zeit.", "Ich habe nicht Zeit.", "Ich habe kein Zeit."], 0, "keine Zeit (féminin) → keine."),
                cloze("Ich trinke ___ Kaffee.", "keinen", "kein + masculin à l'accusatif → keinen."),
                typing("Traduire : Je ne comprends pas.", "Ich verstehe nicht.", "nicht après le verbe."),
            ]),
        ],
    },
    {
        "id": "l_debutant_genres_articles",
        "title": "Genres et articles (débutant)",
        "course": "Debutant/Genres_et_Articles_Debutant.txt",
        "subtopics": [
            sub("articles_definis", "Articles définis", [
                mcq("___ Mann ist Lehrer.", ["Der", "Die", "Das"], 0, "Mann est masculin → der."),
                mcq("___ Frau ist Lehrerin.", ["Der", "Die", "Das"], 1, "Frau est féminin → die."),
                mcq("___ Kind spielt.", ["Der", "Die", "Das"], 2, "Kind est neutre → das."),
                cloze("___ Buch ist interessant.", "Das", "Buch est neutre → das."),
            ]),
            sub("articles_indefinis", "Articles indéfinis", [
                mcq("Das ist ___ Mann.", ["ein", "eine", "einen"], 0, "Mann masculin au nominatif → ein."),
                mcq("Das ist ___ Frau.", ["ein", "eine", "einen"], 1, "Frau féminin au nominatif → eine."),
                cloze("Das ist ___ Kind.", "ein", "Kind neutre au nominatif → ein."),
                typing("Traduire : un livre", "ein Buch", "Buch neutre → ein Buch."),
            ]),
            sub("vocabulaire", "Vocabulaire de base", [
                mcq("Comment dit-on « la table » ?", ["der Tisch", "die Tisch", "das Tisch"], 0, "Tisch est masculin → der Tisch."),
                mcq("Comment dit-on « le livre » ?", ["das Buch", "der Buch", "die Buch"], 0, "Buch est neutre → das Buch."),
                cloze("« la voiture » = ___.", "das Auto", "Auto est neutre → das Auto."),
                typing("Traduire : le chien", "der Hund", "Hund est masculin → der Hund."),
                typing("Traduire : l'école", "die Schule", "Schule est féminin → die Schule."),
            ]),
        ],
    },
    {
        "id": "l_genres",
        "title": "Genres",
        "course": "Grammaire/Bases/Genres.txt",
        "subtopics": [
            sub("masculin", "Masculin", [
                mcq("___ Mann ist Lehrer.", ["Der", "Die", "Das"], 0, "Mann est masculin → der."),
                mcq("___ Tisch ist groß.", ["Der", "Die", "Das"], 0, "Tisch est masculin → der."),
                cloze("Ich sehe ___ Hund.", "den", "Hund est masculin, à l'accusatif → den."),
                typing("Traduire : le père", "der Vater", "Vater est masculin → der Vater."),
            ]),
            sub("feminin", "Féminin", [
                mcq("___ Frau ist Lehrerin.", ["Der", "Die", "Das"], 1, "Frau est féminin → die."),
                cloze("___ Lampe ist neu.", "Die", "Lampe est féminin → die."),
                mcq("Ich sehe ___ Katze.", ["den", "die", "das"], 1, "Katze est féminin, à l'accusatif → die."),
                typing("Traduire : la mère", "die Mutter", "Mutter est féminin → die Mutter."),
            ]),
            sub("neutre", "Neutre", [
                mcq("___ Kind spielt.", ["Der", "Die", "Das"], 2, "Kind est neutre → das."),
                cloze("___ Buch ist interessant.", "Das", "Buch est neutre → das."),
                mcq("Ich sehe ___ Auto.", ["den", "die", "das"], 2, "Auto est neutre, à l'accusatif → das."),
                typing("Traduire : l'enfant", "das Kind", "Kind est neutre → das Kind."),
            ]),
        ],
    },
    {
        "id": "l_cas",
        "title": "Cas grammaticaux",
        "course": "Grammaire/Bases/Cas_grammaticaux.txt",
        "subtopics": [
            sub("nominatif", "Nominatif", [
                mcq("___ Hund bellt.", ["Der", "Den", "Dem"], 0, "Le nominatif marque le sujet → der Hund."),
                cloze("___ Mann kommt.", "Der", "Sujet au nominatif → der Mann."),
                typing("Traduire : l'homme (sujet)", "der Mann", "Nominatif masculin → der Mann."),
            ]),
            sub("accusatif", "Accusatif", [
                mcq("Der Mann sieht ___ Frau.", ["die", "der", "dem"], 0, "Objet direct féminin à l'accusatif → die Frau."),
                cloze("Ich sehe ___ Hund.", "den", "Objet direct masculin à l'accusatif → den Hund."),
                typing("Traduire : l'homme (objet direct)", "den Mann", "Accusatif masculin → den Mann."),
            ]),
            sub("datif", "Datif", [
                mcq("Ich gebe ___ Kind ein Buch.", ["dem", "den", "der"], 0, "Le datif marque le bénéficiaire → dem Kind."),
                cloze("Ich helfe ___ Frau.", "der", "Avec helfen, le complément est au datif → der Frau."),
                typing("Traduire : à l'homme", "dem Mann", "Datif masculin → dem Mann."),
            ]),
            sub("genitif", "Génitif", [
                mcq("Das ist das Auto ___ Mannes.", ["des", "dem", "den"], 0, "Le génitif masculin → des Mannes."),
                cloze("Das Buch ___ Frau ist neu.", "der", "Génitif féminin → der Frau."),
                typing("Traduire : de l'homme", "des Mannes", "Génitif masculin → des Mannes."),
            ]),
        ],
    },
    {
        "id": "l_articles_definis",
        "title": "Articles définis",
        "course": "Grammaire/Articles/Articles_Definis.txt",
        "subtopics": [
            sub("nominatif", "Nominatif", [
                mcq("___ Mann ist Lehrer.", ["Der", "Die", "Das"], 0, "Nominatif masculin → der."),
                mcq("___ Frau ist Ärztin.", ["Der", "Die", "Das"], 1, "Nominatif féminin → die."),
                mcq("___ Kind spielt.", ["Der", "Die", "Das"], 2, "Nominatif neutre → das."),
            ]),
            sub("accusatif", "Accusatif", [
                cloze("Ich sehe ___ Mann.", "den", "Accusatif masculin → den."),
                cloze("Ich sehe ___ Frau.", "die", "Accusatif féminin → die."),
                cloze("Ich sehe ___ Kind.", "das", "Accusatif neutre → das."),
            ]),
            sub("datif", "Datif", [
                cloze("Ich gebe ___ Mann das Buch.", "dem", "Datif masculin → dem."),
                cloze("Ich gebe ___ Frau das Buch.", "der", "Datif féminin → der."),
                cloze("Ich gebe ___ Kind das Buch.", "dem", "Datif neutre → dem."),
            ]),
            sub("genitif", "Génitif", [
                typing("Traduire : le livre de l'homme", "das Buch des Mannes", "Génitif masculin → des Mannes."),
            ]),
        ],
    },
    {
        "id": "l_articles_indefinis",
        "title": "Articles indéfinis",
        "course": "Grammaire/Articles/Articles_Indefinis.txt",
        "subtopics": [
            sub("nominatif", "Nominatif", [
                mcq("Das ist ___ Mann.", ["ein", "eine", "einen"], 0, "Nominatif masculin → ein."),
                mcq("Das ist ___ Frau.", ["ein", "eine", "einen"], 1, "Nominatif féminin → eine."),
                mcq("Das ist ___ Kind.", ["ein", "eine", "einen"], 0, "Nominatif neutre → ein."),
            ]),
            sub("accusatif", "Accusatif", [
                cloze("Ich sehe ___ Mann.", "einen", "Accusatif masculin → einen."),
                cloze("Ich sehe ___ Frau.", "eine", "Accusatif féminin → eine."),
                cloze("Ich sehe ___ Kind.", "ein", "Accusatif neutre → ein."),
            ]),
            sub("datif", "Datif", [
                cloze("Ich gebe ___ Mann ein Buch.", "einem", "Datif masculin → einem."),
                cloze("Ich gebe ___ Frau ein Buch.", "einer", "Datif féminin → einer."),
                cloze("Ich gebe ___ Kind ein Buch.", "einem", "Datif neutre → einem."),
                typing("Traduire : un homme", "ein Mann", "Nominatif masculin → ein Mann."),
            ]),
        ],
    },
    {
        "id": "l_declinaisons_noms",
        "title": "Déclinaisons des noms",
        "course": "Grammaire/Noms/Declinaisons.txt",
        "subtopics": [
            sub("articles", "Articles et cas", [
                mcq("___ Mann kommt.", ["Der", "Den", "Dem"], 0, "Nominatif → der Mann."),
                mcq("Ich sehe ___ Mann.", ["den", "der", "dem"], 0, "Accusatif → den Mann."),
                mcq("Ich helfe ___ Mann.", ["dem", "den", "der"], 0, "Datif → dem Mann."),
                cloze("Das Buch ___ Mannes ist neu.", "des", "Génitif masculin → des Mannes."),
            ]),
            sub("feminin", "Féminin et neutre", [
                cloze("Die Tasche ___ Frau ist rot.", "der", "Génitif féminin → der Frau."),
                cloze("Ich gebe ___ Kind einen Apfel.", "dem", "Datif neutre → dem Kind."),
                cloze("Das Ende ___ Jahres ist nah.", "des", "Génitif neutre → des Jahres."),
            ]),
            sub("noms_faibles", "Noms faibles", [
                cloze("Ich sehe ___ Studenten.", "den", "Nom faible à l'accusatif → den Studenten."),
                typing("Traduire : l'homme (nominatif)", "der Mann", "Nominatif masculin → der Mann."),
                typing("Traduire : de l'homme (génitif)", "des Mannes", "Génitif masculin → des Mannes."),
            ]),
        ],
    },
    {
        "id": "l_pluriel",
        "title": "Pluriel",
        "course": "Grammaire/Noms/Pluriel.txt",
        "subtopics": [
            sub("pluriel_en_e", "Pluriel en -e", [
                mcq("der Tisch → ___", ["die Tische", "die Tischer", "die Tisch"], 0, "Tisch fait son pluriel en -e → die Tische."),
                cloze("der Mann → ___", "die Männer", "Pluriel avec umlaut et -er → die Männer."),
                cloze("die Stadt → ___", "die Städte", "Pluriel avec umlaut et -e → die Städte."),
            ]),
            sub("pluriel_en_en", "Pluriel en -en", [
                mcq("die Frau → ___", ["die Frauen", "die Fraue", "die Fraus"], 0, "Frau fait son pluriel en -en → die Frauen."),
                cloze("die Lampe → ___", "die Lampen", "Pluriel en -n → die Lampen."),
                cloze("der Student → ___", "die Studenten", "Nom faible : pluriel en -en → die Studenten."),
            ]),
            sub("pluriel_en_er", "Pluriel en -er", [
                mcq("das Buch → ___", ["die Bücher", "die Bucher", "die Buchs"], 0, "Buch fait son pluriel en -er avec umlaut → die Bücher."),
                cloze("das Kind → ___", "die Kinder", "Pluriel en -er → die Kinder."),
                cloze("der Apfel → ___", "die Äpfel", "Pluriel avec umlaut → die Äpfel."),
            ]),
            sub("pluriel_en_s", "Pluriel en -s", [
                typing("Traduire : les voitures", "die Autos", "Auto fait son pluriel en -s → die Autos."),
            ]),
        ],
    },
    {
        "id": "l_noms_composes",
        "title": "Noms composés",
        "course": "Grammaire/Noms/Noms_Composes.txt",
        "subtopics": [
            sub("genre", "Genre du composé", [
                mcq("das Haus + die Tür = ___", ["die Haustür", "der Haustür", "das Haustür"], 0, "Le genre du composé est celui du dernier élément : die Tür → die Haustür."),
                mcq("die Küche + der Tisch = ___", ["der Küchentisch", "die Küchentisch", "das Küchentisch"], 0, "Dernier élément der Tisch → der Küchentisch."),
                mcq("das Kind + der Garten = ___", ["der Kindergarten", "das Kindergarten", "die Kindergarten"], 0, "Dernier élément der Garten → der Kindergarten."),
            ]),
            sub("sens", "Sens et traduction", [
                cloze("der Fuß + der Ball = ___", "der Fußball", "Fußball = ballon de football."),
                cloze("die Sonne + der Schein = ___", "der Sonnenschein", "Sonnenschein = rayon de soleil."),
                typing("Traduire : la bouteille d'eau", "die Wasserflasche", "das Wasser + die Flasche → die Wasserflasche."),
                typing("Traduire : la salle de classe", "das Klassenzimmer", "die Klasse + das Zimmer → das Klassenzimmer."),
            ]),
            sub("application", "Application", [
                typing("Traduire : le gâteau aux fraises", "die Erdbeertorte", "die Erdbeere + die Torte → die Erdbeertorte."),
            ]),
        ],
    },
    {
        "id": "l_adjectifs_declinaisons",
        "title": "Déclinaisons des adjectifs",
        "course": "Grammaire/Adjectifs/Declinaisons.txt",
        "subtopics": [
            sub("article_defini", "Après article défini", [
                mcq("Der ___ Mann kommt.", ["alte", "alter", "alten"], 0, "Nominatif masculin avec article défini → -e : der alte Mann."),
                mcq("Ich sehe den ___ Mann.", ["alten", "alter", "alte"], 0, "Accusatif masculin avec article défini → -en : den alten Mann."),
                mcq("Ich helfe dem ___ Mann.", ["alten", "alte", "alter"], 0, "Datif masculin avec article défini → -en : dem alten Mann."),
                cloze("Die ___ Frau ist nett.", "nette", "Nominatif féminin avec article défini → -e : die nette Frau."),
                cloze("Das ___ Kind spielt.", "kleine", "Nominatif neutre avec article défini → -e : das kleine Kind."),
            ]),
            sub("article_indefini", "Après article indéfini", [
                cloze("Ein ___ Mann kommt.", "alter", "Nominatif masculin avec article indéfini → -er : ein alter Mann."),
                cloze("Ich sehe einen ___ Mann.", "alten", "Accusatif masculin avec article indéfini → -en : einen alten Mann."),
                cloze("Ich helfe einem ___ Mann.", "alten", "Datif masculin avec article indéfini → -en : einem alten Mann."),
            ]),
            sub("traduction", "Traduction", [
                typing("Traduire : le vieil homme", "der alte Mann", "Article défini + adjectif → der alte Mann."),
                typing("Traduire : une vieille femme", "eine alte Frau", "Article indéfini + adjectif → eine alte Frau."),
            ]),
        ],
    },
    {
        "id": "l_adjectifs_comparatifs",
        "title": "Comparatifs",
        "course": "Grammaire/Adjectifs/Comparatifs.txt",
        "subtopics": [
            sub("formation", "Formation", [
                mcq("groß → ___", ["größer", "grösster", "groß"], 0, "Comparatif de groß → größer."),
                mcq("alt → ___", ["älter", "alter", "ältester"], 0, "Comparatif de alt → älter."),
                mcq("gut → ___", ["besser", "guter", "gutster"], 0, "Comparatif irrégulier de gut → besser."),
                cloze("klein → ___", "kleiner", "Comparatif régulier → kleiner."),
                cloze("schnell → ___", "schneller", "Comparatif régulier → schneller."),
                cloze("viel → ___", "mehr", "Comparatif irrégulier de viel → mehr."),
            ]),
            sub("comparaison", "Comparaison", [
                typing("Traduire : plus grand que moi", "größer als ich", "Comparatif + als → größer als ich."),
                typing("Traduire : plus intelligent que lui", "intelligenter als er", "Comparatif + als → intelligenter als er."),
            ]),
        ],
    },
    {
        "id": "l_adjectifs_superlatifs",
        "title": "Superlatifs",
        "course": "Grammaire/Adjectifs/Superlatifs.txt",
        "subtopics": [
            sub("formation", "Formation", [
                mcq("groß → ___", ["am größten", "am größer", "am groß"], 0, "Superlatif de groß → am größten."),
                mcq("gut → ___", ["am besten", "am gutsten", "am besser"], 0, "Superlatif irrégulier de gut → am besten."),
                mcq("viel → ___", ["am meisten", "am vielsten", "am mehr"], 0, "Superlatif irrégulier de viel → am meisten."),
                cloze("klein → ___", "am kleinsten", "Superlatif régulier → am kleinsten."),
                cloze("schnell → ___", "am schnellsten", "Superlatif régulier → am schnellsten."),
                cloze("alt → ___", "am ältesten", "Superlatif avec umlaut → am ältesten."),
            ]),
            sub("traduction", "Traduction", [
                typing("Traduire : le plus grand", "der größte", "Superlatif avec article défini → der größte."),
                typing("Traduire : la plus belle", "die schönste", "Superlatif avec article défini → die schönste."),
            ]),
        ],
    },
    {
        "id": "l_pronoms_personnels",
        "title": "Pronoms personnels",
        "course": "Grammaire/Pronoms/Personnels.txt",
        "subtopics": [
            sub("nominatif", "Nominatif", [
                mcq("___ bin Schüler.", ["Ich", "Du", "Er"], 0, "Première personne du singulier → ich."),
                mcq("___ bist Lehrerin.", ["Ich", "Du", "Sie"], 1, "Deuxième personne du singulier → du."),
                typing("Traduire : je", "ich", "Pronom sujet → ich."),
                typing("Traduire : nous", "wir", "Pronom sujet → wir."),
            ]),
            sub("accusatif", "Accusatif", [
                cloze("Ich sehe ___. (lui)", "ihn", "Accusatif masculin → ihn."),
                cloze("Ich sehe ___. (elle)", "sie", "Accusatif féminin → sie."),
                typing("Traduire : tu", "du", "Pronom sujet → du."),
            ]),
            sub("datif", "Datif", [
                cloze("Ich helfe ___. (lui)", "ihm", "Datif masculin → ihm."),
                cloze("Ich helfe ___. (elle)", "ihr", "Datif féminin → ihr."),
                typing("Traduire : ils", "sie", "Pronom sujet → sie."),
            ]),
        ],
    },
    {
        "id": "l_pronoms_possessifs",
        "title": "Pronoms possessifs",
        "course": "Grammaire/Pronoms/Possessifs.txt",
        "subtopics": [
            sub("mon", "Mon / ma / mes", [
                mcq("Das ist ___ Bruder.", ["mein", "meine", "meinen"], 0, "Masculin nominatif → mein Bruder."),
                mcq("Das ist ___ Schwester.", ["mein", "meine", "meinen"], 1, "Féminin nominatif → meine Schwester."),
                cloze("Ich sehe ___ Bruder.", "meinen", "Accusatif masculin → meinen Bruder."),
                cloze("Ich helfe ___ Schwester.", "meiner", "Datif féminin → meiner Schwester."),
                cloze("Das ist ___ Kind.", "mein", "Neutre nominatif → mein Kind."),
                typing("Traduire : mes parents", "meine Eltern", "Pluriel → meine Eltern."),
            ]),
            sub("ton", "Ton / ta / tes", [
                cloze("Das ist ___ Vater.", "dein", "Masculin nominatif → dein Vater."),
                typing("Traduire : ton frère", "dein Bruder", "Masculin nominatif → dein Bruder."),
            ]),
            sub("traduction", "Traduction", [
                typing("Traduire : mon père", "mein Vater", "Masculin nominatif → mein Vater."),
                typing("Traduire : ma mère", "meine Mutter", "Féminin nominatif → meine Mutter."),
            ]),
        ],
    },
    {
        "id": "l_pronoms_reflechis",
        "title": "Pronoms réfléchis",
        "course": "Grammaire/Pronoms/Reflechis.txt",
        "subtopics": [
            sub("formes", "Formes", [
                mcq("Ich freue ___.", ["mich", "mir", "dich"], 0, "Verbe réfléchi à la 1re personne → mich."),
                mcq("Du freust ___.", ["mich", "dich", "sich"], 1, "2e personne → dich."),
                cloze("Er wäscht ___.", "sich", "3e personne → sich."),
                cloze("Wir interessieren ___ für Musik.", "uns", "1re personne du pluriel → uns."),
                cloze("Ihr freut ___.", "euch", "2e personne du pluriel → euch."),
            ]),
            sub("traduction", "Traduction", [
                typing("Traduire : je me lave", "ich wasche mich", "sich waschen → ich wasche mich."),
                typing("Traduire : il s'intéresse à la musique", "er interessiert sich für Musik", "sich interessieren → er interessiert sich."),
                typing("Traduire : nous nous amusons", "wir amüsieren uns", "sich amüsieren → wir amüsieren uns."),
            ]),
        ],
    },
    {
        "id": "l_pronoms_relatifs",
        "title": "Pronoms relatifs",
        "course": "Grammaire/Pronoms/Relatifs.txt",
        "subtopics": [
            sub("nominatif", "Nominatif", [
                mcq("Der Mann, ___ dort steht, ist mein Vater.", ["der", "den", "dem"], 0, "Sujet de la relative → der."),
                cloze("Die Frau, ___ dort steht, ist meine Mutter.", "die", "Sujet féminin → die."),
                cloze("Das Kind, ___ spielt, ist mein Sohn.", "das", "Sujet neutre → das."),
            ]),
            sub("accusatif", "Accusatif", [
                mcq("Der Mann, ___ ich sehe, ist mein Vater.", ["der", "den", "dem"], 1, "Objet direct masculin → den."),
                cloze("Die Bücher, ___ ich lese, sind interessant.", "die", "Objet direct pluriel → die."),
            ]),
            sub("datif", "Datif", [
                mcq("Der Mann, ___ ich helfe, ist mein Vater.", ["der", "den", "dem"], 2, "Avec helfen, datif → dem."),
            ]),
            sub("traduction", "Traduction", [
                typing("Traduire : l'homme qui travaille", "der Mann, der arbeitet", "Relative au nominatif → der."),
                typing("Traduire : la femme que je vois", "die Frau, die ich sehe", "Relative à l'accusatif féminin → die."),
            ]),
        ],
    },
    {
        "id": "l_prepositions_accusatif",
        "title": "Prépositions avec accusatif",
        "course": "Grammaire/Prepositions/Avec_Accusatif.txt",
        "subtopics": [
            sub("durch_fur", "durch / für", [
                mcq("Ich gehe ___ den Park.", ["durch", "für", "ohne"], 0, "durch + accusatif → durch den Park."),
                mcq("Das Geschenk ist ___ dich.", ["durch", "für", "gegen"], 1, "für + accusatif → für dich."),
                typing("Traduire : pour mon frère", "für meinen Bruder", "für + accusatif masculin → für meinen Bruder."),
            ]),
            sub("gegen_ohne_um", "gegen / ohne / um", [
                cloze("Wir spielen ___ die Mannschaft.", "gegen", "gegen + accusatif → gegen die Mannschaft."),
                cloze("Ich komme ___ dich.", "ohne", "ohne + accusatif → ohne dich."),
                cloze("Wir gehen ___ den See.", "um", "um + accusatif → um den See."),
                typing("Traduire : à travers la ville", "durch die Stadt", "durch + accusatif féminin → durch die Stadt."),
                typing("Traduire : sans argent", "ohne Geld", "ohne + accusatif → ohne Geld."),
            ]),
        ],
    },
    {
        "id": "l_prepositions_datif",
        "title": "Prépositions avec datif",
        "course": "Grammaire/Prepositions/Avec_Datif.txt",
        "subtopics": [
            sub("aus_bei_mit", "aus / bei / mit", [
                mcq("Ich komme ___ Deutschland.", ["aus", "von", "bei"], 0, "aus + datif → aus Deutschland."),
                mcq("Ich wohne ___ meiner Mutter.", ["aus", "bei", "mit"], 1, "bei + datif → bei meiner Mutter."),
                cloze("Ich fahre ___ dem Bus.", "mit", "mit + datif → mit dem Bus."),
                typing("Traduire : avec mes amis", "mit meinen Freunden", "mit + datif pluriel → mit meinen Freunden."),
            ]),
            sub("nach_seit_von_zu", "nach / seit / von / zu", [
                cloze("Ich gehe ___ der Schule.", "nach", "nach + datif → nach der Schule."),
                cloze("Ich bin ___ zwei Jahren hier.", "seit", "seit + datif → seit zwei Jahren."),
                cloze("Ich komme ___ der Arbeit.", "von", "von + datif → von der Arbeit."),
                typing("Traduire : chez le médecin", "beim Arzt", "bei + dem → beim Arzt."),
            ]),
        ],
    },
    {
        "id": "l_prepositions_mixtes",
        "title": "Prépositions mixtes",
        "course": "Grammaire/Prepositions/Mixtes.txt",
        "subtopics": [
            sub("mouvement", "Mouvement (accusatif)", [
                mcq("Ich gehe ___ die Schule.", ["in", "in der", "im"], 0, "Mouvement → in + accusatif → in die Schule."),
                cloze("Ich lege das Buch ___ den Tisch.", "auf", "Mouvement → auf + accusatif → auf den Tisch."),
                cloze("Ich gehe ___ den Park.", "in", "Mouvement → in + accusatif → in den Park."),
            ]),
            sub("position", "Position (datif)", [
                mcq("Ich bin ___ Schule.", ["in die", "in der", "ins"], 1, "Position → in + datif → in der Schule."),
                cloze("Das Buch liegt ___ dem Tisch.", "auf", "Position → auf + datif → auf dem Tisch."),
                cloze("Die Katze ist ___ dem Sofa.", "unter", "Position → unter + datif → unter dem Sofa."),
                cloze("Das Bild hängt ___ der Wand.", "an", "Position → an + datif → an der Wand."),
            ]),
            sub("traduction", "Traduction", [
                typing("Traduire : dans la maison", "im Haus", "in + dem → im Haus."),
                typing("Traduire : sur la table", "auf dem Tisch", "Position → auf dem Tisch."),
                typing("Traduire : sous le lit", "unter dem Bett", "Position → unter dem Bett."),
            ]),
        ],
    },
    {
        "id": "l_conjonctions_coordonnantes",
        "title": "Conjonctions coordonnantes",
        "course": "Grammaire/Conjonctions/Coordonnantes.txt",
        "subtopics": [
            sub("und_oder", "und / oder", [
                mcq("Ich möchte Tee ___ Kaffee.", ["und", "aber", "oder"], 2, "Choix → oder."),
                cloze("Ich mag Äpfel ___ Birnen.", "und", "Addition → und."),
                typing("Traduire : ou", "oder", "Conjonction de choix → oder."),
            ]),
            sub("aber_sondern", "aber / sondern", [
                mcq("Ich bin müde, ___ ich arbeite weiter.", ["aber", "und", "oder"], 0, "Opposition → aber."),
                cloze("Er ist nicht mein Bruder, ___ mein Freund.", "sondern", "Correction après négation → sondern."),
                typing("Traduire : mais", "aber", "Opposition → aber."),
            ]),
            sub("denn", "denn", [
                cloze("Ich bleibe zu Hause, ___ ich krank bin.", "denn", "Cause → denn."),
                typing("Traduire : car", "denn", "Cause → denn."),
            ]),
        ],
    },
    {
        "id": "l_conjonctions_subordonnantes",
        "title": "Conjonctions subordonnantes",
        "course": "Grammaire/Conjonctions/Subordonnantes.txt",
        "subtopics": [
            sub("weil_dass", "weil / dass", [
                mcq("Ich bleibe zu Hause, ___ ich krank bin.", ["weil", "dass", "wenn"], 0, "Cause → weil."),
                mcq("Ich weiß, ___ er kommt.", ["weil", "dass", "wenn"], 1, "Proposition complétive → dass."),
                cloze("Er kommt nicht, ___ er krank ist.", "weil", "Cause → weil."),
                cloze("Ich weiß, ___ du recht hast.", "dass", "Complétive → dass."),
            ]),
            sub("wenn", "wenn", [
                cloze("___ ich Zeit habe, lese ich.", "Wenn", "Condition → wenn."),
                typing("Traduire : quand", "wenn", "Temps/condition → wenn."),
            ]),
            sub("traduction", "Traduction", [
                typing("Traduire : parce que", "weil", "Cause → weil."),
                typing("Traduire : que", "dass", "Complétive → dass."),
            ]),
        ],
    },
    {
        "id": "l_verbes_modalite",
        "title": "Verbes de modalité",
        "course": "Conjugaison/Types_de_Verbes/Verbes_de_Modalite.txt",
        "subtopics": [
            sub("kann_muss", "können / müssen", [
                mcq("Ich ___ schwimmen.", ["kann", "muss", "darf"], 0, "Capacité → kann."),
                mcq("Du ___ nach Hause gehen.", ["kannst", "musst", "darfst"], 1, "Obligation → musst."),
                cloze("Er ___ Deutsch sprechen.", "kann", "Capacité → kann."),
                cloze("Wir ___ heute arbeiten.", "müssen", "Obligation → müssen."),
            ]),
            sub("darf_will", "dürfen / wollen", [
                cloze("Ihr ___ hier nicht rauchen.", "dürft", "Interdiction → dürft."),
                cloze("Anna ___ Lehrerin werden.", "will", "Volonté → will."),
            ]),
            sub("traduction", "Traduction", [
                typing("Traduire : je peux", "ich kann", "können → ich kann."),
                typing("Traduire : tu dois", "du musst", "müssen → du musst."),
                typing("Traduire : il veut", "er will", "wollen → er will."),
                typing("Traduire : nous pouvons", "wir können", "können → wir können."),
            ]),
        ],
    },
    {
        "id": "l_verbes_particules_separables",
        "title": "Verbes à particules séparables",
        "course": "Conjugaison/Types_de_Verbes/Verbes_a_Particules_Separables.txt",
        "subtopics": [
            sub("separation", "Séparation", [
                mcq("Quelle phrase est correcte ?", ["Ich stehe um 7 Uhr auf.", "Ich aufstehe um 7 Uhr.", "Ich stehe auf um 7 Uhr."], 0, "La particule auf se place en fin de proposition → Ich stehe um 7 Uhr auf."),
                mcq("Quelle phrase est correcte ?", ["Ich rufe dich an.", "Ich anrufe dich.", "Ich rufe an dich."], 0, "La particule an se place en fin → Ich rufe dich an."),
                mcq("Er ___ heute ___. (einkaufen)", ["kauft ... ein", "einkauft ...", "kauft ein ..."], 0, "einkaufen → er kauft ... ein."),
            ]),
            sub("traduction", "Traduction", [
                typing("Traduire : Je t'appelle demain.", "Ich rufe dich morgen an.", "anrufen → rufe ... an."),
                typing("Traduire : Je me lève à 7 heures.", "Ich stehe um 7 Uhr auf.", "aufstehen → stehe ... auf."),
                typing("Traduire : Je fais les courses.", "Ich kaufe ein.", "einkaufen → kaufe ein."),
                typing("Traduire : Il regarde la télévision.", "Er sieht fern.", "fernsehen → sieht fern."),
                typing("Traduire : Nous faisons les courses aujourd'hui.", "Wir kaufen heute ein.", "einkaufen → kaufen ... ein."),
                typing("Traduire : Elle se lève tôt.", "Sie steht früh auf.", "aufstehen → steht ... auf."),
            ]),
        ],
    },
    {
        "id": "l_verbes_reflechis",
        "title": "Verbes réfléchis",
        "course": "Conjugaison/Types_de_Verbes/Verbes_Reflechis.txt",
        "subtopics": [
            sub("conjugaison", "Conjugaison", [
                mcq("Ich ___ mich für Musik.", ["interessiere", "interessiert", "interessieren"], 0, "1re personne → interessiere."),
                mcq("Er ___ sich die Hände.", ["wäscht", "waschen", "wäschst"], 0, "3e personne → wäscht."),
                cloze("Wir ___ uns.", "amüsieren", "1re personne du pluriel → amüsieren."),
                cloze("Ihr ___ euch.", "freut", "2e personne du pluriel → freut."),
            ]),
            sub("traduction", "Traduction", [
                typing("Traduire : Je m'intéresse à la musique.", "Ich interessiere mich für Musik.", "sich interessieren → ich interessiere mich."),
                typing("Traduire : Il se lave.", "Er wäscht sich.", "sich waschen → er wäscht sich."),
                typing("Traduire : Nous nous amusons.", "Wir amüsieren uns.", "sich amüsieren → wir amüsieren uns."),
                typing("Traduire : Elle se réjouit.", "Sie freut sich.", "sich freuen → sie freut sich."),
            ]),
        ],
    },
    {
        "id": "l_present",
        "title": "Présent",
        "course": "Conjugaison/Indicatif/Present.txt",
        "subtopics": [
            sub("verbes_reguliers", "Verbes réguliers", [
                mcq("Ich ___ Deutsch.", ["lerne", "lernst", "lernt"], 0, "1re personne → lerne."),
                mcq("Du ___ Deutsch.", ["lerne", "lernst", "lernt"], 1, "2e personne → lernst."),
                cloze("Er ___ Deutsch.", "lernt", "3e personne → lernt."),
                cloze("Wir ___ Deutsch.", "lernen", "1re personne du pluriel → lernen."),
            ]),
            sub("sein_haben", "sein / haben", [
                mcq("Ich ___ 20 Jahre alt.", ["bin", "bist", "ist"], 0, "sein → ich bin."),
                mcq("Du ___ Schüler.", ["bin", "bist", "ist"], 1, "sein → du bist."),
                cloze("Er ___ Schüler.", "ist", "sein → er ist."),
                cloze("Wir ___ Schüler.", "sind", "sein → wir sind."),
                mcq("Ich ___ ein Buch.", ["habe", "hast", "hat"], 0, "haben → ich habe."),
                cloze("Du ___ ein Buch.", "hast", "haben → du hast."),
            ]),
            sub("traduction", "Traduction", [
                typing("Traduire : je vais", "ich gehe", "gehen → ich gehe."),
                typing("Traduire : il fait", "er macht", "machen → er macht."),
            ]),
        ],
    },
    {
        "id": "l_preterit",
        "title": "Prétérit",
        "course": "Conjugaison/Indicatif/Preterit.txt",
        "subtopics": [
            sub("verbes_forts", "Verbes forts", [
                mcq("Ich ___ gestern.", ["ging", "gehte", "gegangen"], 0, "Prétérit de gehen → ging."),
                mcq("Er ___ das Buch.", ["las", "leste", "gelesen"], 0, "Prétérit de lesen → las."),
                cloze("Wir ___ gestern.", "kamen", "Prétérit de kommen → kamen."),
                cloze("Sie ___ das Buch.", "las", "Prétérit de lesen → las."),
            ]),
            sub("sein_haben", "sein / haben", [
                cloze("Ich ___ ein Buch.", "hatte", "Prétérit de haben → hatte."),
                cloze("Er ___ müde.", "war", "Prétérit de sein → war."),
            ]),
            sub("traduction", "Traduction", [
                typing("Traduire : je suis allé", "ich ging", "gehen → ich ging."),
                typing("Traduire : il a lu", "er las", "lesen → er las."),
                typing("Traduire : nous sommes venus", "wir kamen", "kommen → wir kamen."),
                typing("Traduire : elle était", "sie war", "sein → sie war."),
            ]),
        ],
    },
    {
        "id": "l_parfait",
        "title": "Parfait",
        "course": "Conjugaison/Indicatif/Parfait.txt",
        "subtopics": [
            sub("haben", "Avec haben", [
                mcq("Ich ___ ein Buch ___.", ["habe ... gelesen", "bin ... gelesen", "hat ... gelesen"], 0, "lesen → habe gelesen."),
                cloze("Wir ___ Deutsch.", "haben gelernt", "lernen → haben gelernt."),
                cloze("Anna ___ ein Buch.", "hat gelesen", "lesen → hat gelesen."),
                cloze("Er ___ das Buch.", "hat gekauft", "kaufen → hat gekauft."),
            ]),
            sub("sein", "Avec sein", [
                mcq("Er ___ nach Hause ___.", ["ist ... gegangen", "hat ... gegangen", "bin ... gegangen"], 0, "gehen → ist gegangen."),
                cloze("Ich ___ nach Hause.", "bin gegangen", "gehen → bin gegangen."),
            ]),
            sub("traduction", "Traduction", [
                typing("Traduire : J'ai appris l'allemand.", "Ich habe Deutsch gelernt.", "lernen → habe gelernt."),
                typing("Traduire : Il est allé à la maison.", "Er ist nach Hause gegangen.", "gehen → ist gegangen."),
                typing("Traduire : Nous avons lu un livre.", "Wir haben ein Buch gelesen.", "lesen → haben gelesen."),
                typing("Traduire : Elle est venue.", "Sie ist gekommen.", "kommen → ist gekommen."),
            ]),
        ],
    },
    {
        "id": "l_futur_simple",
        "title": "Futur simple",
        "course": "Conjugaison/Indicatif/Futur_Simple.txt",
        "subtopics": [
            sub("werden", "werden", [
                mcq("Ich ___ morgen kommen.", ["werde", "wirst", "wird"], 0, "werden → ich werde."),
                mcq("Er ___ morgen kommen.", ["werde", "wirst", "wird"], 2, "werden → er wird."),
                cloze("Wir ___ morgen kommen.", "werden", "werden → wir werden."),
                cloze("Du ___ morgen kommen.", "wirst", "werden → du wirst."),
            ]),
            sub("traduction", "Traduction", [
                typing("Traduire : Je viendrai demain.", "Ich werde morgen kommen.", "werden + infinitif → werde kommen."),
                typing("Traduire : Il apprendra l'allemand.", "Er wird Deutsch lernen.", "werden + infinitif → wird lernen."),
                typing("Traduire : Nous partirons.", "Wir werden gehen.", "werden + infinitif → werden gehen."),
                typing("Traduire : Elle sera là.", "Sie wird da sein.", "werden + infinitif → wird sein."),
            ]),
        ],
    },
    {
        "id": "l_imperatif",
        "title": "Impératif",
        "course": "Conjugaison/Imperatif/Imperatif.txt",
        "subtopics": [
            sub("du_ihr", "du / ihr", [
                mcq("___ bitte! (kommen, du)", ["Komm", "Kommst", "Kommt"], 0, "Impératif du → Komm."),
                mcq("___ bitte! (kommen, ihr)", ["Komm", "Kommst", "Kommt"], 2, "Impératif ihr → Kommt."),
                cloze("___ das Buch! (lesen, du)", "Lies", "Impératif de lesen (du) → Lies."),
                cloze("___ das Buch! (lesen, ihr)", "Lest", "Impératif de lesen (ihr) → Lest."),
            ]),
            sub("sie", "Sie", [
                cloze("___ bitte! (kommen, Sie)", "Kommen Sie", "Impératif de politesse → Kommen Sie."),
            ]),
            sub("traduction", "Traduction", [
                typing("Traduire : Viens ici !", "Komm her!", "Impératif du → Komm her!"),
                typing("Traduire : Lisez le livre !", "Lest das Buch!", "Impératif ihr → Lest."),
                typing("Traduire : Soyez gentil !", "Seien Sie nett!", "Impératif de politesse de sein → Seien Sie."),
            ]),
        ],
    },
    {
        "id": "l_nombres_cardinaux",
        "title": "Nombres cardinaux",
        "course": "Nombres/Cardinaux.txt",
        "subtopics": [
            sub("petits_nombres", "Petits nombres", [
                mcq("eins, zwei, ___", ["drei", "vier", "fünf"], 0, "Suite numérique → drei."),
                mcq("zehn, ___, zwölf", ["elf", "zwölf", "zehn"], 0, "Entre zehn et zwölf → elf."),
                typing("Traduire : sept", "sieben", "7 → sieben."),
                typing("Traduire : douze", "zwölf", "12 → zwölf."),
            ]),
            sub("dizaines", "Dizaines", [
                cloze("20 = ___", "zwanzig", "20 → zwanzig."),
                cloze("30 = ___", "dreißig", "30 → dreißig."),
                cloze("21 = ___", "einundzwanzig", "21 → einundzwanzig."),
                typing("Traduire : cinquante", "fünfzig", "50 → fünfzig."),
            ]),
            sub("grands_nombres", "Grands nombres", [
                cloze("100 = ___", "hundert", "100 → hundert."),
                typing("Traduire : mille", "tausend", "1000 → tausend."),
            ]),
        ],
    },
    {
        "id": "l_nombres_ordinaux",
        "title": "Nombres ordinaux",
        "course": "Nombres/Ordinaux.txt",
        "subtopics": [
            sub("formation", "Formation", [
                mcq("1er = ___", ["erste", "zweite", "dritte"], 0, "1er → erste."),
                mcq("2e = ___", ["erste", "zweite", "dritte"], 1, "2e → zweite."),
                cloze("3e = ___", "dritte", "3e → dritte."),
                cloze("4e = ___", "vierte", "4e → vierte."),
                cloze("5e = ___", "fünfte", "5e → fünfte."),
            ]),
            sub("traduction", "Traduction", [
                typing("Traduire : le premier", "der erste", "Ordinal avec article → der erste."),
                typing("Traduire : la deuxième", "die zweite", "Ordinal avec article → die zweite."),
                typing("Traduire : le dixième", "der zehnte", "Ordinal avec article → der zehnte."),
            ]),
        ],
    },
    {
        "id": "l_salutations",
        "title": "Salutations",
        "course": "Expressions_Idiomatiques/Salutations.txt",
        "subtopics": [
            sub("moments", "Moments de la journée", [
                mcq("Bonjour (matin) = ___", ["Guten Morgen", "Guten Abend", "Gute Nacht"], 0, "Le matin → Guten Morgen."),
                mcq("Bonsoir = ___", ["Guten Morgen", "Guten Abend", "Gute Nacht"], 1, "Le soir → Guten Abend."),
                cloze("Bonne nuit = ___", "Gute Nacht", "Pour dormir → Gute Nacht."),
            ]),
            sub("formules", "Formules", [
                cloze("Au revoir = ___", "Auf Wiedersehen", "Formule de départ → Auf Wiedersehen."),
                typing("Traduire : Salut !", "Hallo!", "Salutation informelle → Hallo!"),
                typing("Traduire : Comment vas-tu ?", "Wie geht es dir?", "Question informelle → Wie geht es dir?"),
                typing("Traduire : À bientôt !", "Bis bald!", "Départ → Bis bald!"),
                typing("Traduire : Merci", "Danke", "Remerciement → Danke."),
            ]),
        ],
    },
    {
        "id": "l_politesse",
        "title": "Politesse",
        "course": "Expressions_Idiomatiques/Politesse.txt",
        "subtopics": [
            sub("formules", "Formules de base", [
                mcq("S'il vous plaît = ___", ["Bitte", "Danke", "Entschuldigung"], 0, "Politesse → Bitte."),
                mcq("Merci = ___", ["Bitte", "Danke", "Entschuldigung"], 1, "Remerciement → Danke."),
                cloze("Excusez-moi = ___", "Entschuldigung", "Excuse → Entschuldigung."),
                cloze("De rien = ___", "Bitte schön", "Réponse à merci → Bitte schön."),
            ]),
            sub("traduction", "Traduction", [
                typing("Traduire : Pardon", "Entschuldigung", "Excuse → Entschuldigung."),
                typing("Traduire : S'il te plaît", "Bitte", "Politesse → Bitte."),
                typing("Traduire : Merci beaucoup", "Vielen Dank", "Remerciement fort → Vielen Dank."),
                typing("Traduire : Je suis désolé", "Es tut mir leid", "Excuse → Es tut mir leid."),
            ]),
        ],
    },
    {
        "id": "l_expressions_courantes",
        "title": "Expressions courantes",
        "course": "Expressions_Idiomatiques/Expressions_Courantes.txt",
        "subtopics": [
            sub("questions", "Questions", [
                mcq("Comment ça va ? = ___", ["Wie geht's?", "Was machst du?", "Wo bist du?"], 0, "Comment ça va → Wie geht's?"),
                cloze("Parlez-vous anglais ? = ___", "Sprechen Sie Englisch?", "Question polie → Sprechen Sie Englisch?"),
                typing("Traduire : Où est la gare ?", "Wo ist der Bahnhof?", "Où → Wo."),
                typing("Traduire : Combien ça coûte ?", "Wie viel kostet das?", "Combien → Wie viel."),
            ]),
            sub("affirmations", "Affirmations", [
                mcq("Je ne comprends pas = ___", ["Ich verstehe nicht", "Ich weiß nicht", "Ich spreche nicht"], 0, "Comprendre → verstehen."),
                cloze("Je m'appelle ... = ___", "Ich heiße ...", "Se présenter → Ich heiße ..."),
                typing("Traduire : Je ne sais pas.", "Ich weiß nicht.", "Savoir → wissen."),
                typing("Traduire : Je voudrais un café.", "Ich möchte einen Kaffee.", "Je voudrais → Ich möchte."),
            ]),
        ],
    },
]


UNITS = [
    {
        "id": "u0_debutant",
        "title": "Débutant — les vraies bases",
        "description": "Alphabet, salutations, pronoms, verbes essentiels, nombres, phrases simples et genres.",
        "lessons": [
            "l_debutant_alphabet",
            "l_debutant_salutations",
            "l_debutant_pronoms_verbes",
            "l_debutant_nombres",
            "l_debutant_phrases_questions",
            "l_debutant_genres_articles",
        ],
    },
    {
        "id": "u1_bases",
        "title": "Les bases",
        "description": "Genres, cas, articles définis et indéfinis.",
        "lessons": [
            "l_genres",
            "l_cas",
            "l_articles_definis",
            "l_articles_indefinis",
        ],
    },
    {
        "id": "u2_noms_adjectifs",
        "title": "Noms et adjectifs",
        "description": "Déclinaisons, pluriel, noms composés et adjectifs.",
        "lessons": [
            "l_declinaisons_noms",
            "l_pluriel",
            "l_noms_composes",
            "l_adjectifs_declinaisons",
            "l_adjectifs_comparatifs",
            "l_adjectifs_superlatifs",
        ],
    },
    {
        "id": "u3_pronoms",
        "title": "Les pronoms",
        "description": "Pronoms personnels, possessifs, réfléchis et relatifs.",
        "lessons": [
            "l_pronoms_personnels",
            "l_pronoms_possessifs",
            "l_pronoms_reflechis",
            "l_pronoms_relatifs",
        ],
    },
    {
        "id": "u4_prepositions_conjonctions",
        "title": "Prépositions et conjonctions",
        "description": "Prépositions à cas fixe, prépositions mixtes et conjonctions.",
        "lessons": [
            "l_prepositions_accusatif",
            "l_prepositions_datif",
            "l_prepositions_mixtes",
            "l_conjonctions_coordonnantes",
            "l_conjonctions_subordonnantes",
        ],
    },
    {
        "id": "u5_verbes",
        "title": "Les verbes",
        "description": "Temps, modes, verbes modaux, particules et verbes réfléchis.",
        "lessons": [
            "l_present",
            "l_preterit",
            "l_parfait",
            "l_futur_simple",
            "l_imperatif",
            "l_verbes_modalite",
            "l_verbes_particules_separables",
            "l_verbes_reflechis",
        ],
    },
    {
        "id": "u6_nombres_expressions",
        "title": "Nombres et expressions",
        "description": "Nombres, salutations, politesse et expressions courantes.",
        "lessons": [
            "l_nombres_cardinaux",
            "l_nombres_ordinaux",
            "l_salutations",
            "l_politesse",
            "l_expressions_courantes",
        ],
    },
]


def main() -> None:
    lessons_by_id = {lesson["id"]: lesson for lesson in LESSONS}
    if len(lessons_by_id) != len(LESSONS):
        raise SystemExit("Duplicate lesson id")

    # Vérifie que tous les fichiers de cours existent.
    missing = [
        lesson["course"]
        for lesson in LESSONS
        if not (COURSES_DIR / lesson["course"]).exists()
    ]
    if missing:
        raise SystemExit("Fichiers de cours manquants : " + ", ".join(missing))

    # Chaîne les prérequis dans l'ordre des unités.
    previous: str | None = None
    for unit in UNITS:
        for lesson_id in unit["lessons"]:
            lesson = lessons_by_id[lesson_id]
            lesson["prerequisites"] = [previous] if previous else []
            previous = lesson_id

    # Ajoute les identifiants d'exercices et écrit les fichiers.
    total_exercises = 0
    for lesson in LESSONS:
        exercise_relative = lesson["course"].replace(".txt", ".json")
        exercise_path = EXERCISES_DIR / exercise_relative
        exercise_path.parent.mkdir(parents=True, exist_ok=True)

        subtopics = []
        for subtopic in lesson["subtopics"]:
            exercises = []
            for index, exercise in enumerate(subtopic["exercises"], start=1):
                exercise = dict(exercise)
                exercise["id"] = f"{lesson['id']}_{subtopic['id']}_{index}"
                if exercise["type"] == "cloze":
                    translation = CLOZE_TRANSLATIONS.get(exercise["id"])
                    if translation:
                        exercise["translation"] = translation
                exercises.append(exercise)
                total_exercises += 1
            subtopics.append(
                {
                    "id": subtopic["id"],
                    "title": subtopic["title"],
                    "exercises": exercises,
                }
            )

        data = {
            "schema": 1,
            "lesson": lesson["id"],
            "title": lesson["title"],
            "subtopics": subtopics,
        }
        with exercise_path.open("w", encoding="utf-8", newline="\n") as handle:
            json.dump(data, handle, ensure_ascii=False, indent="\t")
            handle.write("\n")

    # Construit le manifeste de parcours.
    curriculum_units = []
    for unit in UNITS:
        curriculum_lessons = []
        for lesson_id in unit["lessons"]:
            lesson = lessons_by_id[lesson_id]
            curriculum_lessons.append(
                {
                    "id": lesson["id"],
                    "title": lesson["title"],
                    "course": lesson["course"],
                    "exercises": lesson["course"].replace(".txt", ".json"),
                    "prerequisites": lesson["prerequisites"],
                }
            )
        curriculum_units.append(
            {
                "id": unit["id"],
                "title": unit["title"],
                "description": unit["description"],
                "lessons": curriculum_lessons,
            }
        )

    curriculum = {
        "schema": 1,
        "src": "fr",
        "dst": "de",
        "units": curriculum_units,
    }
    CURRICULUM_PATH.parent.mkdir(parents=True, exist_ok=True)
    with CURRICULUM_PATH.open("w", encoding="utf-8", newline="\n") as handle:
        json.dump(curriculum, handle, ensure_ascii=False, indent="\t")
        handle.write("\n")

    print(f"Generated {len(LESSONS)} lessons, {total_exercises} exercises.")
    print(f"Curriculum: {CURRICULUM_PATH.relative_to(ROOT)}")
    print(f"Exercises: {EXERCISES_DIR.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
