"""Additional en -> fr lessons for advanced tenses, moods, quantities, and idioms."""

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
        "id": "l_passe_recent",
        "title": "The Passé Récent",
        "title_fr": "Le passé récent",
        "course": "Conjugaison/Indicatif/Passe_Recent.txt",
        "subtopics": [
            sub("formation", "Formation", [
                mcq(
                    "Which verb is used in the passé récent?",
                    ["venir", "aller", "avoir"],
                    0,
                    "Passé récent = venir + de + infinitive.",
                ),
                cloze(
                    "Je ___ de partir.",
                    "viens",
                    "venir in the present: je viens.",
                    "I have just left.",
                ),
                typing(
                    "Translate: I have just arrived.",
                    "Je viens d'arriver",
                    "Before a vowel, de becomes d'.",
                ),
                mcq(
                    "Before a vowel, what happens to « de »?",
                    ["It becomes d'", "It becomes du", "It disappears"],
                    0,
                    "de + vowel = d'.",
                ),
                cloze(
                    "Il ___ d'arriver.",
                    "vient",
                    "venir: il vient.",
                    "He has just arrived.",
                ),
            ]),
            sub("negation", "Negation", [
                mcq(
                    "Where does « pas » go in the passé récent?",
                    ["After the conjugated form of venir", "After the infinitive", "Before venir"],
                    0,
                    "ne ... pas surrounds venir.",
                ),
                cloze(
                    "Je ___ pas de partir.",
                    "ne viens",
                    "Negation: je ne viens pas de partir.",
                    "I have not just left.",
                ),
                typing(
                    "Translate: she has not just arrived.",
                    "Elle ne vient pas d'arriver",
                    "Negation surrounds venir.",
                ),
                mcq(
                    "Which sentence is correct?",
                    [
                        "Je ne viens pas de partir.",
                        "Je viens ne pas de partir.",
                        "Je ne pas viens de partir.",
                    ],
                    0,
                    "ne ... pas surrounds the conjugated verb venir.",
                ),
            ]),
            sub("usage", "Uses", [
                mcq(
                    "Which sentence describes something that has just happened?",
                    ["Je viens de manger.", "J'ai mangé.", "Je mangeais."],
                    0,
                    "The passé récent expresses an immediate past action.",
                ),
                cloze(
                    "Le train ___ de partir.",
                    "vient",
                    "venir: le train vient.",
                    "The train has just left.",
                ),
                typing(
                    "Translate: we have just finished.",
                    "Nous venons de finir",
                    "venir + de + infinitive.",
                ),
                mcq(
                    "How does the passé récent differ from the passé composé?",
                    [
                        "It is more immediate",
                        "It describes the future",
                        "It describes a habit",
                    ],
                    0,
                    "The passé récent is more immediate than the passé composé.",
                ),
            ]),
        ],
        "sheet_pairs": [
            ("I have just spoken", "Je viens de parler"),
            ("you have just left", "tu viens de partir"),
            ("he has just arrived", "il vient d'arriver"),
            ("we have just finished", "nous venons de finir"),
            ("they have just gone out", "ils viennent de sortir"),
            ("I have not just left", "Je ne viens pas de partir"),
            ("she has not just arrived", "Elle ne vient pas d'arriver"),
            ("just now", "à l'instant"),
            ("just", "juste"),
            ("right away", "tout de suite"),
            ("this morning", "ce matin"),
            ("the train has just left", "Le train vient de partir"),
            ("I have just received your message", "Je viens de recevoir ton message"),
            ("she has just called", "Elle vient de téléphoner"),
            ("we have just arrived in Paris", "Nous venons d'arriver à Paris"),
            ("I have just eaten", "Je viens de manger"),
        ],
    },
    {
        "id": "l_plus_que_parfait",
        "title": "The Plus-que-parfait",
        "title_fr": "Le plus-que-parfait",
        "course": "Conjugaison/Indicatif/Plus_Que_Parfait.txt",
        "subtopics": [
            sub("formation", "Formation", [
                mcq(
                    "Which tense is used for the auxiliary in the plus-que-parfait?",
                    ["imparfait", "présent", "futur simple"],
                    0,
                    "The auxiliary is in the imparfait.",
                ),
                cloze(
                    "J'___ déjà mangé.",
                    "avais",
                    "avoir in the imparfait: j'avais.",
                    "I had already eaten.",
                ),
                typing(
                    "Translate: I had spoken.",
                    "J'avais parlé",
                    "avoir in the imparfait + past participle.",
                ),
                mcq(
                    "Which sentence is in the plus-que-parfait with être?",
                    ["Elle était partie.", "Elle avait partie.", "Elle est partie."],
                    0,
                    "Partir uses être in the imparfait, and the participle agrees with the subject.",
                ),
                cloze(
                    "Nous ___ partis avant lui.",
                    "étions",
                    "être in the imparfait: nous étions.",
                    "We had left before him.",
                ),
            ]),
            sub("usage", "Use", [
                mcq(
                    "What does the plus-que-parfait describe?",
                    [
                        "An action completed before another past action",
                        "An action happening now",
                        "An action in the near future",
                    ],
                    0,
                    "It is the past of the past.",
                ),
                cloze(
                    "Quand je suis arrivé, elle ___ déjà mangé.",
                    "avait",
                    "The earlier action is in the plus-que-parfait.",
                    "When I arrived, she had already eaten.",
                ),
                typing(
                    "Translate: he had finished before noon.",
                    "Il avait fini avant midi",
                    "The plus-que-parfait marks the earlier action.",
                ),
                mcq(
                    "Which sentence is in the plus-que-parfait?",
                    ["J'avais mangé.", "J'ai mangé.", "Je mangeais."],
                    0,
                    "Auxiliary in the imparfait + past participle.",
                ),
                cloze(
                    "Elle m'a dit qu'elle ___ vu le film.",
                    "avait",
                    "Reported speech often uses the plus-que-parfait.",
                    "She told me that she had seen the film.",
                ),
            ]),
            sub("negation", "Negation and agreement", [
                cloze(
                    "Je ___ pas parlé.",
                    "n'avais",
                    "Negation: je n'avais pas parlé.",
                    "I had not spoken.",
                ),
                typing(
                    "Translate: she had not left.",
                    "Elle n'était pas partie",
                    "Negation surrounds the auxiliary être.",
                ),
                mcq(
                    "With être, the past participle agrees with...",
                    ["the subject", "the object", "nothing"],
                    0,
                    "With être, the participle agrees with the subject.",
                ),
                cloze(
                    "Elles ___ allées à Paris.",
                    "étaient",
                    "With être, the participle agrees: elles étaient allées.",
                    "They had gone to Paris.",
                ),
            ]),
        ],
        "sheet_pairs": [
            ("I had spoken", "J'avais parlé"),
            ("you had finished", "tu avais fini"),
            ("he had sold", "il avait vendu"),
            ("we had eaten", "nous avions mangé"),
            ("they had answered", "ils avaient répondu"),
            ("I had gone", "j'étais allé(e)"),
            ("she had gone", "elle était allée"),
            ("we had left", "nous étions partis"),
            ("already", "déjà"),
            ("before", "avant"),
            ("when", "quand"),
            ("after", "après"),
            ("I had already eaten", "J'avais déjà mangé"),
            ("he had finished before noon", "Il avait fini avant midi"),
            ("we had left when he called", "Nous étions partis quand il a téléphoné"),
            ("she had seen the film", "Elle avait vu le film"),
            ("I had not spoken", "Je n'avais pas parlé"),
            ("she had not left", "Elle n'était pas partie"),
        ],
    },
    {
        "id": "l_conditionnel",
        "title": "The Conditionnel Présent",
        "title_fr": "Le conditionnel présent",
        "course": "Conjugaison/Conditionnel/Conditionnel_Present.txt",
        "subtopics": [
            sub("formation", "Formation", [
                mcq(
                    "Which endings are used in the conditionnel présent?",
                    ["-ais, -ais, -ait, -ions, -iez, -aient", "-ai, -as, -a, -ons, -ez, -ont", "-e, -es, -e, -ions, -iez, -ent"],
                    0,
                    "The conditional uses the imparfait endings.",
                ),
                cloze(
                    "Je ___ (parler) français.",
                    "parlerais",
                    "parler + -ais.",
                    "I would speak French.",
                ),
                typing(
                    "Translate: they would finish.",
                    "Ils finiraient",
                    "finir + -aient.",
                ),
                mcq(
                    "For -re verbs, what happens to the final -e before adding endings?",
                    ["It is dropped", "It is doubled", "It becomes -é"],
                    0,
                    "Vendre → vendr-.",
                ),
                cloze(
                    "Elle ___ (vendre) sa voiture.",
                    "vendrait",
                    "vendre → vendr- + -ait.",
                    "She would sell her car.",
                ),
            ]),
            sub("irregular", "Irregular stems", [
                mcq(
                    "What is the conditional stem of « être »?",
                    ["ser-", "ét-", "s-"],
                    0,
                    "Être → ser-.",
                ),
                cloze(
                    "Je ___ (être) content.",
                    "serais",
                    "être → ser- + -ais.",
                    "I would be happy.",
                ),
                typing(
                    "Translate: I would have.",
                    "J'aurais",
                    "avoir → aur- + -ais.",
                ),
                mcq(
                    "What is the conditional stem of « aller »?",
                    ["ir-", "all-", "va-"],
                    0,
                    "Aller → ir-.",
                ),
                cloze(
                    "Nous ___ (aller) à Paris.",
                    "irions",
                    "aller → ir- + -ions.",
                    "We would go to Paris.",
                ),
            ]),
            sub("usage", "Uses", [
                mcq(
                    "Which sentence is a polite request?",
                    ["Je voudrais un café.", "Je veux un café.", "J'ai voulu un café."],
                    0,
                    "Je voudrais is a polite conditional form.",
                ),
                cloze(
                    "Si j'avais le temps, je ___ (voyager).",
                    "voyagerais",
                    "Si + imparfait, conditionnel.",
                    "If I had time, I would travel.",
                ),
                typing(
                    "Translate: could you help me?",
                    "Pourriez-vous m'aider ?",
                    "Pourriez-vous is a polite conditional question.",
                ),
                mcq(
                    "Which sentence expresses a future event seen from the past?",
                    ["Il a dit qu'il viendrait.", "Il dit qu'il viendra.", "Il est venu."],
                    0,
                    "The conditional expresses future-in-the-past.",
                ),
                cloze(
                    "Il a dit qu'il ___ (venir).",
                    "viendrait",
                    "venir → viendr- + -ait.",
                    "He said that he would come.",
                ),
            ]),
        ],
        "sheet_pairs": [
            ("I would speak", "Je parlerais"),
            ("you would finish", "tu finirais"),
            ("he would sell", "il vendrait"),
            ("we would leave", "nous partirions"),
            ("they would have", "ils auraient"),
            ("I would be", "Je serais"),
            ("I would have", "J'aurais"),
            ("I would go", "J'irais"),
            ("I would do", "Je ferais"),
            ("I would like", "Je voudrais"),
            ("I could", "Je pourrais"),
            ("I should", "Je devrais"),
            ("I would come", "Je viendrais"),
            ("I would see", "Je verrais"),
            ("I would know", "Je saurais"),
            ("Could you help me?", "Pourriez-vous m'aider ?"),
            ("We should leave", "Nous devrions partir"),
            ("She would like to learn French", "Elle aimerait apprendre le français"),
            ("If I had time, I would travel", "Si j'avais le temps, je voyagerais"),
            ("He said he would come", "Il a dit qu'il viendrait"),
        ],
    },
    {
        "id": "l_subjonctif",
        "title": "The Subjonctif Présent",
        "title_fr": "Le subjonctif présent",
        "course": "Conjugaison/Subjonctif/Subjonctif_Present.txt",
        "subtopics": [
            sub("formation", "Formation", [
                mcq(
                    "Which present-tense form gives the stem for most subjunctive verbs?",
                    ["ils/elles", "je", "nous"],
                    0,
                    "Take the ils/elles form and remove -ent.",
                ),
                cloze(
                    "Il faut que je ___ (parler).",
                    "parle",
                    "parler → ils parlent → parl- + -e.",
                    "I must speak.",
                ),
                typing(
                    "Translate: that we finish.",
                    "que nous finissions",
                    "finir → ils finissent → finiss- + -ions.",
                ),
                mcq(
                    "Which ending is used for « nous » in the subjunctive?",
                    ["-ions", "-ons", "-ez"],
                    0,
                    "The nous ending is -ions.",
                ),
                cloze(
                    "Je veux que tu ___ (vendre).",
                    "vendes",
                    "vendre → ils vendent → vend- + -es.",
                    "I want you to sell.",
                ),
            ]),
            sub("irregular", "Irregular forms", [
                mcq(
                    "What is the subjunctive form of « être » for « je »?",
                    ["sois", "suis", "serai"],
                    0,
                    "Être → que je sois.",
                ),
                cloze(
                    "Il faut que tu ___ (être) là.",
                    "sois",
                    "Être → que tu sois.",
                    "You must be there.",
                ),
                typing(
                    "Translate: that I have.",
                    "que j'aie",
                    "Avoir → que j'aie.",
                ),
                mcq(
                    "What is the subjunctive form of « aller » for « nous »?",
                    ["allions", "allons", "irons"],
                    0,
                    "Aller → que nous allions.",
                ),
                cloze(
                    "Je veux qu'il ___ (aller) au marché.",
                    "aille",
                    "Aller → qu'il aille.",
                    "I want him to go to the market.",
                ),
            ]),
            sub("usage", "When to use it", [
                mcq(
                    "Which expression triggers the subjunctive?",
                    ["il faut que", "je pense que", "parce que"],
                    0,
                    "Il faut que requires the subjunctive.",
                ),
                cloze(
                    "Je veux qu'elle ___ (venir).",
                    "vienne",
                    "venir → ils viennent → vienn- + -e.",
                    "I want her to come.",
                ),
                typing(
                    "Translate: although he is tired, he works.",
                    "Bien qu'il soit fatigué, il travaille",
                    "Bien que triggers the subjunctive.",
                ),
                mcq(
                    "Which sentence expresses doubt?",
                    ["Je doute qu'elle soit là.", "Je sais qu'elle est là.", "Elle est là."],
                    0,
                    "Doubt triggers the subjunctive.",
                ),
                cloze(
                    "Il est possible qu'il ___ (pleuvoir).",
                    "pleuve",
                    "Pleuvoir → qu'il pleuve.",
                    "It is possible that it is raining.",
                ),
            ]),
        ],
        "sheet_pairs": [
            ("that I speak", "que je parle"),
            ("that you finish", "que tu finisses"),
            ("that he sells", "qu'il vende"),
            ("that we speak", "que nous parlions"),
            ("that they speak", "qu'ils parlent"),
            ("that I be", "que je sois"),
            ("that I have", "que j'aie"),
            ("that I go", "que j'aille"),
            ("that I do", "que je fasse"),
            ("that I can", "que je puisse"),
            ("that I know", "que je sache"),
            ("that I want", "que je veuille"),
            ("it is necessary that", "il faut que"),
            ("I want that", "je veux que"),
            ("I doubt that", "je doute que"),
            ("although", "bien que"),
            ("so that", "pour que"),
            ("before", "avant que"),
            ("You must do your homework", "Il faut que tu fasses tes devoirs"),
            ("I want her to come tomorrow", "Je veux qu'elle vienne demain"),
            ("Although he is tired, he works", "Bien qu'il soit fatigué, il travaille"),
            ("Speak loudly so that everyone hears", "Parle fort pour que tout le monde entende"),
        ],
    },
    {
        "id": "l_quantites",
        "title": "Expressions of Quantity",
        "title_fr": "Les expressions de quantité",
        "course": "Grammaire/Quantites/Expressions_de_Quantite.txt",
        "subtopics": [
            sub("partitive", "Partitive articles", [
                mcq(
                    "Which form means « some bread »?",
                    ["du pain", "de pain", "le pain"],
                    0,
                    "Masculine singular uses du.",
                ),
                cloze(
                    "Je mange ___ fromage.",
                    "du",
                    "Masculine singular: du fromage.",
                    "I eat some cheese.",
                ),
                typing(
                    "Translate: some water.",
                    "de l'eau",
                    "Use de l' before a vowel.",
                ),
                mcq(
                    "In a negative sentence, « Je n'ai pas ___ pain » uses:",
                    ["de", "du", "le"],
                    0,
                    "Negation usually replaces the partitive with de.",
                ),
            ]),
            sub("expressions", "Quantity expressions", [
                mcq(
                    "Which expression means « a lot of »?",
                    ["beaucoup de", "peu de", "assez de"],
                    0,
                    "beaucoup de = a lot of.",
                ),
                cloze(
                    "Elle boit ___ d'eau.",
                    "peu",
                    "peu de = little / not much.",
                    "She drinks little water.",
                ),
                typing(
                    "Translate: too many people.",
                    "trop de monde",
                    "trop de = too much / too many.",
                ),
                mcq(
                    "Which question asks « how many books »?",
                    ["Combien de livres ?", "Quels livres ?", "Où sont les livres ?"],
                    0,
                    "Combien de = how many.",
                ),
                cloze(
                    "Nous avons ___ de temps.",
                    "assez",
                    "assez de = enough.",
                    "We have enough time.",
                ),
            ]),
            sub("containers", "Containers and negation", [
                mcq(
                    "Which expression means « a glass of water »?",
                    ["un verre d'eau", "une tasse d'eau", "une bouteille d'eau"],
                    0,
                    "un verre = a glass.",
                ),
                cloze(
                    "une tasse ___ café",
                    "de",
                    "une tasse de café = a cup of coffee.",
                    "a cup of coffee",
                ),
                typing(
                    "Translate: a kilo of apples.",
                    "un kilo de pommes",
                    "Quantity + de.",
                ),
                mcq(
                    "Which sentence means « I have no bread »?",
                    ["Je n'ai pas de pain.", "Je n'ai pas du pain.", "Je n'ai pas le pain."],
                    0,
                    "Negation uses de.",
                ),
                cloze(
                    "Il n'y a pas ___ eau.",
                    "d'",
                    "de becomes d' before a vowel.",
                    "There is no water.",
                ),
            ]),
        ],
        "sheet_pairs": [
            ("some bread", "du pain"),
            ("some soup", "de la soupe"),
            ("some water", "de l'eau"),
            ("some fruit", "des fruits"),
            ("a lot of", "beaucoup de"),
            ("a little", "un peu de"),
            ("little / few", "peu de"),
            ("enough", "assez de"),
            ("too much / too many", "trop de"),
            ("how much / how many", "combien de"),
            ("as much / as many", "autant de"),
            ("less / fewer", "moins de"),
            ("more", "plus de"),
            ("a glass of", "un verre de"),
            ("a cup of", "une tasse de"),
            ("a bottle of", "une bouteille de"),
            ("a kilo of", "un kilo de"),
            ("a slice of", "une tranche de"),
            ("a piece of", "un morceau de"),
            ("I have a lot of work", "J'ai beaucoup de travail"),
            ("She drinks little water", "Elle boit peu d'eau"),
            ("We have enough time", "Nous avons assez de temps"),
            ("There are too many people", "Il y a trop de monde"),
            ("How many books do you have?", "Combien de livres as-tu ?"),
            ("I do not have any bread", "Je n'ai pas de pain"),
            ("There is no water", "Il n'y a pas d'eau"),
        ],
    },
    {
        "id": "l_idiomes_proverbes",
        "title": "Common Idioms and Proverbs",
        "title_fr": "Les expressions idiomatiques et les proverbes",
        "course": "Expressions_Idiomatiques/Idiomes_Proverbes.txt",
        "subtopics": [
            sub("idioms", "Everyday idioms", [
                mcq(
                    "What does « avoir le coup de foudre » mean?",
                    ["to fall in love at first sight", "to be struck by lightning", "to be angry"],
                    0,
                    "It literally mentions lightning, but it means love at first sight.",
                ),
                cloze(
                    "J'ai du ___ à me lever le matin.",
                    "mal",
                    "avoir du mal à = to have difficulty.",
                    "I have trouble getting up in the morning.",
                ),
                typing(
                    "Translate: he is daydreaming.",
                    "Il est dans la lune",
                    "être dans la lune = to daydream.",
                ),
                mcq(
                    "What does « poser un lapin » mean?",
                    ["to stand someone up", "to give someone a rabbit", "to arrive early"],
                    0,
                    "It means to fail to meet someone as planned.",
                ),
                cloze(
                    "Tu me ___ les pieds !",
                    "casses",
                    "casser les pieds à quelqu'un = to annoy someone.",
                    "You are annoying me!",
                ),
            ]),
            sub("body", "Idioms with body parts", [
                mcq(
                    "What does « avoir le cœur sur la main » mean?",
                    ["to be generous", "to be in love", "to be afraid"],
                    0,
                    "It describes a generous person.",
                ),
                cloze(
                    "Elle a les pieds sur ___.",
                    "terre",
                    "avoir les pieds sur terre = to be down-to-earth.",
                    "She is down-to-earth.",
                ),
                typing(
                    "Translate: to be homesick.",
                    "avoir le mal du pays",
                    "This idiom uses « mal » and « pays ».",
                ),
                mcq(
                    "What does « avoir les yeux plus gros que le ventre » mean?",
                    ["to take more food than one can eat", "to have big eyes", "to be hungry"],
                    0,
                    "It means your eyes are bigger than your stomach.",
                ),
            ]),
            sub("proverbs", "Proverbs", [
                mcq(
                    "What does « Qui vivra verra » mean?",
                    ["Time will tell", "Live and let live", "Seeing is believing"],
                    0,
                    "It means the future will reveal the answer.",
                ),
                cloze(
                    "Mieux vaut ___ que jamais.",
                    "tard",
                    "Mieux vaut tard que jamais = better late than never.",
                    "Better late than never.",
                ),
                typing(
                    "Translate: don't judge a book by its cover.",
                    "L'habit ne fait pas le moine",
                    "The literal image is « the habit does not make the monk ».",
                ),
                mcq(
                    "What does « Petit à petit, l'oiseau fait son nid » mean?",
                    ["Slow and steady wins the race", "Birds build nests", "Small things are unimportant"],
                    0,
                    "It encourages steady progress.",
                ),
                cloze(
                    "Après la pluie, le ___ temps.",
                    "beau",
                    "Après la pluie, le beau temps = after rain comes sunshine.",
                    "After rain comes sunshine.",
                ),
            ]),
        ],
        "sheet_pairs": [
            ("to fall in love at first sight", "avoir le coup de foudre"),
            ("to have difficulty", "avoir du mal à"),
            ("to daydream", "être dans la lune"),
            ("to stand someone up", "poser un lapin"),
            ("to have a frog in one's throat", "avoir un chat dans la gorge"),
            ("to annoy someone", "casser les pieds à quelqu'un"),
            ("to get offended easily", "prendre la mouche"),
            ("to put one's foot in one's mouth", "mettre les pieds dans le plat"),
            ("to have influence", "avoir le bras long"),
            ("to feel comfortable in one's skin", "être bien dans sa peau"),
            ("to be generous", "avoir le cœur sur la main"),
            ("to be down-to-earth", "avoir les pieds sur terre"),
            ("to have one's head in the clouds", "avoir la tête dans les nuages"),
            ("to be homesick", "avoir le mal du pays"),
            ("to have eyes bigger than one's stomach", "avoir les yeux plus gros que le ventre"),
            ("Time will tell", "Qui vivra verra"),
            ("There is no smoke without fire", "Il n'y a pas de fumée sans feu"),
            ("Better late than never", "Mieux vaut tard que jamais"),
            ("Don't judge a book by its cover", "L'habit ne fait pas le moine"),
            ("Slow and steady wins the race", "Petit à petit, l'oiseau fait son nid"),
            ("After rain comes sunshine", "Après la pluie, le beau temps"),
            ("It is the last straw", "C'est la goutte d'eau qui fait déborder le vase"),
            ("Where there is a will, there is a way", "Vouloir, c'est pouvoir"),
            ("It is raining cats and dogs", "Il pleut des cordes"),
            ("It costs an arm and a leg", "Ça coûte les yeux de la tête"),
            ("I am exhausted", "Je suis crevé(e)"),
            ("That works! / OK!", "Ça marche !"),
            ("It is not that difficult", "Ce n'est pas la mer à boire"),
        ],
    },
]
