"""Additional en -> fr lessons for the past, future, and sentence-building units."""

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
        "id": "l_passe_compose",
        "title": "The Passé Composé",
        "title_fr": "Le passé composé",
        "course": "Conjugaison/Indicatif/Passe_Compose.txt",
        "subtopics": [
            sub("avoir", "Auxiliary avoir", [
                mcq(
                    "Which auxiliary do most French verbs use in the passé composé?",
                    ["avoir", "être", "aller"],
                    0,
                    "Most verbs use avoir.",
                ),
                cloze(
                    "J'___ mangé une pomme.",
                    "ai",
                    "The auxiliary is avoir: j'ai.",
                    "I ate an apple.",
                ),
                typing(
                    "Translate: I spoke.",
                    "J'ai parlé",
                    "parler → parlé with avoir.",
                ),
                mcq(
                    "What is the past participle of « finir »?",
                    ["fini", "finé", "finu"],
                    0,
                    "-ir verbs usually end in -i.",
                ),
                cloze(
                    "Elle ___ fini le travail.",
                    "a",
                    "Elle + avoir: elle a.",
                    "She finished the work.",
                ),
            ]),
            sub("etre", "Auxiliary être", [
                mcq(
                    "Which verb uses être in the passé composé?",
                    ["aller", "parler", "manger"],
                    0,
                    "Aller is a movement verb and uses être.",
                ),
                cloze(
                    "Je ___ allé au marché.",
                    "suis",
                    "Aller uses être: je suis allé.",
                    "I went to the market.",
                ),
                typing(
                    "Translate: she went.",
                    "Elle est allée",
                    "With être, the participle agrees with the feminine subject.",
                ),
                mcq(
                    "Which sentence is correct?",
                    ["Ils sont partis.", "Ils ont partis.", "Ils sont parti."],
                    0,
                    "Partir uses être and the participle agrees with the plural subject.",
                ),
                cloze(
                    "Nous ___ arrivés hier.",
                    "sommes",
                    "Arriver uses être: nous sommes arrivés.",
                    "We arrived yesterday.",
                ),
            ]),
            sub("negation", "Negation and agreement", [
                mcq(
                    "Where does « pas » go in the passé composé?",
                    ["After the auxiliary", "Before the auxiliary", "After the past participle"],
                    0,
                    "ne ... pas surrounds the auxiliary.",
                ),
                cloze(
                    "Je ___ pas parlé.",
                    "n'ai",
                    "Negation: je n'ai pas parlé.",
                    "I did not speak.",
                ),
                typing(
                    "Translate: she did not go.",
                    "Elle n'est pas allée",
                    "The negation surrounds the auxiliary être.",
                ),
                mcq(
                    "With avoir, the past participle normally agrees with...",
                    ["the subject", "nothing", "the object"],
                    0,
                    "With avoir, there is normally no agreement with the subject.",
                ),
                cloze(
                    "Elles ___ allées à Paris.",
                    "sont",
                    "With être, the participle agrees: elles sont allées.",
                    "They went to Paris.",
                ),
            ]),
        ],
        "sheet_pairs": [
            ("to speak (past participle)", "parlé"),
            ("to finish (past participle)", "fini"),
            ("to sell (past participle)", "vendu"),
            ("been", "été"),
            ("had", "eu"),
            ("done", "fait"),
            ("taken", "pris"),
            ("seen", "vu"),
            ("said", "dit"),
            ("written", "écrit"),
            ("opened", "ouvert"),
            ("drunk", "bu"),
            ("come", "venu"),
            ("gone", "allé"),
            ("arrived", "arrivé"),
            ("left", "parti"),
            ("born", "né"),
            ("died", "mort"),
            ("stayed", "resté"),
            ("fallen", "tombé"),
            ("yesterday", "hier"),
            ("last night", "hier soir"),
            ("last week", "la semaine dernière"),
            ("last year", "l'année dernière"),
            ("already", "déjà"),
            ("never", "jamais"),
            ("recently", "récemment"),
        ],
    },
    {
        "id": "l_imparfait",
        "title": "The Imparfait",
        "title_fr": "L'imparfait",
        "course": "Conjugaison/Indicatif/Imparfait.txt",
        "subtopics": [
            sub("formation", "Formation", [
                mcq(
                    "To form the imparfait, which present-tense form do you use as the stem?",
                    ["nous", "je", "ils"],
                    0,
                    "Use the nous form minus -ons.",
                ),
                cloze(
                    "Je ___ (parler) tous les jours.",
                    "parlais",
                    "parler → nous parlons → parl- + -ais.",
                    "I spoke every day.",
                ),
                typing(
                    "Translate: we were finishing.",
                    "Nous finissions",
                    "finir → nous finissons → finiss- + -ions.",
                ),
                mcq(
                    "What is the imparfait stem of « être »?",
                    ["ét-", "êt-", "ser-"],
                    0,
                    "Être has an irregular stem ét-.",
                ),
                cloze(
                    "Il ___ (être) malade.",
                    "était",
                    "être → ét- + -ait.",
                    "He was sick.",
                ),
            ]),
            sub("usage", "Uses", [
                mcq(
                    "Which sentence describes a habit in the past?",
                    [
                        "Je jouais au football chaque samedi.",
                        "J'ai joué au football hier.",
                        "Je vais jouer au football.",
                    ],
                    0,
                    "The imparfait describes repeated or habitual actions.",
                ),
                cloze(
                    "Quand j'étais petit, je ___ (jouer) dehors.",
                    "jouais",
                    "The imparfait sets the scene.",
                    "When I was little, I played outside.",
                ),
                typing(
                    "Translate: the weather was nice.",
                    "Il faisait beau",
                    "Faire in the imparfait: il faisait.",
                ),
                mcq(
                    "Which sentence describes the background of a story?",
                    [
                        "Il pleuvait quand elle est arrivée.",
                        "Elle est arrivée hier.",
                        "Elle arrivera demain.",
                    ],
                    0,
                    "The imparfait describes the background; the passé composé marks the event.",
                ),
            ]),
            sub("contrast", "Imparfait vs passé composé", [
                mcq(
                    "Which tense is used for a completed action?",
                    ["passé composé", "imparfait", "futur simple"],
                    0,
                    "The passé composé presents a completed event.",
                ),
                cloze(
                    "Je ___ (lire) quand il est entré.",
                    "lisais",
                    "The ongoing action is in the imparfait.",
                    "I was reading when he came in.",
                ),
                typing(
                    "Translate: I read every evening.",
                    "Je lisais tous les soirs",
                    "A repeated action uses the imparfait.",
                ),
                mcq(
                    "Which sentence is correct?",
                    ["Je ne parlais pas.", "Je n'ai pas parlais.", "Je ne pas parlais."],
                    0,
                    "Negation surrounds the conjugated verb: je ne parlais pas.",
                ),
            ]),
        ],
        "sheet_pairs": [
            ("I was", "j'étais"),
            ("you were (informal)", "tu étais"),
            ("he was", "il était"),
            ("we were", "nous étions"),
            ("you were (formal/plural)", "vous étiez"),
            ("they were", "ils étaient"),
            ("the weather was nice", "il faisait beau"),
            ("when I was little", "quand j'étais petit"),
            ("I played", "je jouais"),
            ("she read", "elle lisait"),
            ("we lived", "nous habitions"),
            ("every evening", "tous les soirs"),
            ("every summer", "chaque été"),
            ("often", "souvent"),
            ("usually", "d'habitude"),
            ("I was reading", "je lisais"),
            ("he arrived", "il est arrivé"),
            ("I did not speak", "je ne parlais pas"),
            ("we were not ready", "nous n'étions pas prêts"),
            ("it was raining", "il pleuvait"),
        ],
    },
    {
        "id": "l_futur_proche",
        "title": "The Futur Proche",
        "title_fr": "Le futur proche",
        "course": "Conjugaison/Indicatif/Futur_Proche.txt",
        "subtopics": [
            sub("formation", "aller + infinitive", [
                mcq(
                    "Which verb is used as the auxiliary in the futur proche?",
                    ["aller", "avoir", "être"],
                    0,
                    "Futur proche = aller + infinitive.",
                ),
                cloze(
                    "Je ___ partir demain.",
                    "vais",
                    "aller: je vais.",
                    "I am going to leave tomorrow.",
                ),
                typing(
                    "Translate: we are going to eat.",
                    "Nous allons manger",
                    "aller + infinitive.",
                ),
                mcq(
                    "Which sentence is in the futur proche?",
                    ["Je vais parler.", "Je parlerai.", "J'ai parlé."],
                    0,
                    "aller + infinitive is the futur proche.",
                ),
                cloze(
                    "Ils ___ arriver bientôt.",
                    "vont",
                    "aller: ils vont.",
                    "They are going to arrive soon.",
                ),
            ]),
            sub("negation", "Negation and questions", [
                mcq(
                    "Where does « pas » go in the futur proche?",
                    ["After the conjugated form of aller", "After the infinitive", "Before aller"],
                    0,
                    "ne ... pas surrounds the conjugated verb aller.",
                ),
                cloze(
                    "Je ___ pas venir.",
                    "ne vais",
                    "Negation: je ne vais pas venir.",
                    "I am not going to come.",
                ),
                typing(
                    "Translate: she is not going to work.",
                    "Elle ne va pas travailler",
                    "Negation surrounds aller.",
                ),
                mcq(
                    "Which is a correct question in the futur proche?",
                    ["Vas-tu venir ?", "Tu vas venir ?", "Les deux"],
                    2,
                    "Both intonation and inversion are possible.",
                ),
            ]),
            sub("time", "Time expressions", [
                mcq(
                    "Which expression suggests the near future?",
                    ["demain", "hier", "la semaine dernière"],
                    0,
                    "Demain = tomorrow.",
                ),
                cloze(
                    "Nous allons partir ___ soir.",
                    "ce",
                    "ce soir = this evening.",
                    "We are going to leave this evening.",
                ),
                typing(
                    "Translate: I am going to call you next week.",
                    "Je vais t'appeler la semaine prochaine",
                    "Futur proche with a time expression.",
                ),
                mcq(
                    "Which sentence refers to the near future?",
                    ["Je vais téléphoner.", "J'ai téléphoné.", "Je téléphonais."],
                    0,
                    "aller + infinitive expresses the near future.",
                ),
            ]),
        ],
        "sheet_pairs": [
            ("I am going to speak", "Je vais parler"),
            ("you are going to finish", "tu vas finir"),
            ("he is going to sell", "il va vendre"),
            ("we are going to leave", "nous allons partir"),
            ("they are going to arrive", "ils vont arriver"),
            ("I am not going to come", "Je ne vais pas venir"),
            ("she is not going to work", "Elle ne va pas travailler"),
            ("tomorrow", "demain"),
            ("this evening", "ce soir"),
            ("this week", "cette semaine"),
            ("next week", "la semaine prochaine"),
            ("next month", "le mois prochain"),
            ("soon", "bientôt"),
            ("right away", "tout de suite"),
            ("Are you going to come?", "Tu vas venir ?"),
            ("I am going to call you", "Je vais t'appeler"),
        ],
    },
    {
        "id": "l_futur_simple",
        "title": "The Futur Simple",
        "title_fr": "Le futur simple",
        "course": "Conjugaison/Indicatif/Futur_Simple.txt",
        "subtopics": [
            sub("formation", "Regular formation", [
                mcq(
                    "What is the futur simple ending for « je »?",
                    ["-ai", "-ais", "-a"],
                    0,
                    "Je + infinitive + -ai.",
                ),
                cloze(
                    "Je ___ (parler) demain.",
                    "parlerai",
                    "parler + -ai.",
                    "I will speak tomorrow.",
                ),
                typing(
                    "Translate: they will finish.",
                    "Ils finiront",
                    "finir + -ont.",
                ),
                mcq(
                    "For -re verbs, what happens to the final -e before adding endings?",
                    ["It is dropped", "It is doubled", "It becomes -é"],
                    0,
                    "Vendre → vendr-.",
                ),
                cloze(
                    "Elle ___ (vendre) sa voiture.",
                    "vendra",
                    "vendre → vendr- + -a.",
                    "She will sell her car.",
                ),
            ]),
            sub("irregular", "Irregular stems", [
                mcq(
                    "What is the futur simple stem of « être »?",
                    ["ser-", "ét-", "s-"],
                    0,
                    "Être → ser-.",
                ),
                cloze(
                    "Nous ___ (être) en retard.",
                    "serons",
                    "être → ser- + -ons.",
                    "We will be late.",
                ),
                typing(
                    "Translate: I will have.",
                    "J'aurai",
                    "avoir → aur- + -ai.",
                ),
                mcq(
                    "What is the futur simple stem of « aller »?",
                    ["ir-", "all-", "va-"],
                    0,
                    "Aller → ir-.",
                ),
                cloze(
                    "Ils ___ (aller) à Paris.",
                    "iront",
                    "aller → ir- + -ont.",
                    "They will go to Paris.",
                ),
            ]),
            sub("usage", "Use and negation", [
                mcq(
                    "Which tense is more formal and often used for distant future?",
                    ["futur simple", "futur proche", "imparfait"],
                    0,
                    "The futur simple is often used for more distant or formal future events.",
                ),
                cloze(
                    "Je ___ pas oublier.",
                    "n'oublierai",
                    "Negation: je n'oublierai pas.",
                    "I will not forget.",
                ),
                typing(
                    "Translate: she will not come.",
                    "Elle ne viendra pas",
                    "venir → viendr- + -a.",
                ),
                mcq(
                    "Which sentence is in the futur simple?",
                    ["Je parlerai.", "Je vais parler.", "J'ai parlé."],
                    0,
                    "The futur simple uses the infinitive stem + future endings.",
                ),
            ]),
        ],
        "sheet_pairs": [
            ("I will speak", "Je parlerai"),
            ("you will finish", "tu finiras"),
            ("he will sell", "il vendra"),
            ("we will go", "nous irons"),
            ("they will have", "ils auront"),
            ("I will be", "Je serai"),
            ("she will come", "Elle viendra"),
            ("I will not forget", "Je n'oublierai pas"),
            ("she will not come", "Elle ne viendra pas"),
            ("I will be able to", "Je pourrai"),
            ("I will want", "Je voudrai"),
            ("I will have to", "Je devrai"),
            ("I will see", "Je verrai"),
            ("I will know", "Je saurai"),
            ("it will rain", "il pleuvra"),
            ("I will call you", "Je t'appellerai"),
        ],
    },
    {
        "id": "l_negation_questions",
        "title": "Negation, Questions, and Word Order",
        "title_fr": "La négation, les questions et l'ordre des mots",
        "course": "Grammaire/Phrases/Negation_Questions_Word_Order.txt",
        "subtopics": [
            sub("negation", "Negation", [
                mcq(
                    "Which is the basic negative pattern?",
                    ["ne ... pas", "pas ... ne", "ne ... jamais ... pas"],
                    0,
                    "Basic negation is ne ... pas.",
                ),
                cloze(
                    "Je ___ comprends pas.",
                    "ne",
                    "ne ... pas surrounds the verb.",
                    "I do not understand.",
                ),
                typing(
                    "Translate: she never eats meat.",
                    "Elle ne mange jamais de viande",
                    "jamais replaces pas in negative expressions.",
                ),
                mcq(
                    "Which sentence means « I no longer work here »?",
                    [
                        "Je ne travaille plus ici.",
                        "Je ne travaille jamais ici.",
                        "Je ne travaille pas ici.",
                    ],
                    0,
                    "ne ... plus = no longer.",
                ),
                cloze(
                    "Il n'y a ___ dans la salle.",
                    "personne",
                    "ne ... personne = nobody.",
                    "There is nobody in the room.",
                ),
            ]),
            sub("questions", "Questions", [
                mcq(
                    "Which is an informal way to ask a question?",
                    ["Intonation", "Inversion", "Est-ce que"],
                    0,
                    "Rising intonation is common in informal speech.",
                ),
                cloze(
                    "___-tu français ?",
                    "Parles",
                    "Inversion: Parles-tu français ?",
                    "Do you speak French?",
                ),
                typing(
                    "Translate: where do you live? (informal)",
                    ["Où habites-tu ?", "Où est-ce que tu habites ?"],
                    "Both inversion and est-ce que are correct.",
                ),
                mcq(
                    "Which question word means « why »?",
                    ["pourquoi", "quand", "comment"],
                    0,
                    "pourquoi = why.",
                ),
                cloze(
                    "___ est-ce que tu arrives ?",
                    "Quand",
                    "Quand = when.",
                    "When are you arriving?",
                ),
            ]),
            sub("order", "Word order", [
                mcq(
                    "Where do object pronouns normally go?",
                    ["Before the conjugated verb", "After the past participle", "At the end of the sentence"],
                    0,
                    "Object pronouns go before the conjugated verb.",
                ),
                cloze(
                    "Je ___ vois.",
                    "le",
                    "le = him/it; it goes before the verb.",
                    "I see him/it.",
                ),
                typing(
                    "Translate: I do not see her.",
                    "Je ne la vois pas",
                    "The object pronoun stays before the verb inside the negation.",
                ),
                mcq(
                    "Which sentence is correct?",
                    ["Il me le donne.", "Il donne me le.", "Il le me donne."],
                    0,
                    "The order is me/te/nous/vous + le/la/les + lui/leur.",
                ),
            ]),
        ],
        "sheet_pairs": [
            ("I do not understand", "Je ne comprends pas"),
            ("she never eats meat", "Elle ne mange jamais de viande"),
            ("I no longer work here", "Je ne travaille plus ici"),
            ("nobody", "personne"),
            ("nothing", "rien"),
            ("no / not any", "aucun(e)"),
            ("why", "pourquoi"),
            ("when", "quand"),
            ("where", "où"),
            ("how", "comment"),
            ("who", "qui"),
            ("what", "que / quoi"),
            ("how much / how many", "combien"),
            ("Do you speak French?", "Parles-tu français ?"),
            ("Where do you live?", "Où habites-tu ?"),
            ("I see him", "Je le vois"),
            ("I do not see her", "Je ne la vois pas"),
            ("I often work here", "Je travaille souvent ici"),
            ("he always arrives late", "Il arrive toujours en retard"),
            ("we are already eating", "Nous mangeons déjà"),
        ],
    },
    {
        "id": "l_prepositions_conjonctions",
        "title": "Prepositions and Conjunctions",
        "title_fr": "Les prépositions et les conjonctions",
        "course": "Grammaire/Phrases/Prepositions_Conjunctions.txt",
        "subtopics": [
            sub("place", "Prepositions of place", [
                mcq(
                    "Which preposition is used before a feminine country?",
                    ["en", "à", "au"],
                    0,
                    "en France, en Italie.",
                ),
                cloze(
                    "Je vais ___ Paris.",
                    "à",
                    "à + city.",
                    "I am going to Paris.",
                ),
                typing(
                    "Translate: I am going to the cinema.",
                    "Je vais au cinéma",
                    "à + le = au.",
                ),
                mcq(
                    "Which form means « from the United States »?",
                    ["des États-Unis", "du États-Unis", "de les États-Unis"],
                    0,
                    "de + les = des.",
                ),
                cloze(
                    "Elle vient ___ Canada.",
                    "du",
                    "de + le = du.",
                    "She comes from Canada.",
                ),
            ]),
            sub("other", "Other common prepositions", [
                mcq(
                    "What does « chez » mean?",
                    ["at someone's place", "with", "without"],
                    0,
                    "chez = at the home/place of.",
                ),
                cloze(
                    "Il est ___ lui.",
                    "chez",
                    "chez lui = at his place.",
                    "He is at his place.",
                ),
                typing(
                    "Translate: with my friend.",
                    "avec mon ami",
                    "avec = with.",
                ),
                mcq(
                    "Which preposition means « without »?",
                    ["sans", "sous", "sur"],
                    0,
                    "sans = without.",
                ),
                cloze(
                    "Nous partons ___ train.",
                    "en",
                    "en train = by train.",
                    "We are leaving by train.",
                ),
            ]),
            sub("conjunctions", "Conjunctions", [
                mcq(
                    "Which conjunction means « but »?",
                    ["mais", "et", "ou"],
                    0,
                    "mais = but.",
                ),
                cloze(
                    "Il est fatigué ___ il continue.",
                    "mais",
                    "mais contrasts two ideas.",
                    "He is tired but he continues.",
                ),
                typing(
                    "Translate: I am leaving because it is raining.",
                    "Je pars parce qu'il pleut",
                    "parce que = because.",
                ),
                mcq(
                    "Which conjunction means « because »?",
                    ["parce que", "pourquoi", "quand"],
                    0,
                    "parce que = because.",
                ),
                cloze(
                    "Elle est intelligente ___ paresseuse.",
                    "mais",
                    "mais = but.",
                    "She is intelligent but lazy.",
                ),
            ]),
        ],
        "sheet_pairs": [
            ("in France", "en France"),
            ("to Paris", "à Paris"),
            ("to the cinema", "au cinéma"),
            ("from Canada", "du Canada"),
            ("from the United States", "des États-Unis"),
            ("at his place", "chez lui"),
            ("with my friend", "avec mon ami"),
            ("without", "sans"),
            ("by train", "en train"),
            ("by car", "en voiture"),
            ("on foot", "à pied"),
            ("but", "mais"),
            ("because", "parce que"),
            ("and", "et"),
            ("or", "ou"),
            ("so / therefore", "donc"),
            ("when", "quand"),
            ("if", "si"),
            ("under", "sous"),
            ("on", "sur"),
            ("between", "entre"),
            ("before", "avant"),
            ("after", "après"),
            ("since / for", "depuis"),
            ("during / for", "pendant"),
            ("for example", "par exemple"),
        ],
    },
]
