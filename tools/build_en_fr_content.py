#!/usr/bin/env python3
"""Generate the English -> French beginner curriculum, exercises, and sheets.

The course texts are authored under ``data/cours/en_fr/``. This script builds:

  - ``data/curriculum/en_fr.json``
  - ``data/exercises/en_fr/<same relative path>.json``
  - ``data/fiches/lesson_en_fr_<lesson_id>.json``

Run from the repository root:

    python tools/build_en_fr_content.py --apply

Without ``--apply`` the script only reports what would be written.
"""

from __future__ import annotations

import argparse
import json
import uuid
from pathlib import Path

try:
    from en_fr_phase3_lessons import EXTRA_LESSONS
    from en_fr_phase4_lessons import EXTRA_LESSONS as EXTRA_LESSONS_2
    from en_fr_phase5_lessons import EXTRA_LESSONS as EXTRA_LESSONS_3
    from en_fr_phase6_lessons import EXTRA_LESSONS as EXTRA_LESSONS_4
    from en_fr_phase7_lessons import EXTRA_LESSONS as EXTRA_LESSONS_5
    from en_fr_phase8_lessons import EXTRA_LESSONS as EXTRA_LESSONS_6
    from en_fr_phase9_lessons import EXTRA_LESSONS as EXTRA_LESSONS_7
    from en_fr_phase10_lessons import EXTRA_LESSONS as EXTRA_LESSONS_8
    from en_fr_phase11_lessons import EXTRA_LESSONS as EXTRA_LESSONS_9
    from en_fr_phase12_lessons import EXTRA_LESSONS as EXTRA_LESSONS_10
    from en_fr_phase13_lessons import EXTRA_LESSONS as EXTRA_LESSONS_11
except ModuleNotFoundError:  # when run as ``python -m tools.build_en_fr_content``
    from tools.en_fr_phase3_lessons import EXTRA_LESSONS
    from tools.en_fr_phase4_lessons import EXTRA_LESSONS as EXTRA_LESSONS_2
    from tools.en_fr_phase5_lessons import EXTRA_LESSONS as EXTRA_LESSONS_3
    from tools.en_fr_phase6_lessons import EXTRA_LESSONS as EXTRA_LESSONS_4
    from tools.en_fr_phase7_lessons import EXTRA_LESSONS as EXTRA_LESSONS_5
    from tools.en_fr_phase8_lessons import EXTRA_LESSONS as EXTRA_LESSONS_6
    from tools.en_fr_phase9_lessons import EXTRA_LESSONS as EXTRA_LESSONS_7
    from tools.en_fr_phase10_lessons import EXTRA_LESSONS as EXTRA_LESSONS_8
    from tools.en_fr_phase11_lessons import EXTRA_LESSONS as EXTRA_LESSONS_9
    from tools.en_fr_phase12_lessons import EXTRA_LESSONS as EXTRA_LESSONS_10
    from tools.en_fr_phase13_lessons import EXTRA_LESSONS as EXTRA_LESSONS_11

ROOT = Path(__file__).resolve().parents[1]
COURSES_DIR = ROOT / "data" / "cours" / "en_fr"
EXERCISES_DIR = ROOT / "data" / "exercises" / "en_fr"
CURRICULUM_PATH = ROOT / "data" / "curriculum" / "en_fr.json"
FICHES_DIR = ROOT / "data" / "fiches"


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


