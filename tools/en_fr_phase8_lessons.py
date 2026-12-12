"""Advanced grammar lessons for the en -> fr course."""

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
        "id": "l_pronoms_indefinis",
        "title": "Indefinite Pronouns",
        "title_fr": "Les pronoms indéfinis",
        "course": "Grammaire/Pronoms/Pronoms_Indefinis.txt",
        "subtopics": [
            sub("people", "People", [
                mcq(
                    "What does « quelqu'un » mean?",
                    ["someone", "nobody", "everyone"],
                    0,
                    "Quelqu'un = someone.",
                ),
                cloze(
                    "___ est à la porte.",
                    "Quelqu'un",
                    "Quelqu'un = someone.",
                    "Someone is at the door.",
                ),
                typing(
                    "Translate: nobody.",
                    "personne",
                    "Personne = nobody.",
                ),
                mcq(
                    "Which means « each person »?",
                    ["chacun", "tout le monde", "quelqu'un"],
                    0,
                    "Chacun = each person.",
                ),
                cloze(
                    "___ peut apprendre une langue.",
                    "Tout le monde",
                    "Tout le monde = everyone.",
                    "Everyone can learn a language.",
                ),
            ]),
            sub("things", "Things", [
                mcq(
                    "What does « quelque chose » mean?",
                    ["something", "nothing", "everything"],
                    0,
                    "Quelque chose = something.",
                ),
                cloze(
                    "Je veux ___ à boire.",
                    "quelque chose",
                    "Quelque chose = something.",
                    "I want something to drink.",
                ),
                typing(
                    "Translate: nothing.",
                    "rien",
                    "Rien = nothing.",
                ),
                mcq(
                    "Which means « everything »?",
                    ["tout", "rien", "quelque chose"],
                    0,
                    "Tout = everything.",
                ),
                cloze(
                    "Il n'y a ___ à faire.",
                    "rien",
                    "Rien is negative and needs ne.",
                    "There is nothing to do.",
                ),
            ]),
            sub("quantity", "Quantity", [
                mcq(
                    "What does « aucun » mean?",
                    ["none / not any", "several", "a few"],
                    0,
                    "Aucun = none / not any.",
                ),
                cloze(
                    "___ étudiant n'est venu.",
                    "Aucun",
                    "Aucun agrees with the masculine noun étudiant.",
                    "No student came.",
                ),
                typing(
                    "Translate: several.",
                    "plusieurs",
                    "Plusieurs = several.",
                ),
                mcq(
                    "Which means « some people »?",
                    ["certaines personnes", "tout le monde", "personne"],
                    0,
                    "Certaines personnes = some people.",
                ),
            ]),
        ],
        "sheet_pairs": [
            ("someone", "quelqu'un"),
            ("nobody", "personne"),
            ("everyone", "tout le monde"),
            ("each person", "chacun"),
            ("anyone", "n'importe qui"),
            ("something", "quelque chose"),
            ("nothing", "rien"),
            ("everything", "tout"),
            ("anything", "n'importe quoi"),
            ("all", "tous"),
            ("none / not any", "aucun"),
            ("several", "plusieurs"),
            ("some / certain", "certains"),
            ("a few", "quelques-uns"),
            ("some people", "certaines personnes"),
            ("some things", "certaines choses"),
            ("Someone is at the door", "Quelqu'un est à la porte"),
            ("Nobody is here", "Personne n'est là"),
            ("Nobody answered", "Personne n'a répondu"),
            ("I want something to drink", "Je veux quelque chose à boire"),
            ("There is nothing to do", "Il n'y a rien à faire"),
            ("Everyone can learn a language", "Tout le monde peut apprendre une langue"),
            ("No student came", "Aucun étudiant n'est venu"),
            ("Several people came", "Plusieurs personnes sont venues"),
            ("Some people prefer tea", "Certaines personnes préfèrent le thé"),
            ("A few have already answered", "Quelques-uns ont déjà répondu"),
            ("I know nothing", "Je ne sais rien"),
            ("Someone called", "Quelqu'un a appelé"),
            ("Everything is ready", "Tout est prêt"),
            ("Nothing is impossible", "Rien n'est impossible"),
            ("Each person has a role", "Chacun a un rôle"),
            ("Nobody knows what is going to happen", "Personne ne sait ce qui va se passer"),
        ],
    },
    {
        "id": "l_futur_anterieur",
        "title": "The Future Perfect",
        "title_fr": "Le futur antérieur",
        "course": "Conjugaison/Indicatif/Futur_Anterieur.txt",
        "subtopics": [
            sub("formation", "Formation", [
                mcq(
                    "How is the futur antérieur formed?",
                    [
                        "futur simple of avoir/être + past participle",
                        "present of avoir/être + past participle",
                        "imparfait of avoir/être + past participle",
                    ],
                    0,
                    "Futur antérieur = futur simple auxiliary + past participle.",
                ),
                cloze(
                    "J'___ fini avant midi.",
                    "aurai",
                    "Avoir in the futur simple: j'aurai.",
                    "I will have finished before noon.",
                ),
                typing(
                    "Translate: She will have left.",
                    "Elle sera partie",
                    "Partir uses être: elle sera partie.",
                ),
                mcq(
                    "Which auxiliary does « aller » use in the futur antérieur?",
                    ["être", "avoir", "faire"],
                    0,
                    "Aller uses être in compound tenses.",
                ),
                cloze(
                    "Nous ___ arrivés avant huit heures.",
                    "serons",
                    "Être in the futur simple: nous serons.",
                    "We will have arrived before eight o'clock.",
                ),
            ]),
            sub("usage", "Usage", [
                mcq(
                    "What does the futur antérieur express?",
                    [
                        "An action completed before a future moment",
                        "An action happening right now",
                        "A habitual past action",
                    ],
                    0,
                    "It describes a completed future action.",
                ),
                cloze(
                    "Quand tu arriveras, j'___ déjà mangé.",
                    "aurai",
                    "J'aurai déjà mangé = I will have already eaten.",
                    "When you arrive, I will have already eaten.",
                ),
                typing(
                    "Translate: By next year, he will have learned French.",
                    "L'année prochaine, il aura appris le français",
                    "Apprendre → appris.",
                ),
                mcq(
                    "Which sentence uses the futur antérieur?",
                    [
                        "Ils auront terminé avant le dîner.",
                        "Ils terminent avant le dîner.",
                        "Ils ont terminé avant le dîner.",
                    ],
                    0,
                    "Auront terminé is the futur antérieur.",
                ),
                cloze(
                    "Elle ___ partie quand tu appelleras.",
                    "sera",
                    "Partir uses être: elle sera partie.",
                    "She will have left when you call.",
                ),
            ]),
            sub("contrast", "Futur simple vs futur antérieur", [
                mcq(
                    "Which action is completed first?",
                    ["futur antérieur", "futur simple", "They happen at the same time"],
                    0,
                    "The futur antérieur action is completed before the other future action.",
                ),
                cloze(
                    "Je ___ le livre demain.",
                    "lirai",
                    "Futur simple: je lirai.",
                    "I will read the book tomorrow.",
                ),
                typing(
                    "Translate: I will have read the book before tomorrow.",
                    "J'aurai lu le livre avant demain",
                    "Lire → lu.",
                ),
                mcq(
                    "Which sentence is a supposition about the past?",
                    [
                        "Il aura oublié ses clés.",
                        "Il oubliera ses clés.",
                        "Il oublie ses clés.",
                    ],
                    0,
                    "The futur antérieur can express « he must have... ».",
                ),
            ]),
        ],
        "sheet_pairs": [
            ("to have finished", "avoir fini"),
            ("to have left", "être parti"),
            ("to have arrived", "être arrivé"),
            ("to have read", "avoir lu"),
            ("to have learned", "avoir appris"),
            ("to have eaten", "avoir mangé"),
            ("I will have finished", "J'aurai fini"),
            ("She will have left", "Elle sera partie"),
            ("We will have arrived", "Nous serons arrivés"),
            ("They will have finished", "Ils auront terminé"),
            ("He will have learned French", "Il aura appris le français"),
            ("I will have read the book", "J'aurai lu le livre"),
            ("I will have eaten", "J'aurai mangé"),
            ("She will have left when you call", "Elle sera partie quand tu appelleras"),
            ("When you arrive, I will have already eaten", "Quand tu arriveras, j'aurai déjà mangé"),
            ("By next year, he will have learned French", "L'année prochaine, il aura appris le français"),
            ("I will have read the book before tomorrow", "J'aurai lu le livre avant demain"),
            ("He will have forgotten his keys", "Il aura oublié ses clés"),
            ("I will read the book tomorrow", "Je lirai le livre demain"),
            ("before", "avant"),
            ("after", "après"),
            ("by then", "d'ici là"),
            ("already", "déjà"),
            ("future", "le futur"),
            ("past participle", "le participe passé"),
            ("auxiliary", "l'auxiliaire"),
            ("By then, he will have finished", "D'ici là, il aura fini"),
            ("After she has eaten, we will leave", "Après qu'elle aura mangé, nous partirons"),
            ("When you arrive, we will have already finished", "Quand tu arriveras, nous aurons déjà terminé"),
        ],
    },
    {
        "id": "l_subjonctif_passe",
        "title": "The Past Subjunctive",
        "title_fr": "Le subjonctif passé",
        "course": "Conjugaison/Subjonctif/Subjonctif_Passe.txt",
        "subtopics": [
            sub("formation", "Formation", [
                mcq(
                    "How is the subjonctif passé formed?",
                    [
                        "subjonctif présent of avoir/être + past participle",
                        "subjonctif présent of aller + infinitive",
                        "futur simple of avoir/être + past participle",
                    ],
                    0,
                    "Subjonctif passé = subjonctif présent auxiliary + past participle.",
                ),
                cloze(
                    "Je suis content que tu ___ réussi.",
                    "aies",
                    "Avoir in the subjonctif présent: tu aies.",
                    "I am happy that you succeeded.",
                ),
                typing(
                    "Translate: I am sorry that she left.",
                    "Je suis désolé qu'elle soit partie",
                    "Partir uses être: qu'elle soit partie.",
                ),
                mcq(
                    "Which auxiliary does « partir » use in the subjonctif passé?",
                    ["être", "avoir", "aller"],
                    0,
                    "Partir uses être in compound tenses.",
                ),
                cloze(
                    "Il faut que nous ___ arrivés avant midi.",
                    "soyons",
                    "Être in the subjonctif présent: nous soyons.",
                    "We must have arrived before noon.",
                ),
            ]),
            sub("usage", "Usage", [
                mcq(
                    "What does the subjonctif passé express?",
                    [
                        "A completed action viewed with emotion, doubt, or necessity",
                        "A future action",
                        "A habitual action",
                    ],
                    0,
                    "It presents a completed action in a subordinate clause.",
                ),
                cloze(
                    "Je doute qu'il ___ fini.",
                    "ait",
                    "Avoir in the subjonctif présent: il ait.",
                    "I doubt that he has finished.",
                ),
                typing(
                    "Translate: I am surprised that you did that.",
                    "Je suis surpris que tu aies fait ça",
                    "Faire → fait.",
                ),
                mcq(
                    "Which sentence uses the subjonctif passé?",
                    [
                        "Bien qu'elle ait travaillé, elle n'a pas réussi.",
                        "Bien qu'elle travaille, elle ne réussit pas.",
                        "Elle a travaillé et elle a réussi.",
                    ],
                    0,
                    "Ait travaillé is the subjonctif passé.",
                ),
                cloze(
                    "Bien qu'il ___ parti, on parle encore de lui.",
                    "soit",
                    "Partir uses être: qu'il soit parti.",
                    "Although he has left, we still talk about him.",
                ),
            ]),
            sub("contrast", "Subjonctif présent vs passé", [
                mcq(
                    "Which form shows a completed action?",
                    ["subjonctif passé", "subjonctif présent", "Both show completion"],
                    0,
                    "The subjonctif passé shows completion.",
                ),
                cloze(
                    "Il faut que tu ___ maintenant.",
                    "partes",
                    "Present subjunctive for a current necessity.",
                    "You must leave now.",
                ),
                typing(
                    "Translate: I am happy that you are here.",
                    "Je suis content que tu sois là",
                    "Present subjunctive for a current state.",
                ),
                mcq(
                    "Which sentence uses the subjonctif présent?",
                    [
                        "Je veux que tu viennes.",
                        "Je suis content que tu sois venu.",
                        "Je doute qu'il ait fini.",
                    ],
                    0,
                    "Viennes is the subjonctif présent.",
                ),
            ]),
        ],
        "sheet_pairs": [
            ("that you have succeeded", "que tu aies réussi"),
            ("that she has left", "qu'elle soit partie"),
            ("that he has finished", "qu'il ait fini"),
            ("that we have arrived", "que nous soyons arrivés"),
            ("that you did that", "que tu aies fait ça"),
            ("that he has left", "qu'il soit parti"),
            ("that you are here", "que tu sois là"),
            ("that you come", "que tu viennes"),
            ("that you leave", "que tu partes"),
            ("I am happy that you succeeded", "Je suis content que tu aies réussi"),
            ("I am sorry that she left", "Je suis désolé qu'elle soit partie"),
            ("I doubt that he has finished", "Je doute qu'il ait fini"),
            ("I am surprised that you did that", "Je suis surpris que tu aies fait ça"),
            ("Although he has left, we still talk about him", "Bien qu'il soit parti, on parle encore de lui"),
            ("Although she has worked, she has not succeeded", "Bien qu'elle ait travaillé, elle n'a pas réussi"),
            ("We must have arrived before noon", "Il faut que nous soyons arrivés avant midi"),
            ("You must leave now", "Il faut que tu partes maintenant"),
            ("I want you to come", "Je veux que tu viennes"),
            ("I am happy that you are here", "Je suis content que tu sois là"),
            ("subjonctif présent", "le subjonctif présent"),
            ("subjonctif passé", "le subjonctif passé"),
            ("past participle", "le participe passé"),
            ("auxiliary", "l'auxiliaire"),
            ("emotion", "l'émotion"),
            ("doubt", "le doute"),
            ("necessity", "la nécessité"),
            ("although", "bien que"),
        ],
    },
    {
        "id": "l_propositions_relatives",
        "title": "Relative Clauses",
        "title_fr": "Les propositions relatives",
        "course": "Grammaire/Phrases/Propositions_Relatives.txt",
        "subtopics": [
            sub("qui_que", "Qui and que", [
                mcq(
                    "Which relative pronoun is the subject?",
                    ["qui", "que", "dont"],
                    0,
                    "Qui is the subject of the relative clause.",
                ),
                cloze(
                    "L'homme ___ parle est mon oncle.",
                    "qui",
                    "Qui is the subject of parle.",
                    "The man who is speaking is my uncle.",
                ),
                typing(
                    "Translate: the book that I am reading.",
                    "le livre que je lis",
                    "Que is the direct object of lis.",
                ),
                mcq(
                    "Which relative pronoun is the direct object?",
                    ["que", "qui", "où"],
                    0,
                    "Que is the direct object.",
                ),
                cloze(
                    "La femme ___ je connais est médecin.",
                    "que",
                    "Que is the direct object of connais.",
                    "The woman whom I know is a doctor.",
                ),
            ]),
            sub("dont_ou", "Dont and où", [
                mcq(
                    "When do you use « dont »?",
                    ["To replace de + noun", "To replace à + noun", "To replace a subject"],
                    0,
                    "Dont replaces de + noun.",
                ),
                cloze(
                    "Le livre ___ je parle est intéressant.",
                    "dont",
                    "Parler de → dont.",
                    "The book I am talking about is interesting.",
                ),
                typing(
                    "Translate: the house where I live.",
                    "la maison où j'habite",
                    "Où expresses place.",
                ),
                mcq(
                    "Which relative pronoun expresses place or time?",
                    ["où", "que", "dont"],
                    0,
                    "Où can express place or time.",
                ),
                cloze(
                    "Le jour ___ nous sommes arrivés était pluvieux.",
                    "où",
                    "Où expresses time here.",
                    "The day we arrived was rainy.",
                ),
            ]),
            sub("lequel", "Lequel and ce qui", [
                mcq(
                    "Which form replaces « à + lequel » for a masculine singular noun?",
                    ["auquel", "duquel", "à laquelle"],
                    0,
                    "À + lequel contracts to auquel.",
                ),
                cloze(
                    "La personne ___ je pense est mon amie.",
                    "à laquelle",
                    "Penser à → à laquelle (feminine).",
                    "The person I am thinking about is my friend.",
                ),
                typing(
                    "Translate: what surprises me.",
                    "ce qui me surprend",
                    "Ce qui is the subject.",
                ),
                mcq(
                    "Which form means « what » as an object?",
                    ["ce que", "ce qui", "ce dont"],
                    0,
                    "Ce que is the direct object.",
                ),
            ]),
        ],
        "sheet_pairs": [
            ("who", "qui"),
            ("whom", "que"),
            ("that", "que"),
            ("which", "qui"),
            ("where", "où"),
            ("of which", "dont"),
            ("whose", "dont"),
            ("the man who is speaking", "l'homme qui parle"),
            ("the book that I am reading", "le livre que je lis"),
            ("the woman whom I know", "la femme que je connais"),
            ("the book I am talking about", "le livre dont je parle"),
            ("the house where I live", "la maison où j'habite"),
            ("the day we arrived", "le jour où nous sommes arrivés"),
            ("the person I am thinking about", "la personne à laquelle je pense"),
            ("what surprises me", "ce qui me surprend"),
            ("what I want", "ce que je veux"),
            ("what I know", "ce que je sais"),
            ("that which", "ce qui"),
            ("the one which", "celui qui"),
            ("to which", "auquel"),
            ("to which (feminine)", "à laquelle"),
            ("of which (plural)", "desquels"),
            ("relative pronoun", "le pronom relatif"),
            ("relative clause", "la proposition relative"),
            ("subject", "le sujet"),
            ("direct object", "le complément d'objet direct"),
            ("place", "le lieu"),
            ("time", "le temps"),
            ("to speak about", "parler de"),
            ("to think about", "penser à"),
            ("The book that I am reading is interesting", "Le livre que je lis est intéressant"),
            ("The man who is speaking is my uncle", "L'homme qui parle est mon oncle"),
            ("The woman whom I know is a doctor", "La femme que je connais est médecin"),
            ("The house where I live is small", "La maison où j'habite est petite"),
            ("The person I am thinking about is my friend", "La personne à laquelle je pense est mon amie"),
            ("What surprises me is his calmness", "Ce qui me surprend, c'est son calme"),
            ("What I want is to learn", "Ce que je veux, c'est apprendre"),
            ("What I need is rest", "Ce dont j'ai besoin, c'est de repos"),
            ("The project I am working on is difficult", "Le projet auquel je travaille est difficile"),
            ("The book I am reading is the one I told you about", "Le livre que je lis est celui dont je t'ai parlé"),
        ],
    },
]
