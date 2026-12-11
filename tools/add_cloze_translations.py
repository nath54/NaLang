"""Add a French translation to every cloze exercise.

The exercise UI shows the translation under the prompt so the learner knows
which meaning is expected before filling the blank.

Run with ``--apply`` to write the exercise files. Without it, the script only
reports missing or unexpected exercise ids.
"""

from __future__ import annotations

import argparse
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
EXERCISES = ROOT / "data" / "exercises" / "fr_de"

TRANSLATIONS: dict[str, str] = {
    # Conjugaison / Impératif
    "l_imperatif_du_ihr_3": "___ le livre ! (lire, tu)",
    "l_imperatif_du_ihr_4": "___ le livre ! (lire, vous)",
    "l_imperatif_sie_1": "___ s'il vous plaît ! (venir, vous)",
    # Conjugaison / Futur simple
    "l_futur_simple_werden_3": "Nous viendrons demain.",
    "l_futur_simple_werden_4": "Tu viendras demain.",
    # Conjugaison / Parfait
    "l_parfait_haben_2": "Nous avons appris l'allemand.",
    "l_parfait_haben_3": "Anna a lu un livre.",
    "l_parfait_haben_4": "Il a acheté le livre.",
    "l_parfait_sein_2": "Je suis allé à la maison.",
    # Conjugaison / Présent
    "l_present_verbes_reguliers_3": "Il apprend l'allemand.",
    "l_present_verbes_reguliers_4": "Nous apprenons l'allemand.",
    "l_present_sein_haben_3": "Il est élève.",
    "l_present_sein_haben_4": "Nous sommes élèves.",
    "l_present_sein_haben_6": "Tu as un livre.",
    # Conjugaison / Prétérit
    "l_preterit_verbes_forts_3": "Nous sommes venus hier.",
    "l_preterit_verbes_forts_4": "Elle/il lisait le livre.",
    "l_preterit_sein_haben_1": "J'avais un livre.",
    "l_preterit_sein_haben_2": "Il était fatigué.",
    # Conjugaison / Verbes de modalité
    "l_verbes_modalite_kann_muss_3": "Il sait parler allemand.",
    "l_verbes_modalite_kann_muss_4": "Nous devons travailler aujourd'hui.",
    "l_verbes_modalite_darf_will_1": "Vous ne pouvez pas fumer ici.",
    "l_verbes_modalite_darf_will_2": "Anna veut devenir professeure.",
    # Conjugaison / Verbes réfléchis
    "l_verbes_reflechis_conjugaison_3": "Nous nous amusons.",
    "l_verbes_reflechis_conjugaison_4": "Vous vous réjouissez.",
    # Débutant / Alphabet
    "l_debutant_alphabet_sons_3": "Le « ß » correspond à ___.",
    "l_debutant_alphabet_umlauts_2": "« schön » signifie ___.",
    "l_debutant_alphabet_alphabet_2": "La lettre « ß » s'appelle ___.",
    # Débutant / Genres et articles
    "l_debutant_genres_articles_articles_definis_4": "___ livre est intéressant.",
    "l_debutant_genres_articles_articles_indefinis_3": "C'est ___ enfant.",
    "l_debutant_genres_articles_vocabulaire_3": "« la voiture » = ___.",
    # Débutant / Nombres et âge
    "l_debutant_nombres_0_12_2": "5 = ___.",
    "l_debutant_nombres_0_12_3": "12 = ___.",
    "l_debutant_nombres_13_99_2": "32 = ___.",
    "l_debutant_nombres_13_99_3": "40 = ___.",
    "l_debutant_nombres_age_2": "Quel âge ___ tu ?",
    # Débutant / Phrases simples et questions
    "l_debutant_phrases_questions_affirmatif_2": "Anna apprend l'allemand.",
    "l_debutant_phrases_questions_questions_2": "D'où viens-tu ?",
    "l_debutant_phrases_questions_negation_2": "Je ne bois pas de café.",
    # Débutant / Pronoms et verbes essentiels
    "l_debutant_pronoms_verbes_pronoms_3": "« ich » signifie ___.",
    "l_debutant_pronoms_verbes_sein_haben_2": "Tu as un livre.",
    "l_debutant_pronoms_verbes_sein_haben_3": "Il est gentil.",
    "l_debutant_pronoms_verbes_verbes_2": "Tu apprends l'allemand.",
    "l_debutant_pronoms_verbes_verbes_3": "Il vient d'Espagne.",
    # Débutant / Salutations
    "l_debutant_salutations_salutations_3": "Au revoir = ___.",
    "l_debutant_salutations_presentation_2": "Je m'appelle Anna. = ___.",
    "l_debutant_salutations_politesse_2": "Enchanté(e). = ___.",
    # Expressions idiomatiques
    "l_expressions_courantes_questions_2": "Parlez-vous anglais ? = ___",
    "l_expressions_courantes_affirmations_2": "Je m'appelle ... = ___",
    "l_politesse_formules_3": "Excusez-moi = ___",
    "l_politesse_formules_4": "De rien = ___",
    "l_salutations_moments_3": "Bonne nuit = ___",
    "l_salutations_formules_1": "Au revoir = ___",
    # Adjectifs / Comparatifs
    "l_adjectifs_comparatifs_formation_4": "petit → ___",
    "l_adjectifs_comparatifs_formation_5": "rapide → ___",
    "l_adjectifs_comparatifs_formation_6": "beaucoup → ___",
    # Adjectifs / Déclinaisons
    "l_adjectifs_declinaisons_article_defini_4": "La ___ femme est gentille.",
    "l_adjectifs_declinaisons_article_defini_5": "Le ___ enfant joue.",
    "l_adjectifs_declinaisons_article_indefini_1": "Un ___ homme arrive.",
    "l_adjectifs_declinaisons_article_indefini_2": "Je vois un ___ homme.",
    "l_adjectifs_declinaisons_article_indefini_3": "J'aide un ___ homme.",
    # Adjectifs / Superlatifs
    "l_adjectifs_superlatifs_formation_4": "petit → ___",
    "l_adjectifs_superlatifs_formation_5": "rapide → ___",
    "l_adjectifs_superlatifs_formation_6": "vieux → ___",
    # Articles définis
    "l_articles_definis_accusatif_1": "Je vois ___ homme.",
    "l_articles_definis_accusatif_2": "Je vois ___ femme.",
    "l_articles_definis_accusatif_3": "Je vois ___ enfant.",
    "l_articles_definis_datif_1": "Je donne le livre à ___ homme.",
    "l_articles_definis_datif_2": "Je donne le livre à ___ femme.",
    "l_articles_definis_datif_3": "Je donne le livre à ___ enfant.",
    # Articles indéfinis
    "l_articles_indefinis_accusatif_1": "Je vois ___ homme.",
    "l_articles_indefinis_accusatif_2": "Je vois ___ femme.",
    "l_articles_indefinis_accusatif_3": "Je vois ___ enfant.",
    "l_articles_indefinis_datif_1": "Je donne un livre à ___ homme.",
    "l_articles_indefinis_datif_2": "Je donne un livre à ___ femme.",
    "l_articles_indefinis_datif_3": "Je donne un livre à ___ enfant.",
    # Cas grammaticaux
    "l_cas_nominatif_2": "___ homme arrive.",
    "l_cas_accusatif_2": "Je vois ___ chien.",
    "l_cas_datif_2": "J'aide ___ femme.",
    "l_cas_genitif_2": "Le livre de ___ femme est neuf.",
    # Genres
    "l_genres_masculin_3": "Je vois ___ chien.",
    "l_genres_feminin_2": "___ lampe est neuve.",
    "l_genres_neutre_2": "___ livre est intéressant.",
    # Conjonctions coordonnantes
    "l_conjonctions_coordonnantes_und_oder_2": "J'aime les pommes ___ les poires.",
    "l_conjonctions_coordonnantes_aber_sondern_2": "Il n'est pas mon frère, ___ mon ami.",
    "l_conjonctions_coordonnantes_denn_1": "Je reste à la maison, ___ je suis malade.",
    # Conjonctions subordonnantes
    "l_conjonctions_subordonnantes_weil_dass_3": "Il ne vient pas, ___ il est malade.",
    "l_conjonctions_subordonnantes_weil_dass_4": "Je sais ___ tu as raison.",
    "l_conjonctions_subordonnantes_wenn_1": "___ j'ai le temps, je lis.",
    # Déclinaisons des noms
    "l_declinaisons_noms_articles_4": "Le livre de ___ homme est neuf.",
    "l_declinaisons_noms_feminin_1": "Le sac de ___ femme est rouge.",
    "l_declinaisons_noms_feminin_2": "Je donne ___ enfant une pomme.",
    "l_declinaisons_noms_feminin_3": "La fin de ___ année est proche.",
    "l_declinaisons_noms_noms_faibles_1": "Je vois ___ étudiant.",
    # Noms composés
    "l_noms_composes_sens_1": "le pied + le ballon = ___",
    "l_noms_composes_sens_2": "le soleil + l'éclat = ___",
    # Pluriel
    "l_pluriel_pluriel_en_e_2": "l'homme → ___",
    "l_pluriel_pluriel_en_e_3": "la ville → ___",
    "l_pluriel_pluriel_en_en_2": "la lampe → ___",
    "l_pluriel_pluriel_en_en_3": "l'étudiant → ___",
    "l_pluriel_pluriel_en_er_2": "l'enfant → ___",
    "l_pluriel_pluriel_en_er_3": "la pomme → ___",
    # Prépositions + accusatif
    "l_prepositions_accusatif_gegen_ohne_um_1": "Nous jouons ___ l'équipe.",
    "l_prepositions_accusatif_gegen_ohne_um_2": "Je viens ___ toi.",
    "l_prepositions_accusatif_gegen_ohne_um_3": "Nous marchons ___ le lac.",
    # Prépositions + datif
    "l_prepositions_datif_aus_bei_mit_3": "Je vais ___ le bus.",
    "l_prepositions_datif_nach_seit_von_zu_1": "Je vais ___ l'école.",
    "l_prepositions_datif_nach_seit_von_zu_2": "Je suis ici ___ deux ans.",
    "l_prepositions_datif_nach_seit_von_zu_3": "Je viens ___ le travail.",
    # Prépositions mixtes
    "l_prepositions_mixtes_mouvement_2": "Je pose le livre ___ la table.",
    "l_prepositions_mixtes_mouvement_3": "Je vais ___ le parc.",
    "l_prepositions_mixtes_position_2": "Le livre est ___ la table.",
    "l_prepositions_mixtes_position_3": "Le chat est ___ le canapé.",
    "l_prepositions_mixtes_position_4": "Le tableau est accroché ___ le mur.",
    # Pronoms personnels
    "l_pronoms_personnels_accusatif_1": "Je le vois. (lui)",
    "l_pronoms_personnels_accusatif_2": "Je la vois. (elle)",
    "l_pronoms_personnels_datif_1": "Je l'aide. (lui)",
    "l_pronoms_personnels_datif_2": "Je l'aide. (elle)",
    # Pronoms possessifs
    "l_pronoms_possessifs_mon_3": "Je vois ___ frère.",
    "l_pronoms_possessifs_mon_4": "J'aide ___ sœur.",
    "l_pronoms_possessifs_mon_5": "C'est ___ enfant.",
    "l_pronoms_possessifs_ton_1": "C'est ___ père.",
    # Pronoms réfléchis
    "l_pronoms_reflechis_formes_3": "Il ___ lave.",
    "l_pronoms_reflechis_formes_4": "Nous ___ intéressons à la musique.",
    "l_pronoms_reflechis_formes_5": "Vous ___ réjouissez.",
    # Pronoms relatifs
    "l_pronoms_relatifs_nominatif_2": "La femme ___ se tient là-bas est ma mère.",
    "l_pronoms_relatifs_nominatif_3": "L'enfant ___ joue est mon fils.",
    "l_pronoms_relatifs_accusatif_2": "Les livres ___ je lis sont intéressants.",
    # Nombres cardinaux
    "l_nombres_cardinaux_dizaines_1": "20 = ___",
    "l_nombres_cardinaux_dizaines_2": "30 = ___",
    "l_nombres_cardinaux_dizaines_3": "21 = ___",
    "l_nombres_cardinaux_grands_nombres_1": "100 = ___",
    # Nombres ordinaux
    "l_nombres_ordinaux_formation_3": "3e = ___",
    "l_nombres_ordinaux_formation_4": "4e = ___",
    "l_nombres_ordinaux_formation_5": "5e = ___",
}