LESSONS = [
    {
        "id": "l_debutant_alphabet",
        "title": "The French Alphabet and Pronunciation",
        "title_fr": "L'alphabet et la prononciation du français",
        "course": "Debutant/Alphabet_and_Pronunciation.txt",
        "subtopics": [
            sub("letters", "Letters", [
                mcq("How many letters are in the French alphabet?", ["26", "24", "28"], 0, "French uses the 26 letters of the Latin alphabet."),
                mcq("Which letter is called « double vé » in French?", ["W", "V", "Y"], 0, "W is « double vé » (double V)."),
                cloze("The French letter « G » is pronounced ___.", "gé", "French letter names use French pronunciation.", "The French letter « G » is pronounced gé."),
                typing("Write the French name of the letter H.", "ache", "H is « ache » in French."),
            ]),
            sub("accents", "Accents", [
                mcq("Which accent is used in « café »?", ["accent aigu", "accent grave", "circumflex"], 0, "é uses the accent aigu."),
                mcq("What does the cedilla do in « français »?", ["It keeps a soft c sound", "It makes the c hard", "It marks a plural"], 0, "ç keeps the soft « s » sound before a, o, or u."),
                cloze("In « père », the accent on the e is the ___.", "accent grave", "è uses the accent grave.", "In « père », the accent on the e is the accent grave."),
                typing("Add the correct accent to make the French word for « where »: ou → ___.", "où", "où means where; ou means or."),
            ]),
            sub("sounds", "Sounds", [
                mcq("Which French sound is closest to « oo » in « food »?", ["ou", "u", "on"], 0, "ou sounds like « oo » in food."),
                mcq("How is « ch » usually pronounced in French?", ["like sh in shoe", "like ch in church", "like k"], 0, "French ch is like English sh."),
                cloze("The French word « chat » means ___.", "cat", "chat = cat.", "The French word « chat » means cat."),
                typing("Translate: street", "rue", "rue = street."),
            ]),
            sub("silent", "Silent letters and liaisons", [
                mcq("In « petit », which letter is silent?", ["t", "p", "e"], 0, "The final t of petit is silent."),
                cloze("In « vous », the final ___ is silent.", "s", "The final s of vous is silent.", "In « vous », the final s is silent."),
                typing("Translate: you (formal/plural)", "vous", "vous = you (formal or plural)."),
                mcq("What is a liaison?", ["Pronouncing a normally silent consonant before a vowel", "Dropping a vowel at the end of a word", "Adding an accent to a vowel"], 0, "A liaison links a silent consonant to the next vowel."),
            ]),
        ],
        "sheet_pairs": [
            ("coffee", "café"),
            ("father", "père"),
            ("to be", "être"),
            ("Christmas", "Noël"),
            ("there", "là"),
            ("where", "où"),
            ("French", "français"),
            ("hotel", "hôtel"),
            ("island", "île"),
            ("sure", "sûr"),
            ("street", "rue"),
            ("cat", "chat"),
            ("I", "je"),
            ("mountain", "montagne"),
            ("small", "petit"),
            ("big", "grand"),
            ("you (formal/plural)", "vous"),
            ("to speak", "parler"),
            ("good", "bon"),
            ("child", "enfant"),
        ],
    },
    {
        "id": "l_debutant_greetings",
        "title": "Greetings and Introductions",
        "title_fr": "Les salutations et les présentations",
        "course": "Debutant/Greetings_and_Introductions.txt",
        "subtopics": [
            sub("greetings", "Greetings", [
                mcq("Which greeting is used in the evening?", ["Bonsoir", "Bonjour", "Bonne nuit"], 0, "Bonsoir = good evening."),
                cloze("Good morning / hello = ___.", "Bonjour", "Bonjour is the standard daytime greeting.", "Good morning / hello = Bonjour."),
                typing("Translate: goodbye", "Au revoir", "Au revoir = goodbye."),
                mcq("Which greeting is informal?", ["Salut", "Bonjour", "Bonsoir"], 0, "Salut is used with friends and family."),
            ]),
            sub("introductions", "Introductions", [
                mcq("How do you say « My name is Anna »?", ["Je m'appelle Anna.", "Je suis Anna.", "J'ai Anna."], 0, "Je m'appelle = my name is."),
                cloze("Nice to meet you (said by a woman) = ___.", "Enchantée", "A female speaker says enchantée.", "Nice to meet you (said by a woman) = Enchantée."),
                typing("Translate: What is your name? (informal)", ["Comment tu t'appelles ?", "Comment tu t'appelles?"], "Use tu for informal situations."),
                mcq("Which phrase asks « Where are you from? » (informal)?", ["D'où viens-tu ?", "Où habites-tu ?", "Comment tu t'appelles ?"], 0, "D'où viens-tu ? = where are you from?"),
            ]),
            sub("politeness", "Politeness and tu/vous", [
                mcq("Which form do you use with a stranger in a formal situation?", ["vous", "tu", "on"], 0, "Use vous with strangers and in formal situations."),
                cloze("Please (formal) = ___.", "S'il vous plaît", "S'il vous plaît is the formal/plural form.", "Please (formal) = S'il vous plaît."),
                typing("Translate: thank you", "Merci", "Merci = thank you."),
                mcq("Which pronoun means « we »?", ["nous", "vous", "ils"], 0, "nous = we."),
            ]),
        ],
        "sheet_pairs": [
            ("hello / good morning", "Bonjour"),
            ("good evening", "Bonsoir"),
            ("hi (informal)", "Salut"),
            ("goodbye", "Au revoir"),
            ("see you soon", "À bientôt"),
            ("see you tomorrow", "À demain"),
            ("good night", "Bonne nuit"),
            ("thank you", "Merci"),
            ("please (formal)", "S'il vous plaît"),
            ("my name is ...", "Je m'appelle ..."),
            ("I am ...", "Je suis ..."),
            ("what is your name? (informal)", "Comment tu t'appelles ?"),
            ("nice to meet you", "Enchanté(e)"),
            ("where are you from? (informal)", "D'où viens-tu ?"),
            ("I come from France", "Je viens de France"),
            ("where do you live? (informal)", "Où habites-tu ?"),
            ("I live in Paris", "J'habite à Paris"),
            ("we", "nous"),
            ("you (formal/plural)", "vous"),
            ("they (feminine)", "elles"),
        ],
    },
    {
        "id": "l_debutant_pronouns_verbs",
        "title": "Pronouns and Essential Verbs",
        "title_fr": "Les pronoms et les verbes essentiels",
        "course": "Debutant/Pronouns_and_Essential_Verbs.txt",
        "subtopics": [
            sub("pronouns", "Subject pronouns", [
                mcq("Which pronoun means « they » (feminine)?", ["elles", "ils", "nous"], 0, "elles = they (feminine)."),
                cloze("« je » means ___.", "I", "je = I.", "« je » means I."),
                typing("Translate: we", "nous", "nous = we."),
                mcq("Which pronoun is informal for « we »?", ["on", "nous", "vous"], 0, "on often means we in spoken French."),
            ]),
            sub("etre", "être — to be", [
                mcq("Choose the correct form: Je ___ étudiant.", ["suis", "es", "est"], 0, "je suis = I am."),
                cloze("She is kind. = Elle ___ gentille.", "est", "elle est = she is.", "She is kind. = Elle est gentille."),
                typing("Translate: We are from France.", "Nous sommes de France.", "nous sommes = we are."),
                mcq("Which form of « être » goes with « vous »?", ["êtes", "sommes", "sont"], 0, "vous êtes = you are."),
            ]),
            sub("avoir_aller_faire", "avoir, aller, faire", [
                mcq("Choose: J'___ un livre.", ["ai", "as", "a"], 0, "j'ai = I have."),
                cloze("We are going to the cinema. = Nous ___ au cinéma.", "allons", "nous allons = we go.", "We are going to the cinema. = Nous allons au cinéma."),
                typing("Translate: She makes a cake.", "Elle fait un gâteau.", "faire = to make."),
                mcq("Which form of « faire » goes with « nous »?", ["faisons", "faites", "font"], 0, "nous faisons = we do/make."),
            ]),
            sub("er_verbs", "Regular -er verbs", [
                mcq("Choose: Nous ___ français.", ["parlons", "parlez", "parlent"], 0, "nous parlons = we speak."),
                cloze("They live in Paris. = Ils ___ à Paris.", "habitent", "ils habitent = they live.", "They live in Paris. = Ils habitent à Paris."),
                typing("Translate: I speak French.", "Je parle français.", "je parle = I speak."),
                mcq("What is the ending for « tu » with regular -er verbs?", ["-es", "-e", "-ons"], 0, "tu parles, tu habites."),
            ]),
        ],
        "sheet_pairs": [
            ("I", "je"),
            ("you (informal)", "tu"),
            ("he", "il"),
            ("she", "elle"),
            ("we", "nous"),
            ("you (formal/plural)", "vous"),
            ("they (masculine/mixed)", "ils"),
            ("they (feminine)", "elles"),
            ("to be", "être"),
            ("to have", "avoir"),
            ("to go", "aller"),
            ("to do / to make", "faire"),
            ("I am", "je suis"),
            ("you are", "tu es"),
            ("he is", "il est"),
            ("we are", "nous sommes"),
            ("I have", "j'ai"),
            ("you have", "tu as"),
            ("I go", "je vais"),
            ("we go", "nous allons"),
            ("I do", "je fais"),
            ("to speak", "parler"),
            ("to live", "habiter"),
            ("to like", "aimer"),
            ("to work", "travailler"),
            ("to study", "étudier"),
        ],
    },
    {
        "id": "l_debutant_numbers",
        "title": "Numbers and Age",
        "title_fr": "Les nombres et l'âge",
        "course": "Debutant/Numbers_and_Age.txt",
        "subtopics": [
            sub("zero_twenty", "From 0 to 20", [
                mcq("What is 5 in French?", ["cinq", "six", "sept"], 0, "5 = cinq."),
                cloze("12 = ___.", "douze", "12 = douze.", "12 = douze."),
                typing("Write 17 in French.", "dix-sept", "17 = dix-sept."),
                mcq("What is « huit »?", ["8", "9", "7"], 0, "huit = 8."),
            ]),
            sub("tens", "Tens and numbers in between", [
                mcq("What is 70 in French?", ["soixante-dix", "septante", "quatre-vingts"], 0, "70 = soixante-dix."),
                cloze("80 = ___.", "quatre-vingts", "80 = quatre-vingts.", "80 = quatre-vingts."),
                typing("Write 21 in French.", ["vingt et un", "vingt-et-un"], "21 = vingt et un."),
                mcq("What is « quatre-vingt-dix »?", ["90", "80", "99"], 0, "quatre-vingt-dix = 90."),
            ]),
            sub("age", "Larger numbers and age", [
                mcq("How do you say « I am twenty »?", ["J'ai vingt ans.", "Je suis vingt ans.", "Je vais vingt ans."], 0, "French uses avoir for age."),
                cloze("How old are you? (informal) = Quel âge ___ ?", "as-tu", "Quel âge as-tu ?", "How old are you? (informal) = Quel âge as-tu ?"),
                typing("Translate: She is eighteen.", "Elle a dix-huit ans.", "Elle a dix-huit ans = she is eighteen."),
                mcq("What is 200 in French?", ["deux cents", "deux cent", "deux cent un"], 0, "200 = deux cents."),
            ]),
        ],
        "sheet_pairs": [
            ("zero", "zéro"),
            ("one", "un"),
            ("two", "deux"),
            ("three", "trois"),
            ("four", "quatre"),
            ("five", "cinq"),
            ("six", "six"),
            ("seven", "sept"),
            ("eight", "huit"),
            ("nine", "neuf"),
            ("ten", "dix"),
            ("eleven", "onze"),
            ("twelve", "douze"),
            ("thirteen", "treize"),
            ("fourteen", "quatorze"),
            ("fifteen", "quinze"),
            ("sixteen", "seize"),
            ("seventeen", "dix-sept"),
            ("eighteen", "dix-huit"),
            ("nineteen", "dix-neuf"),
            ("twenty", "vingt"),
            ("twenty-one", "vingt et un"),
            ("thirty", "trente"),
            ("forty", "quarante"),
            ("fifty", "cinquante"),
            ("sixty", "soixante"),
            ("seventy", "soixante-dix"),
            ("eighty", "quatre-vingts"),
            ("ninety", "quatre-vingt-dix"),
            ("one hundred", "cent"),
            ("one thousand", "mille"),
            ("I am twenty-five years old", "J'ai vingt-cinq ans"),
            ("how old are you? (informal)", "Quel âge as-tu ?"),
        ],
    },
    {
        "id": "l_debutant_sentences",
        "title": "Simple Sentences and Questions",
        "title_fr": "Les phrases simples et les questions",
        "course": "Debutant/Simple_Sentences_and_Questions.txt",
        "subtopics": [
            sub("affirmative", "Affirmative sentences", [
                mcq("Which sentence means « She likes music »?", ["Elle aime la musique.", "Elle aime le musique.", "Elle aimes la musique."], 0, "aime is the correct form for elle."),
                cloze("We work here. = Nous ___ ici.", "travaillons", "nous travaillons = we work.", "We work here. = Nous travaillons ici."),
                typing("Translate: They study French.", "Ils étudient le français.", "ils étudient = they study."),
                mcq("What is the usual order in a French sentence?", ["subject + verb + object", "verb + subject + object", "object + verb + subject"], 0, "French usually follows subject + verb + object."),
            ]),
            sub("negation", "Negation", [
                mcq("Which sentence means « I do not speak English »?", ["Je ne parle pas anglais.", "Je parle ne anglais pas.", "Je ne pas parle anglais."], 0, "ne ... pas surrounds the verb."),
                cloze("She does not like coffee. = Elle ___ aime pas le café.", "n'", "n' replaces ne before a vowel.", "She does not like coffee. = Elle n'aime pas le café."),
                typing("Translate: We do not work.", "Nous ne travaillons pas.", "ne ... pas = not."),
                mcq("Where does « pas » go in a negative sentence?", ["after the verb", "before the subject", "before « ne »"], 0, "ne + verb + pas."),
            ]),
            sub("questions", "Questions", [
                mcq("Which is a correct way to ask « Do you speak French? »?", ["Tu parles français ?", "Tu parles français.", "Tu ne parles pas français."], 0, "Intonation can turn a statement into a question."),
                cloze("Where do you live? (informal) = Où ___ ?", "habites-tu", "Où habites-tu ?", "Where do you live? (informal) = Où habites-tu ?"),
                typing("Translate: When do you arrive? (informal)", "Quand arrives-tu ?", "Quand arrives-tu ? = when do you arrive?"),
                mcq("What does « pourquoi » mean?", ["why", "where", "when"], 0, "pourquoi = why."),
            ]),
            sub("question_words", "Question words", [
                mcq("What does « combien » mean?", ["how much / how many", "who", "what"], 0, "combien = how much/how many."),
                cloze("« Qui » means ___.", "who", "qui = who.", "« Qui » means who."),
                typing("Translate: How are you?", ["Comment ça va ?", "Comment ça va?"], "Comment ça va ? = how are you?"),
                mcq("Which question word means « where »?", ["où", "quand", "comment"], 0, "où = where."),
            ]),
        ],
        "sheet_pairs": [
            ("I speak French", "Je parle français"),
            ("you live in Paris", "Tu habites à Paris"),
            ("she likes music", "Elle aime la musique"),
            ("we work here", "Nous travaillons ici"),
            ("they study French", "Ils étudient le français"),
            ("I do not speak English", "Je ne parle pas anglais"),
            ("you do not live here", "Tu n'habites pas ici"),
            ("she does not like coffee", "Elle n'aime pas le café"),
            ("we do not work", "Nous ne travaillons pas"),
            ("do you speak French?", "Tu parles français ?"),
            ("do you speak French? (est-ce que)", "Est-ce que tu parles français ?"),
            ("do you speak French? (inversion)", "Parles-tu français ?"),
            ("who", "qui"),
            ("what", "que / quoi"),
            ("where", "où"),
            ("when", "quand"),
            ("how", "comment"),
            ("why", "pourquoi"),
            ("how much / how many", "combien"),
            ("yes", "oui"),
            ("no", "non"),
            ("where do you live? (informal)", "Où habites-tu ?"),
            ("when do you arrive? (informal)", "Quand arrives-tu ?"),
            ("how are you?", "Comment ça va ?"),
        ],
    },
    {
        "id": "l_debutant_gender_articles",
        "title": "Gender and Articles for Beginners",
        "title_fr": "Le genre et les articles pour débutants",
        "course": "Debutant/Gender_and_Articles_Beginner.txt",
        "subtopics": [
            sub("gender", "Masculine and feminine", [
                mcq("Which noun is feminine?", ["la table", "le livre", "le garçon"], 0, "la table is feminine."),
                cloze("The woman = ___ femme.", "la", "femme is feminine.", "The woman = la femme."),
                typing("Translate: the boy", "le garçon", "le garçon = the boy."),
                mcq("Which noun is masculine?", ["le livre", "la table", "la fille"], 0, "le livre is masculine."),
            ]),
            sub("definite", "Definite articles", [
                mcq("Choose the correct article: ___ école (school).", ["l'", "le", "la"], 0, "école starts with a vowel, so use l'."),
                cloze("The books = ___ livres.", "les", "les = the (plural).", "The books = les livres."),
                typing("Translate: the school", "l'école", "l'école = the school."),
                mcq("Which article is used before a singular vowel-initial noun?", ["l'", "le", "la"], 0, "l' replaces le/la before a vowel or silent h."),
            ]),
            sub("indefinite", "Indefinite articles", [
                mcq("Choose: ___ livre (a book).", ["un", "une", "des"], 0, "livre is masculine: un livre."),
                cloze("A table = ___ table.", "une", "table is feminine.", "A table = une table."),
                typing("Translate: some friends", "des amis", "des = some (plural)."),
                mcq("Which indefinite article is plural?", ["des", "un", "une"], 0, "des = some (plural)."),
            ]),
            sub("plural", "Plural and adjective agreement", [
                mcq("What is the plural of « le livre »?", ["les livres", "les livre", "le livres"], 0, "Add -s and change the article."),
                cloze("A small girl = une ___ fille.", "petite", "The adjective agrees with the feminine noun.", "A small girl = une petite fille."),
                typing("Translate: a small boy", "un petit garçon", "petit agrees with the masculine noun."),
                mcq("Which ending is common for feminine nouns?", ["-tion", "-ment", "-eau"], 0, "Nouns ending in -tion are usually feminine."),
            ]),
        ],
        "sheet_pairs": [
            ("the boy", "le garçon"),
            ("the girl", "la fille"),
            ("the man", "l'homme"),
            ("the woman", "la femme"),
            ("the book", "le livre"),
            ("the table", "la table"),
            ("the school", "l'école"),
            ("the books", "les livres"),
            ("the friend", "l'ami"),
            ("the hotel", "l'hôtel"),
            ("a book", "un livre"),
            ("a table", "une table"),
            ("some books", "des livres"),
            ("some friends", "des amis"),
            ("a small boy", "un petit garçon"),
            ("a small girl", "une petite fille"),
            ("cheese", "le fromage"),
            ("movement", "le mouvement"),
            ("nation", "la nation"),
            ("beauty", "la beauté"),
        ],
    },
    {
        "id": "l_genres",
        "title": "The Gender of French Nouns",
        "title_fr": "Le genre des noms français",
        "course": "Grammaire/Bases/Gender.txt",
        "subtopics": [
            sub("gender_basics", "Masculine and feminine", [
                mcq("Which article is masculine singular?", ["le", "la", "les"], 0, "le = the (masculine singular)."),
                cloze("The woman = ___ femme.", "la", "femme is feminine.", "The woman = la femme."),
                typing("Translate: the book", "le livre", "livre is masculine."),
                mcq("Which noun is feminine?", ["la maison", "le livre", "le garçon"], 0, "la maison is feminine."),
            ]),
            sub("endings", "Common endings", [
                mcq("Nouns ending in -tion are usually...", ["feminine", "masculine", "plural"], 0, "-tion is a common feminine ending."),
                mcq("Nouns ending in -ment are usually...", ["masculine", "feminine", "plural"], 0, "-ment is a common masculine ending."),
                cloze("« la nation » means ___.", "nation", "nation is feminine.", "« la nation » means nation."),
                typing("Translate: cheese", "le fromage", "fromage is masculine."),
            ]),
            sub("exceptions", "Exceptions and strategy", [
                mcq("Which noun is masculine despite ending in -e?", ["le problème", "la problème", "les problème"], 0, "problème is masculine."),
                cloze("« le père » means ___.", "father", "père is masculine.", "« le père » means father."),
                typing("Translate: the mother", "la mère", "mère is feminine."),
                mcq("What should you learn with each noun?", ["its article", "its plural only", "its pronunciation only"], 0, "Learn nouns with their article to remember gender."),
            ]),
        ],
        "sheet_pairs": [
            ("the boy", "le garçon"),
            ("the girl", "la fille"),
            ("the book", "le livre"),
            ("the table", "la table"),
            ("the man", "l'homme"),
            ("the woman", "la femme"),
            ("cheese", "le fromage"),
            ("movement", "le mouvement"),
            ("desk", "le bureau"),
            ("tourism", "le tourisme"),
            ("mirror", "le miroir"),
            ("nation", "la nation"),
            ("decision", "la décision"),
            ("beauty", "la beauté"),
            ("baguette", "la baguette"),
            ("luck", "la chance"),
            ("patience", "la patience"),
            ("the problem", "le problème"),
            ("an actor", "un acteur"),
            ("an actress", "une actrice"),
            ("a student (m.)", "un étudiant"),
            ("a student (f.)", "une étudiante"),
            ("a friend (m.)", "un ami"),
            ("a friend (f.)", "une amie"),
        ],
    },
    {
        "id": "l_pluriel",
        "title": "The Plural of French Nouns",
        "title_fr": "Le pluriel des noms français",
        "course": "Grammaire/Noms/Plural.txt",
        "subtopics": [
            sub("regular", "The regular plural", [
                mcq("What is the plural of « le livre »?", ["les livres", "les livre", "le livres"], 0, "Add -s and change the article."),
                cloze("The tables = ___ tables.", "les", "les = the (plural).", "The tables = les tables."),
                typing("Translate: the girls", "les filles", "fille adds -s in the plural."),
                mcq("What letter is usually added for plural?", ["-s", "-x", "-e"], 0, "Most nouns add -s."),
            ]),
            sub("irregular", "Irregular plurals", [
                mcq("What is the plural of « le journal »?", ["les journaux", "les journals", "les journal"], 0, "-al often becomes -aux."),
                cloze("The animals = les ___.", "animaux", "animal → animaux.", "The animals = les animaux."),
                typing("Translate: the hotels", "les hôtels", "hôtel adds -s."),
                mcq("Nouns ending in -al often form the plural with...", ["-aux", "-als", "-es"], 0, "journal → journaux."),
            ]),
            sub("usage", "Plural articles and agreement", [
                mcq("Which article is plural?", ["les", "le", "la"], 0, "les = the (plural)."),
                cloze("The children play outside. = Les enfants ___ dehors.", "jouent", "jouer → ils jouent.", "The children play outside. = Les enfants jouent dehors."),
                typing("Translate: the flowers are beautiful", "Les fleurs sont belles.", "fleur is feminine plural."),
                mcq("The plural -s is usually...", ["silent", "pronounced", "doubled"], 0, "The plural -s is usually silent."),
            ]),
        ],
        "sheet_pairs": [
            ("the books", "les livres"),
            ("the tables", "les tables"),
            ("friends", "des amis"),
            ("girls", "des filles"),
            ("the courses", "les cours"),
            ("the voices", "les voix"),
            ("the noses", "les nez"),
            ("the newspapers", "les journaux"),
            ("the animals", "les animaux"),
            ("the horses", "les chevaux"),
            ("the boats", "les bateaux"),
            ("the fires", "les feux"),
            ("the games", "les jeux"),
            ("the jewels", "les bijoux"),
            ("the holes", "les trous"),
            ("the festivals", "les festivals"),
            ("the small boys", "les petits garçons"),
            ("the small girls", "les petites filles"),
            ("the children", "les enfants"),
            ("the flowers", "les fleurs"),
        ],
    },
    {
        "id": "l_articles_definis",
        "title": "Definite Articles — le, la, l', les",
        "title_fr": "Les articles définis — le, la, l', les",
        "course": "Grammaire/Articles/Definite_Articles.txt",
        "subtopics": [
            sub("forms", "The four forms", [
                mcq("Which definite article goes with « école »?", ["l'", "le", "la"], 0, "école starts with a vowel, so use l'."),
                cloze("The books = ___ livres.", "les", "les = the (plural).", "The books = les livres."),
                typing("Translate: the school", "l'école", "école starts with a vowel."),
                mcq("Which article is feminine singular?", ["la", "le", "les"], 0, "la = the (feminine singular)."),
            ]),
            sub("elision", "Elision", [
                mcq("Before a vowel, « le » becomes...", ["l'", "la", "les"], 0, "le becomes l' before a vowel."),
                cloze("The friend (m.) = ___ ami.", "l'", "ami starts with a vowel.", "The friend (m.) = l'ami."),
                typing("Translate: the hotel", "l'hôtel", "hôtel starts with a silent h."),
                mcq("Before a silent h, use...", ["l'", "le", "la"], 0, "Use l' before a silent h."),
            ]),
            sub("usage", "Usage and contractions", [
                mcq("Which sentence means « The book is interesting »?", ["Le livre est intéressant.", "La livre est intéressant.", "Les livre est intéressant."], 0, "livre is masculine singular."),
                cloze("The woman is kind. = ___ femme est gentille.", "La", "femme is feminine.", "The woman is kind. = La femme est gentille."),
                typing("Translate: The tables are new.", "Les tables sont neuves.", "tables is feminine plural."),
                mcq("Definite articles correspond to...", ["the", "a/an", "some"], 0, "le, la, l', les = the."),
            ]),
        ],
        "sheet_pairs": [
            ("the book", "le livre"),
            ("the table", "la table"),
            ("the school", "l'école"),
            ("the books", "les livres"),
            ("the friend (m.)", "l'ami"),
            ("the hotel", "l'hôtel"),
            ("the hero", "le héros"),
            ("the cinema", "le cinéma"),
            ("the beach", "la plage"),
            ("the children", "les enfants"),
            ("the market", "le marché"),
            ("the life", "la vie"),
            ("the chocolate", "le chocolat"),
            ("the French language", "le français"),
            ("the hands", "les mains"),
            ("the head", "la tête"),
            ("the city", "la ville"),
            ("the problem", "le problème"),
            ("the idea", "l'idée"),
            ("the water", "l'eau"),
        ],
    },
    {
        "id": "l_articles_indefinis",
        "title": "Indefinite Articles — un, une, des",
        "title_fr": "Les articles indéfinis — un, une, des",
        "course": "Grammaire/Articles/Indefinite_Articles.txt",
        "subtopics": [
            sub("forms", "The three forms", [
                mcq("Which indefinite article is feminine?", ["une", "un", "des"], 0, "une = a (feminine)."),
                cloze("A book = ___ livre.", "un", "livre is masculine.", "A book = un livre."),
                typing("Translate: a table", "une table", "table is feminine."),
                mcq("Which indefinite article is plural?", ["des", "un", "une"], 0, "des = some (plural)."),
            ]),
            sub("usage", "Usage and negation", [
                mcq("Which sentence means « I have a dog »?", ["J'ai un chien.", "J'ai une chien.", "J'ai des chien."], 0, "chien is masculine singular."),
                cloze("She has ___ friends.", "des", "amis is plural.", "She has des friends."),
                typing("Translate: I see a woman.", "Je vois une femme.", "femme is feminine."),
                mcq("In negative sentences, « un/une/des » often becomes...", ["de", "le", "la"], 0, "Je n'ai pas de chien."),
            ]),
            sub("omission", "Professions and nationalities", [
                mcq("Which sentence is correct: « I am a student »?", ["Je suis étudiant.", "Je suis un étudiant.", "Je suis une étudiant."], 0, "No article after être for professions."),
                cloze("He is a teacher. = Il est ___.", "professeur", "No article before professions after être.", "He is a teacher. = Il est professeur."),
                typing("Translate: She is French.", "Elle est française.", "française agrees with elle."),
                mcq("Professions after « être » usually take...", ["no article", "un", "une"], 0, "Je suis professeur."),
            ]),
        ],
        "sheet_pairs": [
            ("a book", "un livre"),
            ("a table", "une table"),
            ("some books", "des livres"),
            ("a man", "un homme"),
            ("a car", "une voiture"),
            ("ideas", "des idées"),
            ("a dog", "un chien"),
            ("a student", "un étudiant"),
            ("a teacher", "un professeur"),
            ("French (m.)", "français"),
            ("French (f.)", "française"),
            ("a brother", "un frère"),
            ("a sister", "une sœur"),
            ("no dog", "pas de chien"),
            ("no car", "pas de voiture"),
            ("no friends", "pas d'amis"),
            ("no time", "pas de temps"),
            ("a woman", "une femme"),
            ("a house", "une maison"),
            ("a garden", "un jardin"),
        ],
    },
    {
        "id": "l_articles_partitifs_contractes",
        "title": "Partitive and Contracted Articles",
        "title_fr": "Les articles partitifs et contractés",
        "course": "Grammaire/Articles/Partitive_and_Contracted_Articles.txt",
        "subtopics": [
            sub("partitive", "The partitive article", [
                mcq("Which partitive article goes with « pain » (bread, m.)?", ["du", "de la", "des"], 0, "pain is masculine: du pain."),
                cloze("I drink ___ water.", "de l'", "eau starts with a vowel.", "I drink de l' water."),
                typing("Translate: I eat some cheese.", "Je mange du fromage.", "fromage is masculine."),
                mcq("Which partitive article is feminine?", ["de la", "du", "des"], 0, "de la soupe = some soup."),
            ]),
            sub("contracted", "Contracted articles", [
                mcq("à + le =", ["au", "à le", "aux"], 0, "à + le = au."),
                cloze("I go ___ cinema.", "au", "à + le = au.", "I go au cinema."),
                typing("Translate: I come from the school.", "Je viens de l'école.", "de + l' = de l'."),
                mcq("de + les =", ["des", "de les", "du"], 0, "de + les = des."),
            ]),
            sub("quantity", "Quantities and negation", [
                mcq("After « beaucoup », use...", ["de", "du", "des"], 0, "beaucoup de travail."),
                cloze("I have a lot ___ work.", "de", "beaucoup de + noun.", "I have a lot de work."),
                typing("Translate: a lot of friends", "beaucoup d'amis", "de becomes d' before a vowel."),
                mcq("Which sentence means « I don't have any bread »?", ["Je n'ai pas de pain.", "Je n'ai pas du pain.", "Je n'ai pas le pain."], 0, "Negation uses de."),
            ]),
        ],
        "sheet_pairs": [
            ("some bread", "du pain"),
            ("some soup", "de la soupe"),
            ("some water", "de l'eau"),
            ("some fruit", "des fruits"),
            ("some cheese", "du fromage"),
            ("some vegetables", "des légumes"),
            ("a lot of work", "beaucoup de travail"),
            ("little time", "peu de temps"),
            ("enough money", "assez d'argent"),
            ("a glass of water", "un verre d'eau"),
            ("to the cinema", "au cinéma"),
            ("to the children", "aux enfants"),
            ("to the beach", "à la plage"),
            ("to the school", "à l'école"),
            ("from the market", "du marché"),
            ("from the beach", "de la plage"),
            ("from the school", "de l'école"),
            ("no bread", "pas de pain"),
            ("no water", "pas d'eau"),
            ("no friends", "pas d'amis"),
        ],
    },
    {
        "id": "l_adjectifs_accord",
        "title": "Adjective Agreement",
        "title_fr": "L'accord des adjectifs",
        "course": "Grammaire/Adjectifs/Agreement.txt",
        "subtopics": [
            sub("regular", "The regular pattern", [
                mcq("Which is correct: a small girl?", ["une petite fille", "une petit fille", "un petite fille"], 0, "petit → petite for feminine."),
                cloze("A small boy = un ___ garçon.", "petit", "garçon is masculine.", "A small boy = un petit garçon."),
                typing("Translate: a beautiful woman", "une belle femme", "beau → belle for feminine."),
                mcq("Adjectives usually agree with...", ["the noun", "the verb", "the subject pronoun"], 0, "Adjectives agree with the noun they describe."),
            ]),
            sub("irregular", "Irregular forms", [
                mcq("Feminine of « beau »?", ["belle", "beau", "beaux"], 0, "beau → belle."),
                cloze("A happy man = un homme ___.", "heureux", "heureux is masculine singular.", "A happy man = un homme heureux."),
                typing("Translate: a happy woman", "une femme heureuse", "heureux → heureuse."),
                mcq("Feminine of « vieux »?", ["vieille", "vieux", "vieilles"], 0, "vieux → vieille."),
            ]),
            sub("plural", "Plural and colors", [
                mcq("Plural feminine of « petit »?", ["petites", "petits", "petite"], 0, "petit → petites."),
                cloze("The girls are happy. = Les filles sont ___.", "heureuses", "heureux → heureuses.", "The girls are happy. = Les filles sont heureuses."),
                typing("Translate: the small boys", "les petits garçons", "petits agrees with masculine plural."),
                mcq("Colors derived from nouns are usually...", ["invariable", "always feminine", "always plural"], 0, "des yeux marron, des robes orange."),
            ]),
        ],
        "sheet_pairs": [
            ("a small boy", "un petit garçon"),
            ("a small girl", "une petite fille"),
            ("small boys", "des petits garçons"),
            ("small girls", "des petites filles"),
            ("a useful book", "un livre utile"),
            ("a useful table", "une table utile"),
            ("happy (m.)", "heureux"),
            ("happy (f.)", "heureuse"),
            ("old (m.)", "vieux"),
            ("old (f.)", "vieille"),
            ("active (m.)", "actif"),
            ("active (f.)", "active"),
            ("expensive (m.)", "cher"),
            ("expensive (f.)", "chère"),
            ("first (m.)", "premier"),
            ("first (f.)", "première"),
            ("beautiful (m.)", "beau"),
            ("beautiful (f.)", "belle"),
            ("new (m.)", "nouveau"),
            ("new (f.)", "nouvelle"),
            ("white (m.)", "blanc"),
            ("white (f.)", "blanche"),
            ("a red car", "une voiture rouge"),
            ("red cars", "des voitures rouges"),
            ("a blue shirt", "une chemise bleue"),
            ("brown eyes", "des yeux marron"),
            ("orange dresses", "des robes orange"),
        ],
    },
    {
        "id": "l_adjectifs_placement",
        "title": "Adjective Placement",
        "title_fr": "La place des adjectifs",
        "course": "Grammaire/Adjectifs/Placement.txt",
        "subtopics": [
            sub("after", "After the noun", [
                mcq("Where do most French adjectives go?", ["after the noun", "before the noun", "before the verb"], 0, "Most adjectives follow the noun."),
                cloze("A red car = une voiture ___.", "rouge", "rouge follows the noun.", "A red car = une voiture rouge."),
                typing("Translate: a French book", "un livre français", "français follows the noun."),
                mcq("Which sentence is correct?", ["une voiture rouge", "une rouge voiture", "un rouge voiture"], 0, "rouge follows the noun."),
            ]),
            sub("before", "Before the noun", [
                mcq("Which adjective usually comes before the noun?", ["grand", "rouge", "français"], 0, "Size adjectives usually come before the noun."),
                cloze("A big house = une ___ maison.", "grande", "grande agrees with maison.", "A big house = une grande maison."),
                typing("Translate: a good friend (m.)", "un bon ami", "bon comes before the noun."),
                mcq("Which group of adjectives often comes before the noun?", ["beauty, age, goodness, size", "colors, nationalities, shapes", "materials, religions"], 0, "BAGS adjectives usually come before."),
            ]),
            sub("meaning", "Meaning and multiple adjectives", [
                mcq("« un ancien professeur » means...", ["a former teacher", "an old teacher", "a young teacher"], 0, "ancien before the noun = former."),
                cloze("A beautiful white house = une belle maison ___.", "blanche", "blanche agrees with maison.", "A beautiful white house = une belle maison blanche."),
                typing("Translate: a tall man", "un homme grand", "grand after the noun = tall."),
                mcq("Placement can change...", ["meaning", "gender", "plural"], 0, "un grand homme = a great man; un homme grand = a tall man."),
            ]),
        ],
        "sheet_pairs": [
            ("a red car", "une voiture rouge"),
            ("a French book", "un livre français"),
            ("a round table", "une table ronde"),
            ("an intelligent man", "un homme intelligent"),
            ("a beautiful garden", "un beau jardin"),
            ("a young girl", "une jeune fille"),
            ("a good restaurant", "un bon restaurant"),
            ("a big house", "une grande maison"),
            ("two books", "deux livres"),
            ("the first day", "le premier jour"),
            ("a former teacher", "un ancien professeur"),
            ("an old teacher", "un professeur ancien"),
            ("a great man", "un grand homme"),
            ("a tall man", "un homme grand"),
            ("an unfortunate man", "un pauvre homme"),
            ("a poor man", "un homme pauvre"),
            ("a kind man", "un brave homme"),
            ("a brave man", "un homme brave"),
            ("a beautiful white house", "une belle maison blanche"),
            ("a good red wine", "un bon vin rouge"),
        ],
    },
    {
        "id": "l_adjectifs_comparatifs",
        "title": "Comparatives",
        "title_fr": "Les comparatifs",
        "course": "Grammaire/Adjectifs/Comparatives.txt",
        "subtopics": [
            sub("superiority", "Superiority", [
                mcq("« plus grand que » means...", ["taller than", "less tall than", "as tall as"], 0, "plus ... que = more ... than."),
                cloze("She is taller than me. = Elle est plus grande ___ moi.", "que", "plus ... que.", "She is taller than me. = Elle est plus grande que moi."),
                typing("Translate: faster than", "plus rapide que", "plus ... que = more ... than."),
                mcq("Which word means « more »?", ["plus", "moins", "aussi"], 0, "plus = more."),
            ]),
            sub("inferiority", "Inferiority and equality", [
                mcq("« moins » means...", ["less", "more", "as"], 0, "moins = less."),
                cloze("He is as tall as you. = Il est ___ grand que toi.", "aussi", "aussi ... que = as ... as.", "He is as tall as you. = Il est aussi grand que toi."),
                typing("Translate: less expensive than", "moins cher que", "moins ... que = less ... than."),
                mcq("« aussi ... que » means...", ["as ... as", "more ... than", "less ... than"], 0, "aussi ... que = as ... as."),
            ]),
            sub("irregular", "Irregular comparatives", [
                mcq("Comparative of « bon »?", ["meilleur", "plus bon", "bonnus"], 0, "bon → meilleur."),
                cloze("This book is better. = Ce livre est ___.", "meilleur", "meilleur = better (adjective).", "This book is better. = Ce livre est meilleur."),
                typing("Translate: better than", "meilleur que", "meilleur que = better than."),
                mcq("Comparative of « bien » (adverb)?", ["mieux", "plus bien", "meilleur"], 0, "bien → mieux."),
            ]),
        ],
        "sheet_pairs": [
            ("taller than", "plus grand que"),
            ("more interesting than", "plus intéressant que"),
            ("less tall than", "moins grand que"),
            ("less expensive", "moins cher"),
            ("as intelligent as", "aussi intelligent que"),
            ("as interesting", "aussi intéressant"),
            ("better (adj.)", "meilleur"),
            ("worse", "pire"),
            ("better (adv.)", "mieux"),
            ("more books than", "plus de livres que"),
            ("less time than", "moins de temps que"),
            ("as many friends as", "autant d'amis que"),
            ("She is taller than me", "Elle est plus grande que moi"),
            ("This book is more interesting than the other one", "Ce livre est plus intéressant que l'autre"),
            ("He is less tall than you", "Il est moins grand que toi"),
            ("She is as intelligent as him", "Elle est aussi intelligente que lui"),
            ("This restaurant is better than the other one", "Ce restaurant est meilleur que l'autre"),
            ("She works better than me", "Elle travaille mieux que moi"),
            ("I have more books than you", "J'ai plus de livres que toi"),
            ("She has less time than me", "Elle a moins de temps que moi"),
            ("We have as many friends as you", "Nous avons autant d'amis que vous"),
        ],
    },
    {
        "id": "l_adjectifs_superlatifs",
        "title": "Superlatives",
        "title_fr": "Les superlatifs",
        "course": "Grammaire/Adjectifs/Superlatives.txt",
        "subtopics": [
            sub("formation", "Formation and position", [
                mcq("Superlative of « grand » (m.)?", ["le plus grand", "plus grand", "le grand"], 0, "le plus grand = the tallest."),
                cloze("She is the tallest. = Elle est la ___ grande.", "plus", "la plus grande = the tallest.", "She is the tallest. = Elle est la plus grande."),
                typing("Translate: the most interesting", "le plus intéressant", "le plus + adjective."),
                mcq("Which article is used in the superlative?", ["definite article", "indefinite article", "partitive article"], 0, "le/la/les + plus/moins."),
            ]),
            sub("irregular", "Irregular superlatives", [
                mcq("Superlative of « bon »?", ["le meilleur", "le plus bon", "le mieux"], 0, "bon → le meilleur."),
                cloze("This is the best book. = C'est le ___ livre.", "meilleur", "meilleur = best (adjective).", "This is the best book. = C'est le meilleur livre."),
                typing("Translate: the worst", "le pire", "mauvais → le pire."),
                mcq("Superlative of « bien »?", ["le mieux", "le meilleur", "le plus bien"], 0, "bien → le mieux."),
            ]),
            sub("usage", "Usage", [
                mcq("Where does the superlative adjective usually go?", ["after the noun", "before the noun", "before the verb"], 0, "It keeps the adjective's usual position."),
                cloze("The most beautiful city = la ville la plus ___.", "belle", "belle agrees with ville.", "The most beautiful city = la ville la plus belle."),
                typing("Translate: the smallest boy", "le plus petit garçon", "petit comes before the noun."),
                mcq("« le moins » means...", ["the least", "the most", "the best"], 0, "le moins = the least."),
            ]),
        ],
        "sheet_pairs": [
            ("the biggest book", "le plus grand livre"),
            ("the most beautiful city", "la plus belle ville"),
            ("the least expensive ones", "les moins chers"),
            ("the most beautiful city (after noun)", "la ville la plus belle"),
            ("the most interesting book", "le livre le plus intéressant"),
            ("the tallest boy", "le plus grand garçon"),
            ("the youngest girl", "la plus jeune fille"),
            ("the best restaurant", "le meilleur restaurant"),
            ("the worst film", "le pire film"),
            ("works the best", "travaille le mieux"),
            ("the fastest", "le plus vite"),
            ("the slowest", "le moins vite"),
            ("the most beautiful city in France", "la plus belle ville de France"),
            ("the best restaurant in the neighborhood", "le meilleur restaurant du quartier"),
            ("the smallest boy", "le plus petit garçon"),
            ("the least", "le moins"),
            ("the most", "le plus"),
            ("the best (adj.)", "le meilleur"),
            ("the worst", "le pire"),
            ("the best (adv.)", "le mieux"),
        ],
    },
    {
        "id": "l_pronoms_personnels",
        "title": "Subject Pronouns and Stress Pronouns",
        "title_fr": "Les pronoms sujets et les pronoms toniques",
        "course": "Grammaire/Pronoms/Personal_Pronouns.txt",
        "subtopics": [
            sub("subject", "Subject pronouns", [
                mcq("Which pronoun replaces « Marie et Paul »?", ["ils", "elles", "nous"], 0, "A mixed group uses ils."),
                cloze("« nous » means ___.", "we", "nous = we.", "« nous » means we."),
                typing("Translate: they (feminine)", "elles", "elles = they (feminine)."),
                mcq("Which pronoun is used for a mixed group?", ["ils", "elles", "on"], 0, "ils is used for a mixed or masculine group."),
            ]),
            sub("stress", "Stress pronouns", [
                mcq("Which stress pronoun corresponds to « je »?", ["moi", "toi", "lui"], 0, "je → moi."),
                cloze("It's me. = C'est ___.", "moi", "moi = me.", "It's me. = C'est moi."),
                typing("Translate: with you (informal)", "avec toi", "toi is the stress pronoun for tu."),
                mcq("Which stress pronoun corresponds to « ils »?", ["eux", "elles", "nous"], 0, "ils → eux."),
            ]),
            sub("usage", "Usage", [
                mcq("Which sentence is correct?", ["Lui, il travaille.", "Il lui travaille.", "Lui travaille il."], 0, "Use the stress pronoun for emphasis."),
                cloze("She is taller than me. = Elle est plus grande que ___.", "moi", "moi is used after a comparison.", "She is taller than me. = Elle est plus grande que moi."),
                typing("Translate: according to them (m.)", "selon eux", "eux = them (masculine)."),
                mcq("Stress pronouns are used after...", ["prepositions", "verbs only", "articles"], 0, "avec moi, chez lui, pour eux."),
            ]),
        ],
        "sheet_pairs": [
            ("I", "je"),
            ("you (informal)", "tu"),
            ("he", "il"),
            ("she", "elle"),
            ("one / we", "on"),
            ("we", "nous"),
            ("you (formal/plural)", "vous"),
            ("they (masculine/mixed)", "ils"),
            ("they (feminine)", "elles"),
            ("me (stress)", "moi"),
            ("you (stress, informal)", "toi"),
            ("him (stress)", "lui"),
            ("her (stress)", "elle"),
            ("us (stress)", "nous"),
            ("them (stress, m.)", "eux"),
            ("them (stress, f.)", "elles"),
            ("with me", "avec moi"),
            ("at his place", "chez lui"),
            ("for them", "pour eux"),
            ("according to her", "selon elle"),
            ("as for me", "moi"),
            ("taller than me", "plus grande que moi"),
        ],
    },
    {
        "id": "l_pronoms_objets",
        "title": "Direct and Indirect Object Pronouns",
        "title_fr": "Les pronoms objets directs et indirects",
        "course": "Grammaire/Pronoms/Object_Pronouns.txt",
        "subtopics": [
            sub("direct", "Direct object pronouns", [
                mcq("Which pronoun replaces « le livre »?", ["le", "la", "les"], 0, "le replaces a masculine singular noun."),
                cloze("I see her. = Je ___ vois.", "la", "la replaces a feminine singular noun.", "I see her. = Je la vois."),
                typing("Translate: I see them (m.)", "Je les vois.", "les replaces a plural noun."),
                mcq("Which pronoun replaces « les fleurs »?", ["les", "le", "la"], 0, "les replaces a plural noun."),
            ]),
            sub("indirect", "Indirect object pronouns", [
                mcq("Which pronoun replaces « à Marie »?", ["lui", "leur", "la"], 0, "lui replaces à + a singular person."),
                cloze("I speak to them. = Je ___ parle.", "leur", "leur replaces à + plural people.", "I speak to them. = Je leur parle."),
                typing("Translate: He gives me a book.", "Il me donne un livre.", "me = to me."),
                mcq("Which pronoun replaces « à mes parents »?", ["leur", "lui", "les"], 0, "leur replaces à + plural people."),
            ]),
            sub("placement", "Placement and negation", [
                mcq("Where does the object pronoun go in « Je vois le film »?", ["before the verb", "after the verb", "at the end"], 0, "Je le vois."),
                cloze("I don't see him. = Je ne ___ vois pas.", "le", "le goes before the verb.", "I don't see him. = Je ne le vois pas."),
                typing("Translate: She does not call them.", "Elle ne les appelle pas.", "les goes before the verb."),
                mcq("In a negative sentence, « ne ... pas » goes...", ["around the verb and pronoun", "before the pronoun", "after pas"], 0, "Je ne le vois pas."),
            ]),
        ],
        "sheet_pairs": [
            ("me (direct)", "me"),
            ("you (direct, informal)", "te"),
            ("him / it (m.)", "le"),
            ("her / it (f.)", "la"),
            ("us (direct)", "nous"),
            ("you (direct, formal/plural)", "vous"),
            ("them (direct)", "les"),
            ("to me", "me"),
            ("to you (informal)", "te"),
            ("to him / to her", "lui"),
            ("to us", "nous"),
            ("to you (formal/plural)", "vous"),
            ("to them", "leur"),
            ("I see him", "Je le vois"),
            ("I see her", "Je la vois"),
            ("I see them", "Je les vois"),
            ("I speak to her", "Je lui parle"),
            ("I speak to them", "Je leur parle"),
            ("I don't see him", "Je ne le vois pas"),
            ("She calls me", "Elle m'appelle"),
            ("He gives it to me", "Il me le donne"),
            ("She shows them to us", "Elle nous les montre"),
            ("I give it to him", "Je le lui donne"),
        ],
    },
    {
        "id": "l_pronoms_possessifs",
        "title": "Possessive Adjectives and Pronouns",
        "title_fr": "Les adjectifs et pronoms possessifs",
        "course": "Grammaire/Pronoms/Possessive_Pronouns.txt",
        "subtopics": [
            sub("adjectives", "Possessive adjectives", [
                mcq("Choose: ___ livre (my book, m.)", ["mon", "ma", "mes"], 0, "livre is masculine singular."),
                cloze("My sister = ___ sœur.", "ma", "sœur is feminine singular.", "My sister = ma sœur."),
                typing("Translate: their house", "leur maison", "maison is feminine singular."),
                mcq("Possessive adjectives agree with...", ["the noun possessed", "the owner", "the verb"], 0, "They agree with the thing possessed."),
            ]),
            sub("pronouns", "Possessive pronouns", [
                mcq("Which means « mine » (m. sing.)?", ["le mien", "le tien", "le sien"], 0, "le mien = mine (m.)."),
                cloze("This book is mine. = Ce livre est le ___.", "mien", "le mien = mine.", "This book is mine. = Ce livre est le mien."),
                typing("Translate: ours (f. sing.)", "la nôtre", "la nôtre = ours (f.)."),
                mcq("Which means « theirs » (m. pl.)?", ["les leurs", "les leur", "les nôtres"], 0, "les leurs = theirs (m. pl.)."),
            ]),
            sub("usage", "Usage", [
                mcq("Choose: ___ parents (my parents)", ["mes", "mon", "ma"], 0, "parents is plural."),
                cloze("Her brother = ___ frère.", "son", "frère is masculine singular.", "Her brother = son frère."),
                typing("Translate: your (formal) car", "votre voiture", "voiture is feminine singular."),
                mcq("Before a feminine vowel-initial noun, use...", ["mon/ton/son", "ma/ta/sa", "mes/tes/ses"], 0, "mon amie, ton école, son histoire."),
            ]),
        ],
        "sheet_pairs": [
            ("my book", "mon livre"),
            ("my table", "ma table"),
            ("my books", "mes livres"),
            ("your brother", "ton frère"),
            ("his/her sister", "sa sœur"),
            ("our house", "notre maison"),
            ("their car", "leur voiture"),
            ("my friend (f.)", "mon amie"),
            ("your school", "ton école"),
            ("his/her story", "son histoire"),
            ("mine (m. sing.)", "le mien"),
            ("mine (f. sing.)", "la mienne"),
            ("yours (m. sing.)", "le tien"),
            ("yours (f. sing.)", "la tienne"),
            ("his/hers (m. sing.)", "le sien"),
            ("ours (m. sing.)", "le nôtre"),
            ("ours (f. sing.)", "la nôtre"),
            ("yours (formal, m. sing.)", "le vôtre"),
            ("theirs (m. pl.)", "les leurs"),
            ("my parents", "mes parents"),
            ("your (formal) car", "votre voiture"),
            ("their children", "leurs enfants"),
        ],
    },
    {
        "id": "l_pronoms_reflechis",
        "title": "Reflexive Pronouns and Verbs",
        "title_fr": "Les pronoms réfléchis et les verbes pronominaux",
        "course": "Grammaire/Pronoms/Reflexive_Pronouns.txt",
        "subtopics": [
            sub("forms", "Reflexive pronouns", [
                mcq("Which reflexive pronoun goes with « je »?", ["me", "te", "se"], 0, "je me lave."),
                cloze("She washes herself. = Elle ___ lave.", "se", "elle se lave.", "She washes herself. = Elle se lave."),
                typing("Translate: we get up", "nous nous levons", "nous nous levons."),
                mcq("Which reflexive pronoun goes with « vous »?", ["vous", "nous", "se"], 0, "vous vous levez."),
            ]),
            sub("conjugation", "Conjugation", [
                mcq("Choose: Je ___ lève.", ["me", "te", "se"], 0, "je me lève."),
                cloze("They go to bed. = Ils ___ couchent.", "se", "ils se couchent.", "They go to bed. = Ils se couchent."),
                typing("Translate: My name is Anna.", "Je m'appelle Anna.", "s'appeler → je m'appelle."),
                mcq("Reflexive pronouns usually go...", ["before the verb", "after the verb", "at the end"], 0, "Je me lève."),
            ]),
            sub("negation", "Negation and past tense", [
                mcq("Which is correct?", ["Je ne me lève pas.", "Je ne lève me pas.", "Je me ne lève pas."], 0, "ne + pronoun + verb + pas."),
                cloze("He does not shave. = Il ne ___ rase pas.", "se", "il ne se rase pas.", "He does not shave. = Il ne se rase pas."),
                typing("Translate: We do not get up early.", "Nous ne nous levons pas tôt.", "ne + nous + levons + pas."),
                mcq("In the passé composé, reflexive verbs use...", ["être", "avoir", "faire"], 0, "Je me suis levé(e)."),
            ]),
        ],
        "sheet_pairs": [
            ("I wash myself", "Je me lave"),
            ("you get up", "Tu te lèves"),
            ("he goes to bed", "Il se couche"),
            ("we get dressed", "Nous nous habillons"),
            ("you rest", "Vous vous reposez"),
            ("they wake up", "Ils se réveillent"),
            ("to get up", "se lever"),
            ("to go to bed", "se coucher"),
            ("to be called", "s'appeler"),
            ("to get dressed", "s'habiller"),
            ("to wash oneself", "se laver"),
            ("to wake up", "se réveiller"),
            ("to rest", "se reposer"),
            ("to have fun", "s'amuser"),
            ("my name is Anna", "Je m'appelle Anna"),
            ("I don't get up early", "Je ne me lève pas tôt"),
            ("he does not go to bed late", "Il ne se couche pas tard"),
            ("we do not rest", "Nous ne nous reposons pas"),
            ("I got up", "Je me suis levé(e)"),
            ("she went to bed", "Elle s'est couchée"),
            ("we had fun", "Nous nous sommes amusés"),
            ("they woke up", "Ils se sont réveillés"),
        ],
    },
    {
        "id": "l_pronoms_relatifs",
        "title": "Relative Pronouns — qui, que, où, dont",
        "title_fr": "Les pronoms relatifs — qui, que, où, dont",
        "course": "Grammaire/Pronoms/Relative_Pronouns.txt",
        "subtopics": [
            sub("qui_que", "qui and que", [
                mcq("Which pronoun is the subject of the relative clause?", ["qui", "que", "où"], 0, "qui is the subject."),
                cloze("The man ___ speaks is my father.", "qui", "qui is the subject of the clause.", "The man qui speaks is my father."),
                typing("Translate: the book that I am reading", "le livre que je lis", "que is the direct object."),
                mcq("Which pronoun is the direct object?", ["que", "qui", "dont"], 0, "que is the direct object."),
            ]),
            sub("ou_dont", "où and dont", [
                mcq("Which means « where »?", ["où", "que", "dont"], 0, "où refers to a place."),
                cloze("The house ___ I live is small.", "où", "où refers to a place.", "The house où I live is small."),
                typing("Translate: the book I am talking about", "le livre dont je parle", "dont replaces de + noun."),
                mcq("« dont » often replaces...", ["de + noun", "à + noun", "le + noun"], 0, "dont replaces a noun introduced by de."),
            ]),
            sub("usage", "Choosing the right pronoun", [
                mcq("Choose: The film ___ I saw.", ["que", "qui", "dont"], 0, "que is the direct object."),
                cloze("The woman ___ arrives is my aunt.", "qui", "qui is the subject.", "The woman qui arrives is my aunt."),
                typing("Translate: the day when I arrived", "le jour où je suis arrivé", "où can refer to a time."),
                mcq("« que » becomes...", ["qu' before a vowel", "qui before a vowel", "que always"], 0, "le film qu'il regarde."),
            ]),
        ],
        "sheet_pairs": [
            ("the man who speaks", "L'homme qui parle"),
            ("the girl who sings", "La fille qui chante"),
            ("the book that is on the table", "Le livre qui est sur la table"),
            ("the book that I am reading", "Le livre que je lis"),
            ("the film that he is watching", "Le film qu'il regarde"),
            ("the house where I live", "La maison où j'habite"),
            ("the day when I arrived", "Le jour où je suis arrivé"),
            ("the book I am talking about", "Le livre dont je parle"),
            ("the author whose novel is known", "L'auteur dont le roman est connu"),
            ("who (subject)", "qui"),
            ("that (object)", "que"),
            ("where / when", "où"),
            ("of which / whose", "dont"),
            ("the woman who arrives", "La femme qui arrive"),
            ("the film that I saw", "Le film que j'ai vu"),
        ],
    },
    {
        "id": "l_pronoms_demonstratifs",
        "title": "Demonstrative Adjectives and Pronouns",
        "title_fr": "Les adjectifs et pronoms démonstratifs",
        "course": "Grammaire/Pronoms/Demonstrative_Pronouns.txt",
        "subtopics": [
            sub("adjectives", "Demonstrative adjectives", [
                mcq("Choose: ___ livre (this book, m.)", ["ce", "cet", "cette"], 0, "livre is masculine singular."),
                cloze("This woman = ___ femme.", "cette", "femme is feminine singular.", "This woman = cette femme."),
                typing("Translate: these books", "ces livres", "ces is plural."),
                mcq("Before a masculine vowel-initial noun, use...", ["cet", "ce", "cette"], 0, "cet homme, cet ami."),
            ]),
            sub("pronouns", "Demonstrative pronouns", [
                mcq("Which means « the one (m. sing.) »?", ["celui", "celle", "ceux"], 0, "celui = the one (m.)."),
                cloze("I prefer this one (f.). = Je préfère ___.", "celle", "celle = the one (f.).", "I prefer this one (f.). = Je préfère celle."),
                typing("Translate: those (m. pl.)", "ceux", "ceux = the ones (m.)."),
                mcq("Which means « those (f. pl.) »?", ["celles", "ceux", "celles-ci"], 0, "celles = the ones (f.)."),
            ]),
            sub("usage", "Usage", [
                mcq("What does « celui-ci » mean?", ["this one", "that one", "the ones"], 0, "-ci indicates this one."),
                cloze("This one here = ___ -ci.", "celui", "celui-ci = this one.", "This one here = celui -ci."),
                typing("Translate: the one that I like (f.)", "celle que j'aime", "celle que j'aime = the one I like."),
                mcq("« -là » indicates...", ["that one / further away", "this one / closer", "a plural"], 0, "-là indicates that one."),
            ]),
        ],
        "sheet_pairs": [
            ("this book", "ce livre"),
            ("this man", "cet homme"),
            ("this woman", "cette femme"),
            ("these books", "ces livres"),
            ("this book (here)", "ce livre-ci"),
            ("that book (there)", "ce livre-là"),
            ("this woman (here)", "cette femme-ci"),
            ("those books (there)", "ces livres-là"),
            ("the one (m. sing.)", "celui"),
            ("the one (f. sing.)", "celle"),
            ("the ones (m. pl.)", "ceux"),
            ("the ones (f. pl.)", "celles"),
            ("this one (m.)", "celui-ci"),
            ("that one (f.)", "celle-là"),
            ("those who work", "ceux qui travaillent"),
            ("the one who is speaking", "Celui qui parle"),
            ("the one I prefer", "Celle que je préfère"),
            ("the one that I like (f.)", "celle que j'aime"),
            ("the one (m.) that I see", "celui que je vois"),
            ("the ones (f.) that I see", "celles que je vois"),
        ],
    },
    {
        "id": "l_present_er",
        "title": "Regular -er Verbs in the Present Tense",
        "title_fr": "Les verbes réguliers en -er au présent",
        "course": "Conjugaison/Indicatif/Present_ER_Verbs.txt",
        "subtopics": [
            sub("conjugation", "Conjugation", [
                mcq("Choose: Nous ___ français.", ["parlons", "parlez", "parlent"], 0, "nous parlons."),
                cloze("I live in Paris. = J'___ à Paris.", "habite", "habiter → j'habite.", "I live in Paris. = J'habite à Paris."),
                typing("Translate: She works here.", "Elle travaille ici.", "travailler → elle travaille."),
                mcq("What is the ending for « ils »?", ["-ent", "-ont", "-ez"], 0, "ils parlent."),
            ]),
            sub("spelling", "Spelling changes", [
                mcq("Nous ___ (manger) = we eat.", ["mangeons", "mangons", "mangez"], 0, "manger → nous mangeons."),
                cloze("We begin. = Nous ___.", "commençons", "commencer → nous commençons.", "We begin. = Nous commençons."),
                typing("Translate: I like music.", "J'aime la musique.", "aimer → j'aime."),
                mcq("Which verb means « to study »?", ["étudier", "habiter", "travailler"], 0, "étudier = to study."),
            ]),
            sub("usage", "Usage", [
                mcq("Which sentence is correct?", ["Elle parle français.", "Elle parles français.", "Elle parlent français."], 0, "elle parle."),
                cloze("They live in Lyon. = Ils ___ à Lyon.", "habitent", "habiter → ils habitent.", "They live in Lyon. = Ils habitent à Lyon."),
                typing("Translate: We work together.", "Nous travaillons ensemble.", "travailler → nous travaillons."),
                mcq("Most French verbs end in...", ["-er", "-ir", "-re"], 0, "Most verbs belong to the -er group."),
            ]),
        ],
        "sheet_pairs": [
            ("to speak", "parler"),
            ("to live", "habiter"),
            ("to like / to love", "aimer"),
            ("to work", "travailler"),
            ("to study", "étudier"),
            ("to eat", "manger"),
            ("to begin", "commencer"),
            ("to watch", "regarder"),
            ("to listen", "écouter"),
            ("I speak", "je parle"),
            ("you speak", "tu parles"),
            ("he speaks", "il parle"),
            ("we speak", "nous parlons"),
            ("you speak (formal/plural)", "vous parlez"),
            ("they speak", "ils parlent"),
            ("I live in Paris", "J'habite à Paris"),
            ("you like music", "Tu aimes la musique"),
            ("she works here", "Elle travaille ici"),
            ("we study French", "Nous étudions le français"),
            ("we eat", "nous mangeons"),
            ("we begin", "nous commençons"),
            ("I like music", "J'aime la musique"),
            ("they live in Lyon", "Ils habitent à Lyon"),
            ("we work together", "Nous travaillons ensemble"),
        ],
    },
    {
        "id": "l_present_ir",
        "title": "Regular -ir and -re Verbs in the Present Tense",
        "title_fr": "Les verbes réguliers en -ir et -re au présent",
        "course": "Conjugaison/Indicatif/Present_IR_RE_Verbs.txt",
        "subtopics": [
            sub("ir", "Regular -ir verbs", [
                mcq("Choose: Je ___ (finir).", ["finis", "finit", "finissons"], 0, "je finis."),
                cloze("We finish. = Nous ___.", "finissons", "finir → nous finissons.", "We finish. = Nous finissons."),
                typing("Translate: They choose.", "Ils choisissent.", "choisir → ils choisissent."),
                mcq("Which ending goes with « nous » for -ir verbs?", ["-issons", "-ons", "-ez"], 0, "nous finissons."),
            ]),
            sub("re", "Regular -re verbs", [
                mcq("Choose: Je ___ (vendre).", ["vends", "vend", "vendez"], 0, "je vends."),
                cloze("He answers. = Il ___.", "répond", "répondre → il répond.", "He answers. = Il répond."),
                typing("Translate: We wait.", "Nous attendons.", "attendre → nous attendons."),
                mcq("Which verb means « to sell »?", ["vendre", "attendre", "répondre"], 0, "vendre = to sell."),
            ]),
            sub("usage", "Usage", [
                mcq("Which sentence is correct?", ["Elle finit le travail.", "Elle finis le travail.", "Elle finissent le travail."], 0, "elle finit."),
                cloze("They sell books. = Ils ___ des livres.", "vendent", "vendre → ils vendent.", "They sell books. = Ils vendent des livres."),
                typing("Translate: I succeed.", "Je réussis.", "réussir → je réussis."),
                mcq("Which group is the second conjugation?", ["-ir verbs", "-er verbs", "-re verbs"], 0, "-ir verbs are the second group."),
            ]),
        ],
        "sheet_pairs": [
            ("to finish", "finir"),
            ("to choose", "choisir"),
            ("to succeed", "réussir"),
            ("to grow", "grandir"),
            ("to obey", "obéir"),
            ("to sell", "vendre"),
            ("to wait", "attendre"),
            ("to answer", "répondre"),
            ("to go down", "descendre"),
            ("to lose", "perdre"),
            ("I finish", "je finis"),
            ("we finish", "nous finissons"),
            ("they choose", "ils choisissent"),
            ("I sell", "je vends"),
            ("he answers", "il répond"),
            ("we wait", "nous attendons"),
            ("they sell books", "Ils vendent des livres"),
            ("I succeed", "Je réussis"),
            ("she finishes the work", "Elle finit le travail"),
            ("we answer the question", "Nous répondons à la question"),
            ("they choose the menu", "Ils choisissent le menu"),
        ],
    },
    {
        "id": "l_present_irreguliers",
        "title": "Common Irregular Verbs in the Present Tense",
        "title_fr": "Les verbes irréguliers courants au présent",
        "course": "Conjugaison/Indicatif/Present_Irregular_Verbs.txt",
        "subtopics": [
            sub("core", "Essential irregular verbs", [
                mcq("Choose: Je ___ (aller).", ["vais", "vas", "va"], 0, "je vais."),
                cloze("We can. = Nous ___.", "pouvons", "pouvoir → nous pouvons.", "We can. = Nous pouvons."),
                typing("Translate: They want.", "Ils veulent.", "vouloir → ils veulent."),
                mcq("Which verb means « to know (facts) »?", ["savoir", "connaître", "pouvoir"], 0, "savoir = to know facts."),
            ]),
            sub("prendre_venir", "prendre and venir", [
                mcq("Choose: Ils ___ le train.", ["prennent", "prend", "prenez"], 0, "prendre → ils prennent."),
                cloze("She comes. = Elle ___.", "vient", "venir → elle vient.", "She comes. = Elle vient."),
                typing("Translate: I take.", "Je prends.", "prendre → je prends."),
                mcq("Which verb means « to go out »?", ["sortir", "partir", "dormir"], 0, "sortir = to go out."),
            ]),
            sub("usage", "Usage", [
                mcq("Which sentence is correct?", ["Je fais mes devoirs.", "Je fait mes devoirs.", "Je faisons mes devoirs."], 0, "je fais."),
                cloze("He says the truth. = Il ___ la vérité.", "dit", "dire → il dit.", "He says the truth. = Il dit la vérité."),
                typing("Translate: We see the film.", "Nous voyons le film.", "voir → nous voyons."),
                mcq("Which verb means « must / have to »?", ["devoir", "pouvoir", "vouloir"], 0, "devoir = must."),
            ]),
        ],
        "sheet_pairs": [
            ("to be", "être"),
            ("to have", "avoir"),
            ("to go", "aller"),
            ("to do / to make", "faire"),
            ("to take", "prendre"),
            ("to come", "venir"),
            ("can / to be able", "pouvoir"),
            ("to want", "vouloir"),
            ("must / to have to", "devoir"),
            ("to know (facts)", "savoir"),
            ("to see", "voir"),
            ("to say", "dire"),
            ("to put", "mettre"),
            ("to leave", "partir"),
            ("to go out", "sortir"),
            ("to sleep", "dormir"),
            ("I go", "je vais"),
            ("we can", "nous pouvons"),
            ("they want", "ils veulent"),
            ("they take the train", "Ils prennent le train"),
            ("she comes", "elle vient"),
            ("I take", "je prends"),
            ("he says the truth", "Il dit la vérité"),
            ("we see the film", "Nous voyons le film"),
            ("I do my homework", "Je fais mes devoirs"),
            ("you must leave", "Tu dois partir"),
            ("they want to learn", "Ils veulent apprendre"),
        ],
    },
    {
        "id": "l_imperatif",
        "title": "The Imperative",
        "title_fr": "L'impératif",
        "course": "Conjugaison/Imperatif/Imperative.txt",
        "subtopics": [
            sub("forms", "Regular imperative forms", [
                mcq("Which is the imperative for « tu » with « parler »?", ["parle", "parles", "parlez"], 0, "-er verbs drop the -s."),
                cloze("Let's go! = ___ !", "Allons", "aller → allons.", "Let's go! = Allons !"),
                typing("Translate: Listen! (vous)", "Écoutez !", "écouter → écoutez."),
                mcq("Which is the imperative for « nous » with « aller »?", ["allons", "allez", "va"], 0, "aller → allons."),
            ]),
            sub("irregular", "Irregular imperatives", [
                mcq("Which is the imperative for « tu » with « être »?", ["sois", "es", "soyez"], 0, "être → sois."),
                cloze("Be nice! (vous) = ___ gentils !", "Soyez", "être → soyez.", "Be nice! (vous) = Soyez gentils !"),
                typing("Translate: Have courage! (tu)", "Aie du courage !", "avoir → aie."),
                mcq("Which is the imperative for « vous » with « faire »?", ["faites", "fait", "fais"], 0, "faire → faites."),
            ]),
            sub("reflexive", "Reflexive and negative imperatives", [
                mcq("Which is correct for « get up » (tu)?", ["lève-toi", "te lève", "lèves-toi"], 0, "The pronoun follows with a hyphen."),
                cloze("Don't speak! = Ne ___ pas !", "parle", "parler → parle.", "Don't speak! = Ne parle pas !"),
                typing("Translate: Let's sit down.", "Asseyons-nous.", "s'asseoir → asseyons-nous."),
                mcq("In the negative imperative, the pronoun goes...", ["after the verb with a hyphen", "before the verb", "after pas"], 0, "Affirmative: lève-toi; negative: ne te lève pas."),
            ]),
        ],
        "sheet_pairs": [
            ("speak! (tu)", "Parle !"),
            ("let's speak!", "Parlons !"),
            ("speak! (vous)", "Parlez !"),
            ("finish! (tu)", "Finis !"),
            ("let's finish!", "Finissons !"),
            ("finish! (vous)", "Finissez !"),
            ("sell! (tu)", "Vends !"),
            ("let's sell!", "Vendons !"),
            ("sell! (vous)", "Vendez !"),
            ("be! (tu)", "Sois !"),
            ("let's be!", "Soyons !"),
            ("be! (vous)", "Soyez !"),
            ("have! (tu)", "Aie !"),
            ("let's have!", "Ayons !"),
            ("have! (vous)", "Ayez !"),
            ("go! (tu)", "Va !"),
            ("let's go!", "Allons !"),
            ("go! (vous)", "Allez !"),
            ("do! (tu)", "Fais !"),
            ("let's do!", "Faisons !"),
            ("do! (vous)", "Faites !"),
            ("get up! (tu)", "Lève-toi !"),
            ("let's get up!", "Levons-nous !"),
            ("get up! (vous)", "Levez-vous !"),
            ("don't speak! (tu)", "Ne parle pas !"),
            ("don't get up! (tu)", "Ne te lève pas !"),
            ("let's not speak!", "Ne parlons pas !"),
            ("don't speak! (vous)", "Ne parlez pas !"),
            ("listen! (vous)", "Écoutez !"),
            ("have courage! (tu)", "Aie du courage !"),
            ("be nice! (vous)", "Soyez gentils !"),
        ],
    },
    {
        "id": "l_verbes_pronominautes",
        "title": "Pronominal Verbs",
        "title_fr": "Les verbes pronominaux",
        "course": "Conjugaison/Types_de_Verbes/Pronominal_Verbs.txt",
        "subtopics": [
            sub("conjugation", "Conjugation", [
                mcq("Choose: Je ___ lève.", ["me", "te", "se"], 0, "je me lève."),
                cloze("We get up. = Nous ___ levons.", "nous", "nous nous levons.", "We get up. = Nous nous levons."),
                typing("Translate: They go to bed.", "Ils se couchent.", "se coucher → ils se couchent."),
                mcq("Which reflexive pronoun goes with « tu »?", ["te", "me", "se"], 0, "tu te lèves."),
            ]),
            sub("meaning", "Meaning", [
                mcq("Which verb means « to get up »?", ["se lever", "se coucher", "s'habiller"], 0, "se lever = to get up."),
                cloze("My name is Anna. = Je ___ Anna.", "m'appelle", "s'appeler → je m'appelle.", "My name is Anna. = Je m'appelle Anna."),
                typing("Translate: She gets dressed.", "Elle s'habille.", "s'habiller → elle s'habille."),
                mcq("Which verb means « to wake up »?", ["se réveiller", "se lever", "se coucher"], 0, "se réveiller = to wake up."),
            ]),
            sub("negation", "Negation and past tense", [
                mcq("Which is correct?", ["Je ne me couche pas.", "Je ne couche me pas.", "Je me ne couche pas."], 0, "ne + pronoun + verb + pas."),
                cloze("He did not get up. = Il ne ___ est pas levé.", "s'", "se becomes s' before a vowel.", "He did not get up. = Il ne s'est pas levé."),
                typing("Translate: We did not go to bed early.", "Nous ne nous sommes pas couchés tôt.", "Pronominal verbs use être in the passé composé."),
                mcq("In the passé composé, pronominal verbs use...", ["être", "avoir", "faire"], 0, "Je me suis levé(e)."),
            ]),
        ],
        "sheet_pairs": [
            ("to get up", "se lever"),
            ("to go to bed", "se coucher"),
            ("to be called", "s'appeler"),
            ("to get dressed", "s'habiller"),
            ("to wash oneself", "se laver"),
            ("to wake up", "se réveiller"),
            ("to rest", "se reposer"),
            ("to have fun", "s'amuser"),
            ("I get up", "je me lève"),
            ("you get up", "tu te lèves"),
            ("he goes to bed", "il se couche"),
            ("we get up", "nous nous levons"),
            ("you get dressed", "vous vous habillez"),
            ("they go to bed", "ils se couchent"),
            ("my name is Anna", "Je m'appelle Anna"),
            ("she gets dressed", "Elle s'habille"),
            ("we do not rest", "Nous ne nous reposons pas"),
            ("I do not get up early", "Je ne me lève pas tôt"),
            ("I got up", "Je me suis levé(e)"),
            ("she went to bed", "Elle s'est couchée"),
            ("we had fun", "Nous nous sommes amusés"),
            ("they woke up", "Ils se sont réveillés"),
            ("we did not go to bed early", "Nous ne nous sommes pas couchés tôt"),
            ("get up! (tu)", "Lève-toi !"),
            ("let's get up!", "Levons-nous !"),
            ("get up! (vous)", "Levez-vous !"),
            ("don't get up! (tu)", "Ne te lève pas !"),
        ],
    },
] + EXTRA_LESSONS + EXTRA_LESSONS_2 + EXTRA_LESSONS_3 + EXTRA_LESSONS_4 + EXTRA_LESSONS_5 + EXTRA_LESSONS_6 + EXTRA_LESSONS_7 + EXTRA_LESSONS_8 + EXTRA_LESSONS_9 + EXTRA_LESSONS_10 + EXTRA_LESSONS_11


