"""Authored beginner unit for the fr -> es course.

The lesson texts are stored under data/cours/fr_es/Debutant/ and the exercise
banks are built from the subtopic definitions below by build_fr_es_content.py.
Lesson vocabulary sheets remain handcrafted JSON files.
"""

from __future__ import annotations


def mcq(prompt: str, choices: list[str], answer: int, explanation: str) -> dict:
    return {
        "type": "mcq",
        "prompt": prompt,
        "choices": choices,
        "answer": answer,
        "explanation": explanation,
    }


def cloze(
    prompt: str,
    answer: str | list[str],
    explanation: str,
    translation: str,
) -> dict:
    if isinstance(answer, str):
        answer = [answer]
    return {
        "type": "cloze",
        "prompt": prompt,
        "translation": translation,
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


BEGINNER_UNIT = {
    "id": "u0_debutant",
    "title": "Débutant — les vraies bases",
    "description": (
        "Alphabet, salutations, pronoms et verbes essentiels, nombres, "
        "phrases simples, genres et articles."
    ),
}

BEGINNER_LESSONS = [
    {
        "id": "l_es_debutant_alphabet",
        "title": "Alphabet et prononciation",
        "course": "Debutant/Alphabet_et_Prononciation.txt",
        "subtopics": [
            sub("alphabet", "Les lettres", [
                mcq("Combien de lettres compte l'alphabet espagnol ?", ["27", "26", "29"], 0, "L'espagnol compte 27 lettres, avec le ñ en plus."),
                mcq("Quelle lettre supplémentaire possède l'espagnol par rapport au français ?", ["ñ", "ç", "é"], 0, "Le ñ est une lettre propre à l'espagnol."),
                cloze("La lettre « ñ » s'appelle ___.", "eñe", "La lettre ñ se nomme eñe.", "La lettre « ñ » s'appelle eñe."),
                typing("Écrire « Espagne » en espagnol.", "España", "Espagne = España, avec ñ."),
            ]),
            sub("accents", "Accents et ponctuation", [
                mcq("Quel signe utilise-t-on pour écrire « español » ?", ["le ñ", "le tilde sur le n", "un accent aigu sur le o"], 0, "español s'écrit avec le ñ."),
                mcq("Comment commence une question fermée en espagnol ?", ["¿", "?", "!"], 0, "Les questions commencent par ¿ et finissent par ?."),
                cloze("Le mot « année » en espagnol est ___.", "año", "año = année, avec ñ.", "Le mot « année » en espagnol est año."),
                typing("Écrire « espagnol » (la langue) en espagnol.", "español", "español = espagnol."),
            ]),
            sub("sons", "Sons spécifiques", [
                mcq("Comment se prononce le « j » espagnol ?", ["comme un « h » soufflé", "comme le « j » français", "comme un « k »"], 0, "Le j espagnol est proche d'un h fortement soufflé."),
                mcq("Comment se prononce « ll » dans « llamar » ?", ["comme un « y »", "comme un « l » double", "comme un « r »"], 0, "ll se prononce généralement comme un y."),
                cloze("« Le livre » en espagnol est ___.", "el libro", "libro = livre.", "« Le livre » en espagnol est el libro."),
                typing("Traduire : le ciel.", "el cielo", "cielo = ciel."),
            ]),
        ],
    },
    {
        "id": "l_es_debutant_salutations",
        "title": "Salutations et se présenter",
        "course": "Debutant/Salutations_et_Se_Presenter.txt",
        "subtopics": [
            sub("salutations", "Salutations", [
                mcq("Comment dire « bonjour » le matin ?", ["Buenos días", "Buenas noches", "Adiós"], 0, "Le matin : buenos días."),
                mcq("Comment dire « au revoir » ?", ["Adiós", "Hola", "Gracias"], 0, "Adiós = au revoir."),
                cloze("Bonne nuit = ___.", "Buenas noches", "Buenas noches s'emploie aussi pour bonne nuit.", "Bonne nuit = Buenas noches."),
                typing("Traduire : bonjour (salutation générale).", "Hola", "Hola = bonjour / salut."),
            ]),
            sub("presentation", "Se présenter", [
                mcq("Comment demander le nom (informel) ?", ["¿Cómo te llamas?", "¿Cómo estás?", "¿Dónde vives?"], 0, "¿Cómo te llamas? = comment tu t'appelles ?"),
                cloze("Je m'appelle Anna. = ___ Anna.", "Me llamo", "Me llamo = je m'appelle.", "Je m'appelle Anna. = Me llamo Anna."),
                typing("Traduire : Enchanté(e).", "Mucho gusto", "Mucho gusto = enchanté(e)."),
                typing("Traduire : Je viens de France.", "Soy de Francia", "Soy de + pays = je viens de."),
            ]),
            sub("politesse", "Politesse", [
                mcq("Comment dire « merci » ?", ["Gracias", "Por favor", "Lo siento"], 0, "Gracias = merci."),
                cloze("S'il vous plaît = ___.", "Por favor", "Por favor = s'il vous plaît.", "S'il vous plaît = Por favor."),
                cloze("Je suis désolé(e). = ___.", "Lo siento", "Lo siento = je suis désolé(e).", "Je suis désolé(e). = Lo siento."),
                typing("Traduire : Comment ça va ?", "¿Cómo estás?", "¿Cómo estás? = comment ça va ?"),
            ]),
        ],
    },
    {
        "id": "l_es_debutant_pronoms_verbes",
        "title": "Pronoms et verbes essentiels",
        "course": "Debutant/Pronoms_et_Verbes_Essentiels.txt",
        "subtopics": [
            sub("pronoms", "Pronoms personnels", [
                mcq("Quel pronom signifie « nous » ?", ["nosotros", "vosotros", "ellos"], 0, "nosotros = nous."),
                cloze("« je » en espagnol est ___.", "yo", "yo = je.", "« je » en espagnol est yo."),
                cloze("« tu » (familier) en espagnol est ___.", "tú", "tú = tu.", "« tu » (familier) en espagnol est tú."),
                typing("Traduire : vous (pluriel, utilisé en Espagne).", "vosotros", "vosotros = vous (pluriel)."),
            ]),
            sub("ser_estar_tener", "ser, estar et tener", [
                mcq("Je suis étudiant. = ___ estudiante.", ["Soy", "Estoy", "Tengo"], 0, "ser s'utilise pour l'identité : soy estudiante."),
                cloze("Tu ___ espagnol. (ser)", "eres", "ser : tú eres.", "Tu es espagnol. = Tú eres español."),
                cloze("J'ai dix ans. = ___ diez años.", "Tengo", "tener : yo tengo.", "J'ai dix ans. = Tengo diez años."),
                typing("Traduire : Nous sommes contents.", "Estamos contentos", "estar + état : estamos contentos."),
            ]),
            sub("verbes", "Verbes réguliers", [
                mcq("Je parle espagnol. = ___ español.", ["Hablo", "Hablas", "Habla"], 0, "hablar : yo hablo."),
                cloze("Tu ___ mucha fruta. (comer)", "comes", "comer : tú comes.", "Tu manges beaucoup de fruits. = Tú comes mucha fruta."),
                cloze("Nous ___ à Madrid. (vivir)", "vivimos", "vivir : nosotros vivimos.", "Nous vivons à Madrid. = Nosotros vivimos en Madrid."),
                typing("Traduire : Elle travaille ici.", "Ella trabaja aquí", "trabajar : ella trabaja."),
            ]),
        ],
    },
    {
        "id": "l_es_debutant_nombres",
        "title": "Nombres et âge",
        "course": "Debutant/Nombres_et_Age.txt",
        "subtopics": [
            sub("0_15", "De 0 à 15", [
                mcq("3 en espagnol = ___", ["tres", "cuatro", "dos"], 0, "tres = trois."),
                cloze("5 = ___.", "cinco", "cinco = cinq.", "5 = cinco."),
                cloze("10 = ___.", "diez", "diez = dix.", "10 = diez."),
                typing("Traduire : sept", "siete", "siete = sept."),
            ]),
            sub("16_1000", "De 16 à 1000", [
                mcq("16 s'écrit ___ en espagnol.", ["dieciséis", "diez y seis", "dieciseis"], 0, "16 = dieciséis avec accent."),
                cloze("20 = ___.", "veinte", "veinte = vingt.", "20 = veinte."),
                cloze("100 = ___.", "cien", "cien = cent.", "100 = cien."),
                typing("Traduire : trente-cinq", "treinta y cinco", "treinta y cinco = trente-cinq."),
            ]),
            sub("age", "L'âge", [
                mcq("J'ai vingt ans. = ___", ["Tengo veinte años.", "Soy veinte años.", "Estoy veinte años."], 0, "En espagnol, on utilise tener pour l'âge."),
                cloze("Quel âge as-tu ? = ¿Cuántos años ___?", "tienes", "tener : tú tienes.", "Quel âge as-tu ? = ¿Cuántos años tienes?"),
                cloze("Mon frère a huit ans. = Mi hermano ___ ocho años.", "tiene", "tener : él tiene.", "Mon frère a huit ans. = Mi hermano tiene ocho años."),
                typing("Traduire : J'ai quinze ans.", "Tengo quince años", "Tengo + nombre + años."),
            ]),
        ],
    },
    {
        "id": "l_es_debutant_phrases_questions",
        "title": "Phrases simples et questions",
        "course": "Debutant/Phrases_Simples_et_Questions.txt",
        "subtopics": [
            sub("affirmatif", "Phrases affirmatives", [
                mcq("Quelle phrase est correcte ?", ["Yo hablo español.", "Yo español hablo.", "Hablo yo español."], 0, "En espagnol, le verbe suit généralement le sujet : yo hablo español."),
                cloze("Nous habitons à Madrid. = Nosotros ___ en Madrid.", "vivimos", "vivir : nosotros vivimos.", "Nous habitons à Madrid. = Nosotros vivimos en Madrid."),
                cloze("Elle étudie l'espagnol. = Ella ___ español.", "estudia", "estudiar : ella estudia.", "Elle étudie l'espagnol. = Ella estudia español."),
                typing("Traduire : J'aime le café.", "Me gusta el café", "Me gusta = j'aime."),
            ]),
            sub("negation", "Négation", [
                mcq("Je ne parle pas espagnol. = ___", ["No hablo español.", "Hablo no español.", "No español hablo."], 0, "no se place devant le verbe."),
                cloze("Je n'ai pas de temps. = No ___ tiempo.", "tengo", "tener : yo tengo.", "Je n'ai pas de temps. = No tengo tiempo."),
                cloze("Elle ne vient pas aujourd'hui. = Ella no ___ hoy.", "viene", "venir : ella viene.", "Elle ne vient pas aujourd'hui. = Ella no viene hoy."),
                typing("Traduire : Je ne comprends pas.", "No entiendo", "no + verbe = ne pas."),
            ]),
            sub("questions", "Questions", [
                mcq("Comment demander « Qu'est-ce que tu fais ? »", ["¿Qué haces?", "¿Dónde vives?", "¿Cómo estás?"], 0, "¿Qué haces? = qu'est-ce que tu fais ?"),
                cloze("Où habites-tu ? = ¿___ vives?", "Dónde", "dónde = où.", "Où habites-tu ? = ¿Dónde vives?"),
                cloze("Quand viens-tu ? = ¿___ vienes?", "Cuándo", "cuándo = quand.", "Quand viens-tu ? = ¿Cuándo vienes?"),
                typing("Traduire : Qui est-ce ?", "¿Quién es?", "quién = qui."),
            ]),
        ],
    },
    {
        "id": "l_es_debutant_genres_articles",
        "title": "Genres et articles",
        "course": "Debutant/Genres_et_Articles.txt",
        "subtopics": [
            sub("genres", "Genre des noms", [
                mcq("Quel est le genre de « casa » ?", ["féminin", "masculin", "les deux"], 0, "casa est féminin : la casa."),
                mcq("Quel est le genre de « problema » ?", ["masculin", "féminin", "neutre"], 0, "problema est masculin malgré le -a : el problema."),
                cloze("« main » en espagnol est ___.", "la mano", "mano est féminin : la mano.", "« main » en espagnol est la mano."),
                typing("Traduire : le livre.", "el libro", "libro est masculin : el libro."),
            ]),
            sub("articles_definis", "Articles définis", [
                mcq("Quel article accompagne « libros » ?", ["los", "las", "el"], 0, "libros est masculin pluriel : los libros."),
                cloze("La maison = ___ casa.", "La", "casa est féminin singulier : la casa.", "La maison = La casa."),
                cloze("Les maisons = ___ casas.", "Las", "casas est féminin pluriel : las casas.", "Les maisons = Las casas."),
                typing("Traduire : le garçon.", "el niño", "niño est masculin singulier : el niño."),
            ]),
            sub("articles_indefinis", "Articles indéfinis et pluriels", [
                mcq("Quel article accompagne « una » ?", ["un nom féminin", "un nom masculin", "un nom pluriel"], 0, "una s'utilise avec un nom féminin singulier."),
                cloze("Un garçon = ___ niño.", "un", "un niño = un garçon.", "Un garçon = un niño."),
                cloze("Des livres = ___ libros.", "unos", "unos libros = des livres.", "Des livres = unos libros."),
                typing("Traduire : des maisons.", "unas casas", "unas casas = des maisons."),
            ]),
        ],
    },
]