def iter_cloze(exercise_file: dict):
    for subtopic in exercise_file.get("subtopics", []):
        for exercise in subtopic.get("exercises", []):
            if exercise.get("type") == "cloze":
                yield exercise


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--apply", action="store_true")
    args = parser.parse_args()

    seen: set[str] = set()
    missing: list[str] = []
    updated = 0

    for path in sorted(EXERCISES.rglob("*.json")):
        exercise_file = json.loads(path.read_text(encoding="utf-8"))
        cloze = list(iter_cloze(exercise_file))
        if not cloze:
            continue

        changed = False
        for exercise in cloze:
            exercise_id = exercise["id"]
            seen.add(exercise_id)
            translation = TRANSLATIONS.get(exercise_id)
            if translation is None:
                missing.append(exercise_id)
                continue
            if exercise.get("translation") != translation:
                exercise["translation"] = translation
                changed = True
                updated += 1

        if args.apply:
            # Keep the translation next to the prompt for readability.
            ordered = {}
            for exercise in cloze:
                exercise_id = exercise["id"]
                rebuilt = {}
                for key, value in exercise.items():
                    rebuilt[key] = value
                    if key == "prompt":
                        rebuilt["translation"] = TRANSLATIONS[exercise_id]
                ordered[exercise_id] = rebuilt
            for subtopic in exercise_file.get("subtopics", []):
                for index, exercise in enumerate(subtopic.get("exercises", [])):
                    if exercise.get("type") == "cloze":
                        subtopic["exercises"][index] = ordered[exercise["id"]]
            path.write_bytes(
                (json.dumps(exercise_file, ensure_ascii=False, indent="\t") + "\n").encode("utf-8")
            )
            print(f"updated {path.relative_to(ROOT)}")

    extra = sorted(set(TRANSLATIONS) - seen)
    print(f"\ncloze exercises: {len(seen)}")
    print(f"translations updated: {updated}")
    if missing:
        print(f"missing translations ({len(missing)}):")
        for exercise_id in missing:
            print(f"  - {exercise_id}")
    if extra:
        print(f"unused translations ({len(extra)}):")
        for exercise_id in extra:
            print(f"  - {exercise_id}")
    if not args.apply:
        print("\nDry run. Use --apply to write the exercise files.")
    return 1 if missing or extra else 0


if __name__ == "__main__":
    raise SystemExit(main())