UNITS = [
    {
        "id": "u0_debutant",
        "title": "Beginner — the real basics",
        "description": "Alphabet, greetings, pronouns, essential verbs, numbers, simple sentences, and gender.",
        "lessons": [
            "l_debutant_alphabet",
            "l_debutant_greetings",
            "l_debutant_pronouns_verbs",
            "l_debutant_numbers",
            "l_debutant_sentences",
            "l_debutant_gender_articles",
        ],
    },
    {
        "id": "u1_bases",
        "title": "The Basics — Gender, Number, and Articles",
        "description": "Gender, plural forms, definite and indefinite articles, partitive and contracted articles.",
        "lessons": [
            "l_genres",
            "l_pluriel",
            "l_articles_definis",
            "l_articles_indefinis",
            "l_articles_partitifs_contractes",
        ],
    },
    {
        "id": "u2_noms_adjectifs",
        "title": "Nouns and Adjectives",
        "description": "Adjective agreement, placement, comparatives, and superlatives.",
        "lessons": [
            "l_adjectifs_accord",
            "l_adjectifs_placement",
            "l_adjectifs_comparatifs",
            "l_adjectifs_superlatifs",
        ],
    },
    {
        "id": "u3_pronoms",
        "title": "Pronouns",
        "description": "Subject and stress pronouns, object pronouns, possessives, reflexives, relatives, and demonstratives.",
        "lessons": [
            "l_pronoms_personnels",
            "l_pronoms_objets",
            "l_pronoms_possessifs",
            "l_pronoms_reflechis",
            "l_pronoms_relatifs",
            "l_pronoms_demonstratifs",
        ],
    },
    {
        "id": "u4_verbes_present",
        "title": "Verbs in the Present Tense",
        "description": "Regular -er, -ir, and -re verbs, common irregular verbs, the imperative, and pronominal verbs.",
        "lessons": [
            "l_present_er",
            "l_present_ir",
            "l_present_irreguliers",
            "l_imperatif",
            "l_verbes_pronominautes",
        ],
    },
    {
        "id": "u5_temps_passes",
        "title": "Past Tenses",
        "description": "The passé composé and the imparfait, with auxiliary verbs, agreement, and past-time narration.",
        "lessons": [
            "l_passe_compose",
            "l_imparfait",
        ],
    },
    {
        "id": "u6_futur",
        "title": "The Future",
        "description": "The near future with aller + infinitive and the futur simple, including irregular future stems.",
        "lessons": [
            "l_futur_proche",
            "l_futur_simple",
        ],
    },
    {
        "id": "u7_phrases",
        "title": "Sentence Building",
        "description": "Negation, questions, word order, prepositions, and conjunctions for more precise sentences.",
        "lessons": [
            "l_negation_questions",
            "l_prepositions_conjonctions",
        ],
    },
    {
        "id": "u8_temps_avances",
        "title": "Advanced Past Tenses",
        "description": "The passé récent for immediate past actions and the plus-que-parfait for actions completed before another past event.",
        "lessons": [
            "l_passe_recent",
            "l_plus_que_parfait",
        ],
    },
    {
        "id": "u9_modes",
        "title": "Conditional and Subjunctive",
        "description": "The conditionnel présent for politeness and hypotheses, and the subjonctif présent after necessity, desire, doubt, and emotion.",
        "lessons": [
            "l_conditionnel",
            "l_subjonctif",
        ],
    },
    {
        "id": "u10_quantites_idiomes",
        "title": "Quantities and Idioms",
        "description": "Expressions of quantity, containers, negation with quantities, and common French idioms and proverbs.",
        "lessons": [
            "l_quantites",
            "l_idiomes_proverbes",
        ],
    },
    {
        "id": "u11_prononciation",
        "title": "Pronunciation and Rhythm",
        "description": "Liaison, elision, nasal vowels, silent letters, rhythm, and intonation.",
        "lessons": [
            "l_prononciation_liaison",
        ],
    },
    {
        "id": "u12_adverbes_nombres",
        "title": "Adverbs, Numbers, and Time",
        "description": "Forming and placing adverbs, large numbers, ordinal numbers, dates, and telling time.",
        "lessons": [
            "l_adverbes",
            "l_nombres_dates_heures",
        ],
    },
    {
        "id": "u13_voix_discours",
        "title": "Passive Voice and Indirect Speech",
        "description": "The passive voice with être + past participle, and reported statements, questions, and commands.",
        "lessons": [
            "l_voix_passive",
            "l_discours_indirect",
        ],
    },
    {
        "id": "u14_formes_verbales",
        "title": "Verb Forms",
        "description": "The gerund with en + -ant and the present participle.",
        "lessons": [
            "l_gerondif_participe",
        ],
    },
    {
        "id": "u15_vie_quotidienne",
        "title": "Daily Life",
        "description": "Food, meals, restaurants, shopping, clothes, sizes, colors, and payment.",
        "lessons": [
            "l_nourriture",
            "l_achats",
        ],
    },
    {
        "id": "u16_voyages",
        "title": "Travel",
        "description": "Transport, tickets, hotels, and asking for directions.",
        "lessons": [
            "l_voyages",
        ],
    },
    {
        "id": "u17_travail_famille",
        "title": "Work and Family",
        "description": "Jobs, the workplace, job searches, family members, and relationships.",
        "lessons": [
            "l_travail",
            "l_famille",
        ],
    },
    {
        "id": "u18_sante",
        "title": "Health",
        "description": "Body parts, symptoms, doctor visits, pharmacy vocabulary, and emergencies.",
        "lessons": [
            "l_sante",
        ],
    },
    {
        "id": "u19_meteo",
        "title": "Weather",
        "description": "Weather conditions, seasons, forecasts, and useful items.",
        "lessons": [
            "l_meteo",
        ],
    },
    {
        "id": "u20_loisirs",
        "title": "Hobbies and Leisure",
        "description": "Sports, arts, culture, games, and outdoor activities.",
        "lessons": [
            "l_loisirs",
        ],
    },
    {
        "id": "u21_technologie",
        "title": "Technology",
        "description": "Devices, the internet, social media, and common digital actions.",
        "lessons": [
            "l_technologie",
        ],
    },
    {
        "id": "u22_pronoms_indefinis",
        "title": "Indefinite Pronouns",
        "description": "Someone, nobody, everything, several, and other indefinite pronouns.",
        "lessons": [
            "l_pronoms_indefinis",
        ],
    },
    {
        "id": "u23_futur_anterieur",
        "title": "The Future Perfect",
        "description": "Actions completed before a future moment, and suppositions about the past.",
        "lessons": [
            "l_futur_anterieur",
        ],
    },
    {
        "id": "u24_subjonctif_passe",
        "title": "The Past Subjunctive",
        "description": "Completed actions after emotion, doubt, necessity, and concession.",
        "lessons": [
            "l_subjonctif_passe",
        ],
    },
    {
        "id": "u25_propositions_relatives",
        "title": "Relative Clauses",
        "description": "Qui, que, dont, où, lequel, and ce qui/ce que.",
        "lessons": [
            "l_propositions_relatives",
        ],
    },
    {
        "id": "u26_politesse",
        "title": "Politeness",
        "description": "Polite basics, requests, and everyday expressions.",
        "lessons": [
            "l_politesse_expressions",
        ],
    },
    {
        "id": "u27_infinitif",
        "title": "Infinitive Constructions",
        "description": "Preposition + infinitive, verbal periphrases, and infinitive subjects.",
        "lessons": [
            "l_infinitif",
        ],
    },
    {
        "id": "u28_determinants",
        "title": "Determiners",
        "description": "Possessive and demonstrative adjectives.",
        "lessons": [
            "l_adjectifs_possessifs_demonstratifs",
        ],
    },
    {
        "id": "u29_temps_lieux",
        "title": "Time and Places",
        "description": "Duration and time prepositions, plus prepositions with countries and cities.",
        "lessons": [
            "l_duree_temps",
            "l_pays_villes",
        ],
    },
    {
        "id": "u30_conditionnel_passe",
        "title": "The Past Conditional",
        "description": "Unreal past actions, regrets, reproaches, and past suppositions.",
        "lessons": [
            "l_conditionnel_passe",
        ],
    },
    {
        "id": "u31_participe_passe",
        "title": "The Past Participle",
        "description": "Regular and irregular past participles, agreement, and usage.",
        "lessons": [
            "l_participe_passe",
        ],
    },
    {
        "id": "u32_pronoms_avances",
        "title": "Advanced Pronouns",
        "description": "The pronouns y and en, pronoun order, and imperative pronouns.",
        "lessons": [
            "l_pronoms_y_en",
            "l_ordre_pronoms",
        ],
    },
    {
        "id": "u33_distinctions",
        "title": "French Distinctions",
        "description": "C'est vs il est, savoir vs connaître, and bon vs bien.",
        "lessons": [
            "l_cest_il_est",
            "l_savoir_connaitre",
            "l_bon_bien",
        ],
    },
    {
        "id": "u34_temps_negation",
        "title": "Time and Advanced Negation",
        "description": "Temps/fois and duration nouns, plus advanced negative structures.",
        "lessons": [
            "l_temps_fois_journee",
            "l_negation_avancee",
        ],
    },
    {
        "id": "u35_interrogatifs",
        "title": "Interrogative Words",
        "description": "Quel, lequel, qu'est-ce qui/que, si, aussi, and non plus.",
        "lessons": [
            "l_interrogatifs",
        ],
    },
    {
        "id": "u36_passe_simple",
        "title": "The Passé Simple",
        "description": "The literary past tense used in written narratives.",
        "lessons": [
            "l_passe_simple",
        ],
    },
    {
        "id": "u37_passe_anterieur",
        "title": "The Passé Antérieur",
        "description": "The literary tense for an action completed before another past action.",
        "lessons": [
            "l_passe_anterieur",
        ],
    },
    {
        "id": "u38_imparfait_subjonctif",
        "title": "The Imperfect Subjunctive",
        "description": "The literary subjunctive used after past main verbs in formal writing.",
        "lessons": [
            "l_imparfait_subjonctif",
        ],
    },
    {
        "id": "u39_faux_amis",
        "title": "False Friends",
        "description": "French and English words that look alike but mean different things.",
        "lessons": [
            "l_faux_amis",
        ],
    },
    {
        "id": "u40_francais_familier",
        "title": "Informal and Spoken French",
        "description": "Dropping ne, contractions, slang, and verlan.",
        "lessons": [
            "l_francais_familier",
        ],
    },
    {
        "id": "u41_conventions_ecriture",
        "title": "French Writing Conventions",
        "description": "Punctuation spacing, guillemets, accents, and correspondence formulas.",
        "lessons": [
            "l_conventions_ecriture",
        ],
    },
    {
        "id": "u42_variantes_francophones",
        "title": "Francophone Variants",
        "description": "Belgian, Swiss, Quebec, and African French vocabulary and pronunciation.",
        "lessons": [
            "l_variantes_francophones",
        ],
    },
    {
        "id": "u43_vocabulaire_specialise",
        "title": "Specialized Vocabulary",
        "description": "Education, housing, banking, environment, politics, and media.",
        "lessons": [
            "l_vocabulaire_specialise",
        ],
    },
]


