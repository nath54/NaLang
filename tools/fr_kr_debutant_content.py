"""Authored beginner unit for the fr -> ko course."""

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
        "Hangul, salutations, pronoms et verbes essentiels, nombres, "
        "phrases simples, particules et politesse."
    ),
}

BEGINNER_LESSONS = [
    {
        "id": "l_kr_debutant_hangul",
        "title": "Hangul et prononciation",
        "course": "Debutant/Hangul_et_Prononciation.txt",
        "subtopics": [
            sub("consonnes", "Consonnes de base", [
                mcq("Combien de consonnes de base compte le Hangul ?", ["14", "10", "24"], 0, "Le Hangul compte 14 consonnes de base."),
                cloze("La consonne ㄱ se prononce ___.", "g/k", "ㄱ se prononce g ou k selon le contexte.", "La consonne ㄱ se prononce g/k."),
                cloze("La consonne ㄴ se prononce ___.", "n", "ㄴ se prononce n.", "La consonne ㄴ se prononce n."),
                typing("Écrire la consonne « s » en Hangul.", "ㅅ", "ㅅ correspond au son s."),
            ]),
            sub("voyelles", "Voyelles de base", [
                mcq("Combien de voyelles de base compte le Hangul ?", ["10", "14", "5"], 0, "Le Hangul compte 10 voyelles de base."),
                cloze("La voyelle ㅏ se prononce ___.", "a", "ㅏ se prononce a.", "La voyelle ㅏ se prononce a."),
                cloze("La voyelle ㅗ se prononce ___.", "o", "ㅗ se prononce o.", "La voyelle ㅗ se prononce o."),
                typing("Écrire la voyelle « i » en Hangul.", "ㅣ", "ㅣ correspond au son i."),
            ]),
            sub("syllabes", "Former une syllabe", [
                mcq("Quelle syllabe est formée de ㄱ + ㅏ ?", ["가", "강", "거"], 0, "ㄱ + ㅏ donne 가 (ga)."),
                cloze("ㄱ + ㅏ + ㅇ donne ___.", "강", "강 se prononce gang.", "ㄱ + ㅏ + ㅇ donne 강."),
                typing("Écrire « école » en coréen.", "학교", "학교 se prononce hak-gyo."),
            ]),
        ],
    },
    {
        "id": "l_kr_debutant_salutations",
        "title": "Salutations et se présenter",
        "course": "Debutant/Salutations_et_Se_Presenter.txt",
        "subtopics": [
            sub("salutations", "Salutations", [
                mcq("Comment dire « bonjour » poliment ?", ["안녕하세요", "감사합니다", "안녕히 가세요"], 0, "안녕하세요 = bonjour (poli)."),
                cloze("Merci = ___.", "감사합니다", "감사합니다 = merci (poli).", "Merci = 감사합니다."),
                cloze("Au revoir (à celui qui reste) = ___.", "안녕히 가세요", "안녕히 가세요 = au revoir.", "Au revoir = 안녕히 가세요."),
                typing("Traduire : oui.", "네", "네 = oui."),
            ]),
            sub("presentation", "Se présenter", [
                mcq("Comment demander son nom ?", ["이름이 뭐예요?", "어디에 가요?", "몇 살이에요?"], 0, "이름이 뭐예요? = comment tu t'appelles ?"),
                cloze("Je m'appelle Anna. = 저는 안나___.", "입니다", "저는 ...입니다 = je suis ...", "Je m'appelle Anna. = 저는 안나입니다."),
                cloze("Enchanté(e). = 만나서 ___.", "반갑습니다", "만나서 반갑습니다 = enchanté(e).", "Enchanté(e). = 만나서 반갑습니다."),
                typing("Traduire : Je viens de France.", "프랑스에서 왔어요", "프랑스에서 왔어요 = je viens de France."),
            ]),
            sub("politesse", "Politesse", [
                mcq("Comment dire « s'il vous plaît » ?", ["부탁합니다", "고맙습니다", "죄송합니다"], 0, "부탁합니다 = s'il vous plaît."),
                cloze("Je suis désolé(e). = ___.", "죄송합니다", "죄송합니다 = je suis désolé(e).", "Je suis désolé(e). = 죄송합니다."),
                cloze("Comment allez-vous ? = ___?", "어떻게 지내세요", "어떻게 지내세요? = comment allez-vous ?", "Comment allez-vous ? = 어떻게 지내세요?"),
                typing("Traduire : De rien.", "천만에요", "천만에요 = de rien."),
            ]),
        ],
    },
    {
        "id": "l_kr_debutant_pronoms_verbes",
        "title": "Pronoms et verbes essentiels",
        "course": "Debutant/Pronoms_et_Verbes_Essentiels.txt",
        "subtopics": [
            sub("pronoms", "Pronoms de base", [
                mcq("Quel pronom signifie « je » (poli) ?", ["저", "너", "그"], 0, "저 = je (forme polie)."),
                cloze("« nous » en coréen est ___.", "우리", "우리 = nous.", "« nous » en coréen est 우리."),
                cloze("« tu / toi » (familier) est ___.", "너", "너 = tu (familier).", "« tu » est 너."),
                typing("Traduire : il / lui.", "그", "그 = il / lui."),
            ]),
            sub("verbes_base", "Verbes essentiels", [
                mcq("Je suis étudiant. = 저는 학생___.", ["이에요", "먹어요", "가요"], 0, "학생이에요 = je suis étudiant."),
                cloze("J'ai un livre. = 책이 ___.", "있어요", "있어요 = il y a / j'ai.", "J'ai un livre. = 책이 있어요."),
                cloze("Je mange du riz. = 밥을 ___.", "먹어요", "먹어요 = je mange.", "Je mange du riz. = 밥을 먹어요."),
                typing("Traduire : Je vais à l'école.", "학교에 가요", "학교에 가요 = je vais à l'école."),
            ]),
            sub("verbes_frequents", "Autres verbes fréquents", [
                mcq("« 좋아하다 » signifie ___", ["aimer", "manger", "aller"], 0, "좋아하다 = aimer."),
                cloze("Je lis un livre. = 책을 ___.", "읽어요", "읽어요 = je lis.", "Je lis un livre. = 책을 읽어요."),
                cloze("Je bois de l'eau. = 물을 ___.", "마셔요", "마셔요 = je bois.", "Je bois de l'eau. = 물을 마셔요."),
                typing("Traduire : Je viens.", "와요", "와요 = je viens."),
            ]),
        ],
    },
    {
        "id": "l_kr_debutant_nombres",
        "title": "Nombres et âge",
        "course": "Debutant/Nombres_et_Age.txt",
        "subtopics": [
            sub("sino", "Nombres sino-coréens", [
                mcq("3 en sino-coréen = ___", ["삼", "이", "사"], 0, "삼 = trois."),
                cloze("5 = ___.", "오", "오 = cinq.", "5 = 오."),
                cloze("10 = ___.", "십", "십 = dix.", "10 = 십."),
                typing("Traduire : sept (sino-coréen).", "칠", "칠 = sept."),
            ]),
            sub("native", "Nombres natifs", [
                mcq("2 en coréen natif = ___", ["둘", "이", "셋"], 0, "둘 = deux (natif)."),
                cloze("3 (natif) = ___.", "셋", "셋 = trois (natif).", "3 (natif) = 셋."),
                cloze("5 (natif) = ___.", "다섯", "다섯 = cinq (natif).", "5 (natif) = 다섯."),
                typing("Traduire : un (natif).", "하나", "하나 = un (natif)."),
            ]),
            sub("age", "L'âge", [
                mcq("Quel âge as-tu ? = ___?", ["몇 살이에요", "어디에 가요", "이름이 뭐예요"], 0, "몇 살이에요? = quel âge as-tu ?"),
                cloze("J'ai vingt ans. = 저는 스무 ___예요.", "살", "스무 살 = vingt ans.", "J'ai vingt ans. = 저는 스무 살이에요."),
                cloze("J'ai huit ans. = 저는 여덟 ___이에요.", "살", "여덟 살 = huit ans.", "J'ai huit ans. = 저는 여덟 살이에요."),
                typing("Traduire : J'ai quinze ans.", "저는 열다섯 살이에요", "열다섯 살이에요 = j'ai quinze ans."),
            ]),
        ],
    },
    {
        "id": "l_kr_debutant_phrases_questions",
        "title": "Phrases simples et questions",
        "course": "Debutant/Phrases_Simples_et_Questions.txt",
        "subtopics": [
            sub("affirmatif", "Phrases affirmatives", [
                mcq("Quelle phrase signifie « Je mange du riz » ?", ["저는 밥을 먹어요.", "밥은 저를 먹어요.", "먹어요 밥을 저는."], 0, "Ordre coréen : sujet + objet + verbe."),
                cloze("Je vais à l'école. = 저는 학교에 ___.", "가요", "가요 = je vais.", "Je vais à l'école. = 저는 학교에 가요."),
                cloze("Le chat est mignon. = 고양이가 ___.", "귀여워요", "귀여워요 = c'est mignon.", "Le chat est mignon. = 고양이가 귀여워요."),
                typing("Traduire : Je suis étudiant.", "저는 학생이에요", "저는 학생이에요 = je suis étudiant."),
            ]),
            sub("negation", "Négation", [
                mcq("Je ne mange pas. = ___", ["먹지 않아요.", "먹어요 않아요.", "안 먹어요 없어요."], 0, "Négation avec -지 않아요."),
                cloze("Je n'ai pas de temps. = 시간이 ___.", "없어요", "없어요 = il n'y a pas.", "Je n'ai pas de temps. = 시간이 없어요."),
                cloze("Ce n'est pas un livre. = 책이 ___.", "아니에요", "아니에요 = ce n'est pas.", "Ce n'est pas un livre. = 책이 아니에요."),
                typing("Traduire : Je ne comprends pas.", "이해하지 못해요", "이해하지 못해요 = je ne comprends pas."),
            ]),
            sub("questions", "Questions", [
                mcq("Comment demander « Où vas-tu ? »", ["어디에 가요?", "뭐 해요?", "누구예요?"], 0, "어디 = où."),
                cloze("Que fais-tu ? = ___ 해요?", "뭐", "뭐 = quoi / que.", "Que fais-tu ? = 뭐 해요?"),
                cloze("Quand viens-tu ? = ___ 와요?", "언제", "언제 = quand.", "Quand viens-tu ? = 언제 와요?"),
                typing("Traduire : Qui es-tu ?", "누구예요?", "누구 = qui."),
            ]),
        ],
    },
    {
        "id": "l_kr_debutant_particules_politesse",
        "title": "Particules et politesse",
        "course": "Debutant/Particules_et_Politesse.txt",
        "subtopics": [
            sub("particules", "Particules de base", [
                mcq("Quelle particule marque le sujet ?", ["이/가", "을/를", "에/에서"], 0, "이/가 marque le sujet."),
                cloze("Je mange une pomme. = 저는 사과___ 먹어요.", "를", "사과를 = la pomme (objet).", "Je mange une pomme. = 저는 사과를 먹어요."),
                cloze("Je vais à la maison. = 집___ 가요.", "에", "에 marque la direction ou le lieu.", "Je vais à la maison. = 집에 가요."),
                typing("Traduire : dans la chambre (lieu d'action).", "방에서", "에서 marque le lieu de l'action."),
            ]),
            sub("politesse", "Terminaisons polies", [
                mcq("Quelle terminaison est la plus polie et formelle ?", ["-습니다/-ㅂ니다", "-아요/-어요", "-어"], 0, "-습니다/-ㅂ니다 est la forme polie formelle."),
                cloze("Je mange du pain. (poli) = 빵을 ___.", "먹어요", "먹어요 = forme polie courante.", "Je mange du pain. = 빵을 먹어요."),
                cloze("Je mange du pain. (formel) = 빵을 ___.", "먹습니다", "먹습니다 = forme polie formelle.", "Je mange du pain. = 빵을 먹습니다."),
                typing("Traduire : Merci beaucoup.", "정말 감사합니다", "정말 감사합니다 = merci beaucoup."),
            ]),
            sub("formules", "Formules utiles", [
                mcq("Comment dire « excusez-moi » ?", ["실례합니다", "감사합니다", "안녕하세요"], 0, "실례합니다 = excusez-moi."),
                cloze("Je suis désolé(e). = ___.", "미안합니다", "미안합니다 = je suis désolé(e).", "Je suis désolé(e). = 미안합니다."),
                cloze("Comment allez-vous ? = ___?", "잘 지내세요", "잘 지내세요? = comment allez-vous ?", "Comment allez-vous ? = 잘 지내세요?"),
                typing("Traduire : S'il vous plaît.", "부탁합니다", "부탁합니다 = s'il vous plaît."),
            ]),
        ],
    },
]
