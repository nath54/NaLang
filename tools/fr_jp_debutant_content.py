"""Authored beginner unit for the fr -> ja course."""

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
        "Hiragana et sons de base, salutations, pronoms et verbes essentiels, "
        "nombres, phrases simples, particules et politesse."
    ),
}

BEGINNER_LESSONS = [
    {
        "id": "l_jp_debutant_hiragana",
        "title": "Hiragana et sons de base",
        "course": "Debutant/Hiragana_et_Sons_de_Base.txt",
        "subtopics": [
            sub("voyelles", "Voyelles de base", [
                mcq("Combien de voyelles de base compte le japonais ?", ["5", "4", "6"], 0, "Les cinq voyelles sont a, i, u, e, o."),
                cloze("Le son « a » s'écrit ___ en hiragana.", "あ", "あ = a.", "Le son « a » s'écrit あ."),
                cloze("Le son « i » s'écrit ___ en hiragana.", "い", "い = i.", "Le son « i » s'écrit い."),
                typing("Écrire « e » en hiragana.", "え", "え = e."),
            ]),
            sub("consonnes", "Quelques consonnes", [
                mcq("Comment s'écrit « ka » en hiragana ?", ["か", "き", "こ"], 0, "か = ka."),
                cloze("« ku » s'écrit ___.", "く", "く = ku.", "« ku » s'écrit く."),
                cloze("« shi » s'écrit ___.", "し", "し = shi.", "« shi » s'écrit し."),
                typing("Écrire « su » en hiragana.", "す", "す = su."),
            ]),
            sub("mots", "Mots d'exemple", [
                mcq("« ありがとう » signifie ___", ["merci", "bonjour", "au revoir"], 0, "ありがとう = merci."),
                cloze("« école » se dit ___ en japonais.", "がっこう", "がっこう = école.", "« école » se dit がっこう."),
                cloze("« こんにちは » signifie ___.", "bonjour", "こんにちは = bonjour.", "« こんにちは » signifie bonjour."),
                typing("Traduire : télévision (katakana).", "テレビ", "テレビ = télévision."),
            ]),
        ],
    },
    {
        "id": "l_jp_debutant_salutations",
        "title": "Salutations et se présenter",
        "course": "Debutant/Salutations_et_Se_Presenter.txt",
        "subtopics": [
            sub("salutations", "Salutations", [
                mcq("Comment dire « bonjour » ?", ["こんにちは", "ありがとう", "さようなら"], 0, "こんにちは = bonjour."),
                cloze("Merci = ___.", "ありがとう", "ありがとう = merci.", "Merci = ありがとう."),
                cloze("Au revoir = ___.", "さようなら", "さようなら = au revoir.", "Au revoir = さようなら."),
                typing("Traduire : bonsoir.", "こんばんは", "こんばんは = bonsoir."),
            ]),
            sub("presentation", "Se présenter", [
                mcq("Comment demander son nom (poli) ?", ["お名前は何ですか？", "お元気ですか？", "どこへ行きますか？"], 0, "お名前は何ですか？ = comment vous appelez-vous ?"),
                cloze("Je m'appelle Anna. = 私はアンナ___。", "です", "です = forme polie de être.", "Je m'appelle Anna. = 私はアンナです。"),
                cloze("Enchanté(e). = ___はじめまして。", "初めまして", "はじめまして = enchanté(e).", "Enchanté(e). = はじめまして。"),
                typing("Traduire : Je suis français(e).", "私はフランス人です", "私はフランス人です = je suis français(e)."),
            ]),
            sub("politesse", "Politesse", [
                mcq("Comment dire « s'il vous plaît » ?", ["お願いします", "ありがとう", "すみません"], 0, "お願いします = s'il vous plaît."),
                cloze("Excusez-moi = ___.", "すみません", "すみません = excusez-moi.", "Excusez-moi = すみません."),
                cloze("Comment allez-vous ? = お元気___？", "ですか", "お元気ですか？ = comment allez-vous ?", "Comment allez-vous ? = お元気ですか？"),
                typing("Traduire : Je vais bien.", "元気です", "元気です = je vais bien."),
            ]),
        ],
    },
    {
        "id": "l_jp_debutant_pronoms_verbes",
        "title": "Pronoms et verbes essentiels",
        "course": "Debutant/Pronoms_et_Verbes_Essentiels.txt",
        "subtopics": [
            sub("pronoms", "Pronoms personnels", [
                mcq("Quel pronom signifie « je » ?", ["私", "あなた", "彼"], 0, "私 = je."),
                cloze("« tu / vous » = ___.", "あなた", "あなた = tu / vous.", "« tu / vous » = あなた."),
                cloze("« il » = ___.", "彼", "彼 = il.", "« il » = 彼."),
                typing("Traduire : nous.", "私たち", "私たち = nous."),
            ]),
            sub("verbes_base", "Verbes essentiels", [
                mcq("« 食べます » signifie ___", ["manger", "boire", "aller"], 0, "食べます = manger (poli)."),
                cloze("Je vais à l'école. = 学校へ___。", "行きます", "行きます = aller (poli).", "Je vais à l'école. = 学校へ行きます。"),
                cloze("Je bois de l'eau. = 水を___。", "飲みます", "飲みます = boire (poli).", "Je bois de l'eau. = 水を飲みます。"),
                typing("Traduire : lire.", "読みます", "読みます = lire (poli)."),
            ]),
            sub("etre_avoir", "Être et avoir", [
                mcq("Je suis étudiant. = 私は学生___。", ["です", "があります", "を"], 0, "です = être (poli)."),
                cloze("J'ai un livre. = 本___あります。", "が", "があります = il y a / j'ai.", "J'ai un livre. = 本があります。"),
                cloze("Il est à la maison. = 彼は家___います。", "に", "にいます = être quelque part.", "Il est à la maison. = 彼は家にいます。"),
                typing("Traduire : Je m'appelle Anna.", "私はアンナです", "私はアンナです = je m'appelle Anna."),
            ]),
        ],
    },
    {
        "id": "l_jp_debutant_nombres",
        "title": "Nombres et âge",
        "course": "Debutant/Nombres_et_Age.txt",
        "subtopics": [
            sub("0_10", "De 0 à 10", [
                mcq("3 en japonais = ___", ["三", "四", "二"], 0, "三 = trois (san)."),
                cloze("5 = ___.", "五", "五 = cinq (go).", "5 = 五."),
                cloze("10 = ___.", "十", "十 = dix (juu).", "10 = 十."),
                typing("Traduire : sept.", "七", "七 = sept (nana)."),
            ]),
            sub("11_100", "De 11 à 100", [
                mcq("11 en japonais = ___", ["十一", "十二", "二十"], 0, "十一 = juuichi = onze."),
                cloze("20 = ___.", "二十", "二十 = nijuu = vingt.", "20 = 二十."),
                cloze("100 = ___.", "百", "百 = hyaku = cent.", "100 = 百."),
                typing("Traduire : trente-cinq.", "三十五", "三十五 = sanjuugo."),
            ]),
            sub("age", "L'âge", [
                mcq("Quel âge as-tu ? = ___?", ["何歳ですか", "お名前は", "どこへ"], 0, "何歳ですか？ = quel âge as-tu ?"),
                cloze("J'ai vingt ans. = 私は二十___です。", "歳", "歳 = âge / ans.", "J'ai vingt ans. = 私は二十歳です。"),
                cloze("Mon frère a huit ans. = 兄は八___です。", "歳", "八歳 = huit ans.", "Mon frère a huit ans. = 兄は八歳です。"),
                typing("Traduire : J'ai quinze ans.", "私は十五歳です", "私は十五歳です = j'ai quinze ans."),
            ]),
        ],
    },
    {
        "id": "l_jp_debutant_phrases_questions",
        "title": "Phrases simples et questions",
        "course": "Debutant/Phrases_Simples_et_Questions.txt",
        "subtopics": [
            sub("affirmatif", "Phrases affirmatives", [
                mcq("Quelle phrase signifie « Je mange une pomme » ?", ["私はリンゴを食べます。", "リンゴは私を食べます。", "食べます私はリンゴを。"], 0, "Ordre japonais : sujet + complément + verbe."),
                cloze("Je vais à l'école. = 私は学校へ___。", "行きます", "行きます = aller.", "Je vais à l'école. = 私は学校へ行きます。"),
                cloze("Il lit un livre. = 彼は本を___。", "読みます", "読みます = lire.", "Il lit un livre. = 彼は本を読みます。"),
                typing("Traduire : J'aime le café.", "私はコーヒーが好きです", "私はコーヒーが好きです = j'aime le café."),
            ]),
            sub("negation", "Négation", [
                mcq("Je ne mange pas. = ___", ["食べません。", "食べますない。", "ない食べます。"], 0, "Négation polie : -ません."),
                cloze("Je n'ai pas de temps. = 時間が___。", "ありません", "ありません = il n'y a pas.", "Je n'ai pas de temps. = 時間がありません。"),
                cloze("Il ne vient pas aujourd'hui. = 彼は今日___。", "来ません", "来ません = ne vient pas.", "Il ne vient pas aujourd'hui. = 彼は今日来ません。"),
                typing("Traduire : Je ne comprends pas.", "わかりません", "わかりません = je ne comprends pas."),
            ]),
            sub("questions", "Questions", [
                mcq("Comment demander « Où vas-tu ? »", ["どこへ行きますか？", "何をしますか？", "だれですか？"], 0, "どこ = où."),
                cloze("Que fais-tu ? = 何を___か？", "します", "何をしますか？ = que fais-tu ?", "Que fais-tu ? = 何をしますか？"),
                cloze("Quand viens-tu ? = いつ___か？", "来ます", "いつ来ますか？ = quand viens-tu ?", "Quand viens-tu ? = いつ来ますか？"),
                typing("Traduire : Qui es-tu ?", "あなたはだれですか？", "だれ = qui."),
            ]),
        ],
    },
    {
        "id": "l_jp_debutant_particules_politesse",
        "title": "Particules et politesse",
        "course": "Debutant/Particules_et_Politesse.txt",
        "subtopics": [
            sub("particules", "Particules de base", [
                mcq("Quelle particule marque le thème ?", ["は", "を", "に"], 0, "は marque le thème : 私は."),
                cloze("Je mange une pomme. = 私はリンゴ___食べます。", "を", "を marque l'objet direct.", "Je mange une pomme. = 私はリンゴを食べます。"),
                cloze("Je vais à l'école. = 学校___行きます。", "へ", "へ marque la direction.", "Je vais à l'école. = 学校へ行きます。"),
                typing("Traduire : dans la chambre (lieu d'action).", "部屋で", "で marque le lieu de l'action."),
            ]),
            sub("politesse", "Formes polies", [
                mcq("Quelle forme est polie ?", ["食べます", "食べる", "食べろ"], 0, "食べます est la forme polie."),
                cloze("Je mange du pain. (poli) = パンを___。", "食べます", "食べます = mange (poli).", "Je mange du pain. = パンを食べます。"),
                cloze("Je mange du pain. (neutre) = パンを___。", "食べる", "食べる = mange (forme neutre).", "Je mange du pain. = パンを食べる。"),
                typing("Traduire : Merci beaucoup.", "どうもありがとうございます", "どうもありがとうございます = merci beaucoup."),
            ]),
            sub("formules", "Formules utiles", [
                mcq("Comment dire « excusez-moi » ?", ["すみません", "ありがとう", "こんにちは"], 0, "すみません = excusez-moi."),
                cloze("Je suis désolé(e). = ___。", "ごめんなさい", "ごめんなさい = désolé(e).", "Je suis désolé(e). = ごめんなさい。"),
                cloze("Comment allez-vous ? = お元気___？", "ですか", "お元気ですか？ = comment allez-vous ?", "Comment allez-vous ? = お元気ですか？"),
                typing("Traduire : S'il vous plaît.", "お願いします", "お願いします = s'il vous plaît."),
            ]),
        ],
    },
]