def make_sheet(lesson: dict) -> dict:
    elements = {}
    for english, french in lesson["sheet_pairs"]:
        element_id = uuid.uuid5(
            uuid.NAMESPACE_URL,
            f"nalang:{lesson['id']}:{english}:{french}",
        ).hex
        elements[element_id] = {
            "importance": {"default": 0.5},
            "en": [english],
            "fr": [french],
        }
    return {
        "schema": 2,
        "id": "lesson_en_fr_" + lesson["id"],
        "name": {
            "en": lesson["title"],
            "fr": lesson["title_fr"],
        },
        "langs": ["en", "fr"],
        "lesson": lesson["id"],
        "curriculum": "en_fr",
        "elements": elements,
    }


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--apply", action="store_true", help="write the files")
    args = parser.parse_args()

    lessons_by_id = {lesson["id"]: lesson for lesson in LESSONS}
    if len(lessons_by_id) != len(LESSONS):
        raise SystemExit("Duplicate lesson id")

    missing = [
        lesson["course"]
        for lesson in LESSONS
        if not (COURSES_DIR / lesson["course"]).exists()
    ]
    if missing:
        raise SystemExit("Missing course files: " + ", ".join(missing))

    previous: str | None = None
    for unit in UNITS:
        for lesson_id in unit["lessons"]:
            lesson = lessons_by_id[lesson_id]
            lesson["prerequisites"] = [previous] if previous else []
            previous = lesson_id

    total_exercises = 0
    total_sheets = 0
    for lesson in LESSONS:
        exercise_relative = Path(lesson["course"]).with_suffix(".json").as_posix()
        exercise_path = EXERCISES_DIR / exercise_relative
        if args.apply:
            exercise_path.parent.mkdir(parents=True, exist_ok=True)

        subtopics = []
        for subtopic in lesson["subtopics"]:
            exercises = []
            for index, exercise in enumerate(subtopic["exercises"], start=1):
                exercise = dict(exercise)
                exercise["id"] = f"{lesson['id']}_{subtopic['id']}_{index}"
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
        if args.apply:
            with exercise_path.open("w", encoding="utf-8", newline="\n") as handle:
                json.dump(data, handle, ensure_ascii=False, indent="\t")
                handle.write("\n")

        sheet_name = "lesson_en_fr_" + lesson["id"] + ".json"
        lesson["sheet"] = sheet_name
        sheet = make_sheet(lesson)
        if args.apply:
            (FICHES_DIR / sheet_name).write_text(
                json.dumps(sheet, ensure_ascii=False, indent="\t") + "\n",
                encoding="utf-8",
                newline="\n",
            )
        total_sheets += 1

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
                    "exercises": Path(lesson["course"]).with_suffix(".json").as_posix(),
                    "prerequisites": lesson["prerequisites"],
                    "sheet": lesson["sheet"],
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
        "src": "en",
        "dst": "fr",
        "units": curriculum_units,
    }
    if args.apply:
        CURRICULUM_PATH.parent.mkdir(parents=True, exist_ok=True)
        CURRICULUM_PATH.write_text(
            json.dumps(curriculum, ensure_ascii=False, indent="\t") + "\n",
            encoding="utf-8",
            newline="\n",
        )
        print(
            f"Wrote {total_exercises} exercises, {total_sheets} sheets, "
            f"and {CURRICULUM_PATH.relative_to(ROOT)}"
        )
    else:
        print(
            f"Dry run: {total_exercises} exercises, {total_sheets} sheets, "
            f"and {CURRICULUM_PATH.relative_to(ROOT)} would be written (use --apply)"
        )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
