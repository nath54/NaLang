"""Final grammar lessons for the en -> fr course."""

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


EXTRA_LESSONS = [
    {
        "id": "l_conditionnel_passe",
        "title": "The Past Conditional",
        "title_fr": "Le conditionnel passé",
        "course": "Conjugaison/Conditionnel/Conditionnel_Passe.txt",
        "subtopics": [
            sub("formation", "Formation", [
                mcq(
                    "How is the conditionnel passé formed?",
                    [
                        "conditionnel présent of avoir/être + past participle",
                        "futur simple of avoir/être + past participle",
                        "imparfait of avoir/être + past participle",
                    ],
                    0,
                    "Conditionnel passé = conditionnel présent auxiliary + past participle.",
                ),
                cloze(
                    "J'___ fini.",
                    "aurais",
                    "Avoir in the conditionnel présent: j'aurais.",
                    "I would have finished.",
                ),
                typing(
                    "Translate: She would have left.",
                    "Elle serait partie",
                    "Partir uses être: elle serait partie.",
                ),
                mcq(
                    "Which auxiliary does « aller » use in the conditionnel passé?",
                    ["être", "avoir", "faire"],
                    0,
                    "Aller uses être in compound tenses.",
                ),
                cloze(
                    "Nous ___ arrivés plus tôt.",
                    "serions",
                    "Être in the conditionnel présent: nous serions.",
                    "We would have arrived earlier.",
                ),
            ]),
            sub("usage", "Usage", [
                mcq(
                    "What does the conditionnel passé express?",
                    [
                        "An unreal or hypothetical past action",
                        "A future plan",
                        "A habitual action",
                    ],
                    0,
                    "It describes what would have happened.",
                ),
                cloze(
                    "Si j'avais su, je ___ venu.",
                    "serais",
                    "Venir uses être: je serais venu.",
                    "If I had known, I would have come.",
                ),
                typing(
                    "Translate: I would have helped you.",
                    "Je t'aurais aidé",
                    "Avoir in the conditionnel présent: j'aurais.",
                ),
                mcq(
                    "Which sentence expresses regret?",
                    [
                        "J'aurais dû étudier.",
                        "J'étudie.",
                        "J'étudierai.",
                    ],
                    0,
                    "J'aurais dû = I should have.",
                ),
                cloze(
                    "Elle ___ pu venir.",
                    "aurait",
                    "Avoir in the conditionnel présent: elle aurait.",
                    "She could have come.",
                ),
            ]),
            sub("contrast", "Conditionnel présent vs passé", [
                mcq(
                    "Which form refers to the past?",
                    ["conditionnel passé", "conditionnel présent", "Both refer to the past"],
                    0,
                    "The conditionnel passé refers to a hypothetical past.",
                ),
                cloze(
                    "Je ___ venir demain.",
                    "pourrais",
                    "Conditionnel présent: je pourrais.",
                    "I could come tomorrow.",
                ),
                typing(
                    "Translate: I would have liked to come.",
                    "J'aurais aimé venir",
                    "Aimer in the conditionnel passé: j'aurais aimé.",
                ),
                mcq(
                    "Which sentence uses the conditionnel passé?",
                    [
                        "Ils auraient gagné.",
                        "Ils gagneraient.",
                        "Ils ont gagné.",
                    ],
                    0,
                    "Auraient gagné is the conditionnel passé.",
                ),
            ]),
        ],
        "sheet_pairs": [
            ("to have finished", "avoir fini"),
            ("to have left", "être parti"),
            ("to have arrived", "être arrivé"),
            ("to have come", "être venu"),
            ("to have helped", "avoir aidé"),
            ("to have studied", "avoir étudié"),
            ("I would have finished", "J'aurais fini"),
            ("She would have left", "Elle serait partie"),
            ("We would have arrived earlier", "Nous serions arrivés plus tôt"),
            ("I would have come", "Je serais venu"),
            ("I would have helped you", "Je t'aurais aidé"),
            ("She could have come", "Elle aurait pu venir"),
            ("I would have liked to come", "J'aurais aimé venir"),
            ("They would have won", "Ils auraient gagné"),
            ("If I had known, I would have come", "Si j'avais su, je serais venu"),
            ("I should have studied", "J'aurais dû étudier"),
            ("I could come tomorrow", "Je pourrais venir demain"),
            ("conditionnel présent", "le conditionnel présent"),
            ("conditionnel passé", "le conditionnel passé"),
            ("hypothesis", "l'hypothèse"),
            ("regret", "le regret"),
            ("reproach", "le reproche"),
            ("past participle", "le participe passé"),
            ("auxiliary", "l'auxiliaire"),
            ("If I had known", "Si j'avais su"),
            ("I would have done it", "Je l'aurais fait"),
            ("You should have called", "Tu aurais dû appeler"),
            ("We would have preferred", "Nous aurions préféré"),
            ("They would have been happy", "Ils auraient été contents"),
            ("I would have acted differently", "J'aurais agi différemment"),
            ("If I had known, I would have acted differently", "Si j'avais su, j'aurais agi différemment"),
        ],
    },
    {
        "id": "l_participe_passe",
        "title": "The Past Participle",
        "title_fr": "Le participe passé",
        "course": "Conjugaison/Formes/Participe_Passe.txt",
        "subtopics": [
            sub("formation", "Formation", [
                mcq(
                    "What is the past participle of « parler »?",
                    ["parlé", "parli", "parlu"],
                    0,
                    "-er verbs form -é.",
                ),
                cloze(
                    "finir → ___",
                    "fini",
                    "-ir verbs form -i.",
                    "finir → fini.",
                ),
                typing(
                    "Translate: sold (past participle of vendre).",
                    "vendu",
                    "-re verbs often form -u.",
                ),
                mcq(
                    "What is the past participle of « prendre »?",
                    ["pris", "prendu", "préndé"],
                    0,
                    "Prendre → pris.",
                ),
                cloze(
                    "avoir → ___",
                    "eu",
                    "Avoir → eu.",
                    "avoir → eu.",
                ),
            ]),
            sub("agreement", "Agreement", [
                mcq(
                    "With être, the past participle agrees with...",
                    ["the subject", "the direct object", "the verb"],
                    0,
                    "With être, it agrees with the subject.",
                ),
                cloze(
                    "Elle est ___.",
                    "partie",
                    "The participle agrees with the feminine subject.",
                    "She has left.",
                ),
                typing(
                    "Translate: The letters are written.",
                    "Les lettres sont écrites",
                    "The participle agrees with the feminine plural subject.",
                ),
                mcq(
                    "With avoir, the past participle agrees with...",
                    ["the preceding direct object", "the subject", "the indirect object"],
                    0,
                    "With avoir, it agrees with a preceding direct object.",
                ),
                cloze(
                    "Les fleurs que j'ai ___.",
                    "achetées",
                    "The preceding direct object fleurs is feminine plural.",
                    "The flowers that I bought.",
                ),
            ]),
            sub("usage", "Usage", [
                mcq(
                    "Which tense uses the past participle?",
                    ["passé composé", "futur simple", "présent"],
                    0,
                    "The passé composé uses the past participle.",
                ),
                cloze(
                    "J'ai ___ le livre.",
                    "lu",
                    "Lire → lu.",
                    "I have read the book.",
                ),
                typing(
                    "Translate: The house was built in 1900.",
                    "La maison a été construite en 1900",
                    "Passive voice uses été + past participle.",
                ),
                mcq(
                    "Which sentence uses the past participle as an adjective?",
                    [
                        "La porte est fermée.",
                        "La porte ferme.",
                        "La porte fermera.",
                    ],
                    0,
                    "Fermée functions as an adjective.",
                ),
            ]),
        ],
        "sheet_pairs": [
            ("to speak", "parlé"),
            ("to finish", "fini"),
            ("to sell", "vendu"),
            ("to take", "pris"),
            ("to have", "eu"),
            ("to be", "été"),
            ("to do", "fait"),
            ("to see", "vu"),
            ("to read", "lu"),
            ("to write", "écrit"),
            ("to open", "ouvert"),
            ("to close", "fermé"),
            ("to come", "venu"),
            ("to leave", "parti"),
            ("to be born", "né"),
            ("to die", "mort"),
            ("She has left", "Elle est partie"),
            ("The letters are written", "Les lettres sont écrites"),
            ("The flowers that I bought", "Les fleurs que j'ai achetées"),
            ("I have read the book", "J'ai lu le livre"),
            ("The house was built in 1900", "La maison a été construite en 1900"),
            ("The door is closed", "La porte est fermée"),
            ("past participle", "le participe passé"),
            ("agreement", "l'accord"),
            ("subject", "le sujet"),
            ("direct object", "le complément d'objet direct"),
            ("compound tense", "un temps composé"),
            ("passive voice", "la voix passive"),
            ("adjective", "un adjectif"),
            ("preceding direct object", "le complément d'objet direct antéposé"),
            ("The book that I read", "Le livre que j'ai lu"),
            ("The letters that I wrote", "Les lettres que j'ai écrites"),
            ("She has arrived", "Elle est arrivée"),
            ("They have left", "Ils sont partis"),
            ("We have finished", "Nous avons fini"),
            ("He has opened the window", "Il a ouvert la fenêtre"),
            ("The window is open", "La fenêtre est ouverte"),
            ("The cake was eaten", "Le gâteau a été mangé"),
            ("I was surprised", "J'ai été surpris"),
            ("The letter that I wrote", "La lettre que j'ai écrite"),
            ("The books that I read", "Les livres que j'ai lus"),
            ("She washed herself", "Elle s'est lavée"),
            ("They got up", "Ils se sont levés"),
            ("The letters that I wrote have already been sent", "Les lettres que j'ai écrites sont déjà parties"),
        ],
    },
]
