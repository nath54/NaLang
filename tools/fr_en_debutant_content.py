"""Authored beginner unit for the fr -> en course."""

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
        "phrases simples, articles et pluriels."
    ),
}

BEGINNER_LESSONS = [
    {
        "id": "l_en_debutant_alphabet",
        "title": "Alphabet et prononciation",
        "course": "Debutant/Alphabet_et_Prononciation.txt",
        "subtopics": [
            sub("alphabet", "Les lettres", [
                mcq("Combien de lettres compte l'alphabet anglais ?", ["26", "24", "28"], 0, "L'alphabet anglais utilise les 26 lettres latines."),
                mcq("Combien de voyelles compte l'anglais ?", ["5", "6", "4"], 0, "Les voyelles sont A, E, I, O, U."),
                cloze("La lettre « W » se prononce ___.", "dabl-you", "W se dit « dabl-you ».", "La lettre « W » se prononce dabl-you."),
                typing("Écrire « pomme » en anglais.", "apple", "apple = pomme."),
            ]),
            sub("sons", "Quelques sons", [
                mcq("Comment se prononce le « th » de « this » ?", ["comme un « z » avec la langue entre les dents", "comme un « t »", "comme un « s »"], 0, "Le th sonore de this se prononce avec la langue entre les dents."),
                mcq("Le « h » de « house » est-il muet ?", ["non, il est aspiré", "oui, il est muet", "il se prononce comme un r"], 0, "En anglais, le h de house est aspiré."),
                cloze("La lettre « Y » peut se prononcer comme un ___.", "i", "Y peut noter le son /i/ ou /aï/.", "La lettre « Y » peut se prononcer comme un i."),
                typing("Traduire : maison.", "house", "house = maison."),
            ]),
            sub("exemples", "Mots d'exemple", [
                mcq("« Dog » signifie ___", ["chien", "chat", "oiseau"], 0, "dog = chien."),
                cloze("« Fish » signifie ___.", "poisson", "fish = poisson.", "« Fish » signifie poisson."),
                cloze("« Queen » signifie ___.", "reine", "queen = reine.", "« Queen » signifie reine."),
                typing("Traduire : soleil.", "sun", "sun = soleil."),
            ]),
        ],
    },
    {
        "id": "l_en_debutant_salutations",
        "title": "Salutations et se présenter",
        "course": "Debutant/Salutations_et_Se_Presenter.txt",
        "subtopics": [
            sub("salutations", "Salutations", [
                mcq("Comment dire « bonjour » le matin ?", ["Good morning", "Good night", "Goodbye"], 0, "Good morning = bonjour le matin."),
                mcq("Comment dire « au revoir » ?", ["Goodbye", "Hello", "Please"], 0, "Goodbye = au revoir."),
                cloze("Bonne nuit = ___.", "Good night", "Good night = bonne nuit.", "Bonne nuit = Good night."),
                typing("Traduire : bonjour / salut.", "Hello", "Hello = bonjour / salut."),
            ]),
            sub("presentation", "Se présenter", [
                mcq("Comment demander son nom ?", ["What's your name?", "How old are you?", "Where are you from?"], 0, "What's your name? = comment tu t'appelles ?"),
                cloze("Je m'appelle Anna. = ___ Anna.", "My name is", "My name is = je m'appelle.", "Je m'appelle Anna. = My name is Anna."),
                typing("Traduire : Enchanté(e).", "Nice to meet you", "Nice to meet you = enchanté(e)."),
                typing("Traduire : Je viens de France.", "I am from France", "I am from = je viens de."),
            ]),
            sub("politesse", "Politesse", [
                mcq("Comment dire « merci » ?", ["Thank you", "Please", "Sorry"], 0, "Thank you = merci."),
                cloze("S'il te plaît = ___.", "Please", "Please = s'il te plaît.", "S'il te plaît = Please."),
                cloze("Je suis désolé(e). = ___.", "Sorry", "Sorry = désolé(e).", "Je suis désolé(e). = Sorry."),
                typing("Traduire : Comment vas-tu ?", "How are you?", "How are you? = comment vas-tu ?"),
            ]),
        ],
    },
    {
        "id": "l_en_debutant_pronoms_verbes",
        "title": "Pronoms et verbes essentiels",
        "course": "Debutant/Pronoms_et_Verbes_Essentiels.txt",
        "subtopics": [
            sub("pronoms", "Pronoms personnels", [
                mcq("Quel pronom signifie « nous » ?", ["we", "they", "you"], 0, "we = nous."),
                cloze("« je » en anglais est ___.", "I", "I = je.", "« je » en anglais est I."),
                cloze("« tu / vous » en anglais est ___.", "you", "you = tu / vous.", "« tu / vous » en anglais est you."),
                typing("Traduire : ils / elles.", "they", "they = ils / elles."),
            ]),
            sub("to_be_have", "be et have", [
                mcq("Je suis étudiant. = I ___ a student.", ["am", "is", "are"], 0, "I am = je suis."),
                cloze("She ___ a teacher. (be)", "is", "she is = elle est.", "Elle est enseignante. = She is a teacher."),
                cloze("J'ai un livre. = I ___ a book.", "have", "I have = j'ai.", "J'ai un livre. = I have a book."),
                typing("Traduire : Nous sommes contents.", "We are happy", "we are = nous sommes."),
            ]),
            sub("verbes", "Verbes simples", [
                mcq("Je travaille ici. = I ___ here.", ["work", "works", "working"], 0, "I work = je travaille."),
                cloze("He ___ in London. (live)", "lives", "he lives = il vit.", "Il vit à Londres. = He lives in London."),
                cloze("They ___ English. (speak)", "speak", "they speak = ils parlent.", "Ils parlent anglais. = They speak English."),
                typing("Traduire : Elle aime le café.", "She likes coffee", "she likes = elle aime."),
            ]),
        ],
    },
    {
        "id": "l_en_debutant_nombres",
        "title": "Nombres et âge",
        "course": "Debutant/Nombres_et_Age.txt",
        "subtopics": [
            sub("0_12", "De 0 à 12", [
                mcq("3 en anglais = ___", ["three", "four", "two"], 0, "three = trois."),
                cloze("5 = ___.", "five", "five = cinq.", "5 = five."),
                cloze("10 = ___.", "ten", "ten = dix.", "10 = ten."),
                typing("Traduire : sept.", "seven", "seven = sept."),
            ]),
            sub("13_1000", "De 13 à 1000", [
                mcq("20 s'écrit ___ en anglais.", ["twenty", "twelve", "thirty"], 0, "twenty = vingt."),
                cloze("15 = ___.", "fifteen", "fifteen = quinze.", "15 = fifteen."),
                cloze("100 = ___.", "one hundred", "one hundred = cent.", "100 = one hundred."),
                typing("Traduire : trente-cinq.", "thirty-five", "thirty-five = trente-cinq."),
            ]),
            sub("age", "L'âge", [
                mcq("J'ai vingt ans. = ___", ["I am twenty years old.", "I have twenty years.", "I am twenty years."], 0, "En anglais, on utilise be pour l'âge."),
                cloze("Quel âge as-tu ? = How ___ are you?", "old", "How old are you? = quel âge as-tu ?", "Quel âge as-tu ? = How old are you?"),
                cloze("Mon frère a huit ans. = My brother ___ eight years old.", "is", "he is eight years old.", "Mon frère a huit ans. = My brother is eight years old."),
                typing("Traduire : J'ai quinze ans.", "I am fifteen years old", "I am ... years old."),
            ]),
        ],
    },
    {
        "id": "l_en_debutant_phrases_questions",
        "title": "Phrases simples et questions",
        "course": "Debutant/Phrases_Simples_et_Questions.txt",
        "subtopics": [
            sub("affirmatif", "Phrases affirmatives", [
                mcq("Quelle phrase est correcte ?", ["She reads a book.", "She read a book every day.", "Reads she a book."], 0, "Au présent simple, le verbe prend -s avec she."),
                cloze("Nous habitons à Madrid. = We ___ in Madrid.", "live", "we live = nous habitons.", "Nous habitons à Madrid. = We live in Madrid."),
                cloze("Il étudie l'anglais. = He ___ English.", "studies", "study → studies avec he.", "Il étudie l'anglais. = He studies English."),
                typing("Traduire : J'aime le café.", "I like coffee", "I like = j'aime."),
            ]),
            sub("negation", "Négation", [
                mcq("Je ne parle pas anglais. = ___", ["I don't speak English.", "I speak not English.", "Not I speak English."], 0, "Négation avec don't + base verbale."),
                cloze("Il n'aime pas le thé. = He ___ like tea.", "doesn't", "he doesn't like = il n'aime pas.", "Il n'aime pas le thé. = He doesn't like tea."),
                cloze("Nous n'avons pas de temps. = We ___ have time.", "don't", "we don't have = nous n'avons pas.", "Nous n'avons pas de temps. = We don't have time."),
                typing("Traduire : Je ne comprends pas.", "I don't understand", "I don't understand."),
            ]),
            sub("questions", "Questions", [
                mcq("Comment demander « Où habites-tu ? »", ["Where do you live?", "What do you live?", "When do you live?"], 0, "Where = où."),
                cloze("Qu'est-ce que tu fais ? = ___ do you do?", "What", "What = quoi / qu'est-ce que.", "Qu'est-ce que tu fais ? = What do you do?"),
                cloze("Quand viens-tu ? = ___ do you come?", "When", "When = quand.", "Quand viens-tu ? = When do you come?"),
                typing("Traduire : Qui es-tu ?", "Who are you?", "Who = qui."),
            ]),
        ],
    },
    {
        "id": "l_en_debutant_articles_pluriels",
        "title": "Articles et pluriels",
        "course": "Debutant/Articles_et_Pluriels.txt",
        "subtopics": [
            sub("articles", "Articles", [
                mcq("Quel article précède « apple » ?", ["an", "a", "the"], 0, "Devant un son voyelle, on utilise an : an apple."),
                cloze("Un livre = ___ book.", "a", "a book = un livre.", "Un livre = a book."),
                cloze("Une pomme = ___ apple.", "an", "an apple = une pomme.", "Une pomme = an apple."),
                typing("Traduire : la voiture.", "the car", "the = le / la / les."),
            ]),
            sub("pluriel", "Pluriel", [
                mcq("Quel est le pluriel de « book » ?", ["books", "bookes", "bookies"], 0, "book → books."),
                cloze("Le pluriel de « box » est ___.", "boxes", "box → boxes.", "Le pluriel de « box » est boxes."),
                cloze("Le pluriel de « child » est ___.", "children", "child → children.", "Le pluriel de « child » est children."),
                typing("Traduire : les voitures.", "the cars", "the cars = les voitures."),
            ]),
            sub("quantite", "Quelques déterminants", [
                mcq("Quel mot signifie « beaucoup de » devant un nom dénombrable ?", ["many", "much", "a"], 0, "many books = beaucoup de livres."),
                cloze("Beaucoup de temps = ___ time.", "much", "much time = beaucoup de temps.", "Beaucoup de temps = much time."),
                cloze("Quelques amis = ___ friends.", "some", "some friends = quelques amis.", "Quelques amis = some friends."),
                typing("Traduire : trois pommes.", "three apples", "three apples = trois pommes."),
            ]),
        ],
    },
]
