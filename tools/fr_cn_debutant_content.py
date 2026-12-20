"""Authored beginner unit for the fr -> zh course."""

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
        "Pinyin et tons, salutations, pronoms et verbes essentiels, nombres, "
        "phrases simples, particules et classificateurs."
    ),
}

BEGINNER_LESSONS = [
    {
        "id": "l_cn_debutant_pinyin",
        "title": "Pinyin et tons",
        "course": "Debutant/Pinyin_et_Tons.txt",
        "subtopics": [
            sub("tons", "Les tons", [
                mcq("Combien de tons compte le mandarin ?", ["4", "3", "5"], 0, "Le mandarin compte quatre tons principaux (plus le ton neutre)."),
                mcq("Quel ton est montant ?", ["le 2e ton", "le 1er ton", "le 4e ton"], 0, "Le 2e ton monte, comme dans má."),
                cloze("Le 1er ton est ___.", "plat", "Le 1er ton est haut et plat.", "Le 1er ton est plat."),
                typing("Écrire le pinyin du 3e ton pour « bon » (hǎo).", "hǎo", "Le 3e ton est descendant puis montant."),
            ]),
            sub("initiales", "Initiales et finales", [
                mcq("Comment écrit-on le son « zh » dans « Chine » ?", ["zhōng", "zōng", "chōng"], 0, "中国 se transcrit zhōng guó."),
                cloze("« merci » se dit ___ (pinyin).", "xièxie", "谢谢 = xièxie.", "« merci » se dit xièxie."),
                cloze("« bonjour » se dit ___ (pinyin).", "nǐ hǎo", "你好 = nǐ hǎo.", "« bonjour » se dit nǐ hǎo."),
                typing("Traduire : Chine.", "中国", "中国 = zhōng guó."),
            ]),
            sub("exemples", "Mots d'exemple", [
                mcq("« 我 » signifie ___", ["je / moi", "tu", "il"], 0, "我 = je / moi."),
                cloze("« 你 » signifie ___.", "tu / toi", "你 = tu / toi.", "« 你 » signifie tu / toi."),
                cloze("« 水 » signifie ___.", "eau", "水 = eau.", "« 水 » signifie eau."),
                typing("Traduire : feu.", "火", "火 = feu."),
            ]),
        ],
    },
    {
        "id": "l_cn_debutant_salutations",
        "title": "Salutations et se présenter",
        "course": "Debutant/Salutations_et_Se_Presenter.txt",
        "subtopics": [
            sub("salutations", "Salutations", [
                mcq("Comment dire « bonjour » ?", ["你好", "谢谢", "再见"], 0, "你好 = bonjour."),
                cloze("Merci = ___.", "谢谢", "谢谢 = merci.", "Merci = 谢谢."),
                cloze("Au revoir = ___.", "再见", "再见 = au revoir.", "Au revoir = 再见."),
                typing("Traduire : désolé.", "对不起", "对不起 = désolé."),
            ]),
            sub("presentation", "Se présenter", [
                mcq("Comment demander son nom ?", ["你叫什么名字？", "你多大？", "你去哪儿？"], 0, "你叫什么名字？ = comment tu t'appelles ?"),
                cloze("Je m'appelle Anna. = 我___安娜。", "叫", "我叫... = je m'appelle...", "Je m'appelle Anna. = 我叫安娜。"),
                cloze("Enchanté(e). = 很___认识你。", "高兴", "很高兴认识你 = enchanté(e).", "Enchanté(e). = 很高兴认识你。"),
                typing("Traduire : Je suis français(e).", "我是法国人", "我是法国人 = je suis français(e)."),
            ]),
            sub("politesse", "Politesse", [
                mcq("Comment dire « excusez-moi / s'il vous plaît » ?", ["请问", "谢谢", "再见"], 0, "请问 = excusez-moi / puis-je demander."),
                cloze("S'il vous plaît = ___.", "请", "请 = s'il vous plaît.", "S'il vous plaît = 请."),
                cloze("De rien = ___.", "不客气", "不客气 = de rien.", "De rien = 不客气."),
                typing("Traduire : Comment vas-tu ?", "你好吗？", "你好吗？ = comment vas-tu ?"),
            ]),
        ],
    },
    {
        "id": "l_cn_debutant_pronoms_verbes",
        "title": "Pronoms et verbes essentiels",
        "course": "Debutant/Pronoms_et_Verbes_Essentiels.txt",
        "subtopics": [
            sub("pronoms", "Pronoms personnels", [
                mcq("Quel pronom signifie « nous » ?", ["我们", "你们", "他们"], 0, "我们 = nous."),
                cloze("« je / moi » = ___.", "我", "我 = je / moi.", "« je / moi » = 我."),
                cloze("« tu / toi » = ___.", "你", "你 = tu / toi.", "« tu / toi » = 你."),
                typing("Traduire : ils / eux.", "他们", "他们 = ils / eux."),
            ]),
            sub("verbes", "Verbes essentiels", [
                mcq("« 吃 » signifie ___", ["manger", "boire", "aller"], 0, "吃 = manger."),
                cloze("Je bois de l'eau. = 我___水。", "喝", "喝 = boire.", "Je bois de l'eau. = 我喝水。"),
                cloze("Je vais à l'école. = 我___学校。", "去", "去 = aller.", "Je vais à l'école. = 我去学校。"),
                typing("Traduire : aimer.", "喜欢", "喜欢 = aimer."),
            ]),
            sub("etre_avoir", "Être et avoir", [
                mcq("Je suis étudiant. = 我___学生。", ["是", "有", "在"], 0, "是 = être."),
                cloze("J'ai un livre. = 我___一本书。", "有", "有 = avoir.", "J'ai un livre. = 我有一本书。"),
                cloze("Il est à la maison. = 他___家。", "在", "在 = être à / se trouver.", "Il est à la maison. = 他在家。"),
                typing("Traduire : Je m'appelle Anna.", "我叫安娜", "我叫... = je m'appelle..."),
            ]),
        ],
    },
    {
        "id": "l_cn_debutant_nombres",
        "title": "Nombres et âge",
        "course": "Debutant/Nombres_et_Age.txt",
        "subtopics": [
            sub("0_10", "De 0 à 10", [
                mcq("3 en chinois = ___", ["三", "四", "二"], 0, "三 = trois."),
                cloze("5 = ___.", "五", "五 = cinq.", "5 = 五."),
                cloze("10 = ___.", "十", "十 = dix.", "10 = 十."),
                typing("Traduire : sept.", "七", "七 = sept."),
            ]),
            sub("11_100", "De 11 à 100", [
                mcq("11 en chinois = ___", ["十一", "十二", "二十"], 0, "十一 = dix + un = onze."),
                cloze("20 = ___.", "二十", "二十 = deux dizaines = vingt.", "20 = 二十."),
                cloze("100 = ___.", "一百", "一百 = un cent.", "100 = 一百."),
                typing("Traduire : trente-cinq.", "三十五", "三十五 = trente-cinq."),
            ]),
            sub("age", "L'âge", [
                mcq("Quel âge as-tu ? = ___?", ["你多大", "你叫什么", "你去哪儿"], 0, "你多大？ = quel âge as-tu ?"),
                cloze("J'ai vingt ans. = 我___二十岁。", "今年", "我今年二十岁 = j'ai vingt ans.", "J'ai vingt ans. = 我今年二十岁。"),
                cloze("Mon frère a huit ans. = 我哥哥___八岁。", "今年", "今年 = cette année.", "Mon frère a huit ans. = 我哥哥今年八岁。"),
                typing("Traduire : J'ai quinze ans.", "我今年十五岁", "我今年十五岁 = j'ai quinze ans."),
            ]),
        ],
    },
    {
        "id": "l_cn_debutant_phrases_questions",
        "title": "Phrases simples et questions",
        "course": "Debutant/Phrases_Simples_et_Questions.txt",
        "subtopics": [
            sub("affirmatif", "Phrases affirmatives", [
                mcq("Quelle phrase signifie « Je mange une pomme » ?", ["我吃苹果。", "苹果吃我。", "吃我苹果。"], 0, "Ordre chinois : sujet + verbe + objet."),
                cloze("Je vais à l'école. = 我___学校。", "去", "去 = aller.", "Je vais à l'école. = 我去学校。"),
                cloze("Il lit un livre. = 他___书。", "看", "看书 = lire un livre.", "Il lit un livre. = 他看书。"),
                typing("Traduire : J'aime le café.", "我喜欢咖啡", "我喜欢咖啡 = j'aime le café."),
            ]),
            sub("negation", "Négation", [
                mcq("Je ne mange pas. = ___", ["我不吃。", "不我吃。", "我吃没。"], 0, "Négation avec 不 devant le verbe."),
                cloze("Je n'ai pas de temps. = 我___时间。", "没有", "没有 = ne pas avoir.", "Je n'ai pas de temps. = 我没有时间。"),
                cloze("Il ne vient pas aujourd'hui. = 他今天___来。", "不", "不 = ne... pas.", "Il ne vient pas aujourd'hui. = 他今天不来。"),
                typing("Traduire : Je ne comprends pas.", "我不明白", "我不明白 = je ne comprends pas."),
            ]),
            sub("questions", "Questions", [
                mcq("Comment demander « Où vas-tu ? »", ["你去哪儿？", "你叫什么？", "你喜欢什么？"], 0, "哪儿 = où."),
                cloze("Que fais-tu ? = 你___什么？", "做", "做什么 = faire quoi.", "Que fais-tu ? = 你做什么？"),
                cloze("Quand viens-tu ? = 你___来？", "什么时候", "什么时候 = quand.", "Quand viens-tu ? = 你什么时候来？"),
                typing("Traduire : Qui es-tu ?", "你是谁？", "谁 = qui."),
            ]),
        ],
    },
    {
        "id": "l_cn_debutant_particules_classificateurs",
        "title": "Particules et classificateurs",
        "course": "Debutant/Particules_et_Classificateurs.txt",
        "subtopics": [
            sub("particules", "Particules de base", [
                mcq("Quelle particule marque la possession ?", ["的", "了", "吗"], 0, "的 marque la possession : 我的书."),
                cloze("Tu aimes le café ? = 你喜欢咖啡___？", "吗", "吗 transforme en question fermée.", "Tu aimes le café ? = 你喜欢咖啡吗？"),
                cloze("Action terminée : 我吃___饭。", "了", "了 marque l'action terminée.", "J'ai mangé. = 我吃了饭。"),
                typing("Traduire : mon livre.", "我的书", "我的书 = mon livre."),
            ]),
            sub("classificateurs", "Classificateurs", [
                mcq("Quel est le classificateur général ?", ["个", "本", "只"], 0, "个 est le classificateur général."),
                cloze("Un personne = 一___人。", "个", "一个人 = une personne.", "Une personne = 一个人."),
                cloze("Deux livres = 两___书。", "本", "本书 = classificateur des livres.", "Deux livres = 两本书."),
                typing("Traduire : trois chats.", "三只猫", "只 = classificateur pour les petits animaux."),
            ]),
            sub("combinaisons", "Combinaisons utiles", [
                mcq("Quelle phrase signifie « J'ai deux grands frères » ?", ["我有两个哥哥。", "我有两本哥哥。", "我两只哥哥有。"], 0, "个 s'utilise pour les personnes."),
                cloze("Une personne = 一___人。", "个", "一个人 = une personne.", "Une personne = 一个人."),
                cloze("Deux livres = 两___书。", "本", "两本书 = deux livres.", "Deux livres = 两本书."),
                typing("Traduire : mon professeur.", "我的老师", "我的老师 = mon professeur."),
            ]),
        ],
    },
]
