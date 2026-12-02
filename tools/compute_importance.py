#!/usr/bin/env python3
"""
Calcule l'importance des éléments d'une fiche à partir de la fréquence réelle
des mots, via le paquet `wordfreq` (échelle Zipf).

Pour chaque élément et chaque langue de la fiche :
  - on choisit la première variante écrite dans l'écriture attendue de la
    langue (ex : "颜色" et non "yan se" pour le chinois, "Быть" et non "Byt'"
    pour le russe) ;
  - on calcule sa fréquence Zipf (0..8) ;
  - on stocke  "frequency"[lang]  = zipf ;
  - on stocke  "importance"[lang] = (zipf - 1) / 7, borné à [0, 1].

"importance.default" reste à 0.5 (valeur neutre) pour les langues non
calculées. Une importance de 0 signifie "mot absent des listes de fréquence"
(très rare, faute de frappe, ou expression très spécifique).

Prérequis :
    pip install wordfreq
    pip install jieba            # chinois (zh)
    pip install mecab-python3    # japonais / coréen (optionnel, difficile sous Windows)

Si une dépendance optionnelle manque (ex : mecab), la langue correspondante
est ignorée avec un avertissement, sans toucher aux valeurs existantes.

Usage :
    python tools/compute_importance.py
    python tools/compute_importance.py --dry-run
    python tools/compute_importance.py --langs en,fr
    python tools/compute_importance.py --aggregate max
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Iterable

try:
    from wordfreq import zipf_frequency
except ImportError:
    sys.exit("wordfreq est requis : pip install wordfreq")

# Codes de l'application -> codes wordfreq
APP_TO_WORDFREQ: dict[str, str] = {
    "cn": "zh",
    "jp": "ja",
    "kr": "ko",
}

DEFAULT_IMPORTANCE = 0.5
ZIPF_MIN = 1.0
ZIPF_MAX = 8.0

# Plages Unicode des écritures attendues, pour écarter les romanisations.
SCRIPT_RANGES: dict[str, tuple[tuple[int, int], ...]] = {
    "cn": ((0x3400, 0x4DBF), (0x4E00, 0x9FFF), (0xF900, 0xFAFF)),
    "jp": (
        (0x3040, 0x309F),  # hiragana
        (0x30A0, 0x30FF),  # katakana
        (0x31F0, 0x31FF),  # katakana extendu
        (0x3400, 0x4DBF),
        (0x4E00, 0x9FFF),  # kanji
    ),
    "kr": ((0xAC00, 0xD7AF), (0x1100, 0x11FF), (0x3130, 0x318F)),
    "ru": ((0x0400, 0x04FF),),
    "ar": ((0x0600, 0x06FF),),
    "el": ((0x0370, 0x03FF), (0x1F00, 0x1FFF)),
}

# Mot de sonde pour vérifier qu'une langue est réellement utilisable.
PROBES: dict[str, str] = {
    "zh": "的",
    "ja": "の",
    "ko": "의",
    "ru": "и",
    "ar": "و",
    "el": "και",
    "en": "the",
    "fr": "le",
    "es": "el",
    "de": "der",
}

FICHES_DIR = Path(__file__).resolve().parent.parent / "data" / "fiches"


def _in_ranges(char: str, ranges: Iterable[tuple[int, int]]) -> bool:
    codepoint = ord(char)
    return any(low <= codepoint <= high for low, high in ranges)


def _is_script_only(text: str, ranges: Iterable[tuple[int, int]]) -> bool:
    """True si tous les caractères alphabétiques appartiennent à l'écriture."""
    has_script = False
    for char in text:
        if _in_ranges(char, ranges):
            has_script = True
        elif char.isalpha():
            return False
    return has_script


def _candidates(texts: list[str], lang: str) -> list[str]:
    """Écarte les romanisations pour les langues à écriture non latine."""
    ranges = SCRIPT_RANGES.get(lang)
    if ranges is None:
        return list(texts)
    matching = [text for text in texts if _is_script_only(text, ranges)]
    return matching if matching else list(texts)


def _aggregate(values: list[float], mode: str) -> float:
    if not values:
        return 0.0
    if mode == "max":
        return max(values)
    if mode == "mean":
        return sum(values) / len(values)
    return values[0]


def zipf_to_importance(zipf: float) -> float:
    """Mappe l'échelle Zipf (0..8) sur [0, 1]. 1 -> 0, 8 -> 1."""
    if zipf <= 0.0:
        return 0.0
    return max(0.0, min(1.0, (zipf - ZIPF_MIN) / (ZIPF_MAX - ZIPF_MIN)))


def compute_zipf(texts: list[str], lang: str, aggregate: str) -> float:
    candidates = _candidates(texts, lang)
    wordfreq_lang = APP_TO_WORDFREQ.get(lang, lang)
    values = [zipf_frequency(text, wordfreq_lang) for text in candidates]
    return _aggregate(values, aggregate)


def normalize_importance(element: dict[str, Any]) -> dict[str, Any]:
    importance = element.get("importance")
    if isinstance(importance, dict):
        result = dict(importance)
    elif isinstance(importance, (int, float)):
        result = {"default": float(importance)}
    else:
        result = {}
    result.setdefault("default", DEFAULT_IMPORTANCE)
    return result


def normalize_frequency(element: dict[str, Any]) -> dict[str, Any]:
    frequency = element.get("frequency")
    return dict(frequency) if isinstance(frequency, dict) else {}


def check_languages(langs: Iterable[str]) -> tuple[set[str], dict[str, str]]:
    """Teste une fois par langue que wordfreq peut tokenizer correctement."""
    available: set[str] = set()
    errors: dict[str, str] = {}
    for lang in sorted(set(langs)):
        wordfreq_lang = APP_TO_WORDFREQ.get(lang, lang)
        try:
            zipf_frequency(PROBES.get(wordfreq_lang, "the"), wordfreq_lang)
            available.add(lang)
        except Exception as exc:  # dépendance CJK manquante, langue inconnue...
            errors[lang] = f"{type(exc).__name__}: {exc}"
    return available, errors


def process_fiche(
    path: Path,
    langs_filter: set[str],
    available: set[str],
    aggregate: str,
    dry_run: bool,
) -> int:
    with path.open(encoding="utf-8") as f:
        data = json.load(f)

    elements = data.get("elements")
    if not isinstance(elements, dict):
        raise ValueError(
            f"{path}: 'elements' doit être un dictionnaire (schéma v2), "
            f"reçu {type(elements).__name__}"
        )

    langs = [
        lang
        for lang in data.get("langs", [])
        if (not langs_filter or lang in langs_filter) and lang in available
    ]

    computed = 0
    for element_id, element in elements.items():
        importance = normalize_importance(element)
        frequency = normalize_frequency(element)

        for lang in langs:
            texts = element.get(lang)
            if not texts:
                continue
            try:
                zipf = compute_zipf(texts, lang, aggregate)
            except Exception as exc:
                print(f"  WARNING {path.name} / {element_id} / {lang}: {exc}")
                continue
            frequency[lang] = round(float(zipf), 2)
            importance[lang] = round(zipf_to_importance(zipf), 3)
            computed += 1

        new_element: dict[str, Any] = {"importance": importance}
        if frequency:
            new_element["frequency"] = frequency
        for key, value in element.items():
            if key in ("importance", "frequency"):
                continue
            new_element[key] = value
        elements[element_id] = new_element

    if not dry_run:
        with path.open("w", encoding="utf-8", newline="\n") as f:
            json.dump(data, f, ensure_ascii=False, indent="\t")
            f.write("\n")

    return computed


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[1])
    parser.add_argument(
        "--fiches-dir",
        type=Path,
        default=FICHES_DIR,
        help=f"dossier des fiches (défaut : {FICHES_DIR})",
    )
    parser.add_argument(
        "--langs",
        default="",
        help="liste de langues à calculer, séparées par des virgules (défaut : toutes)",
    )
    parser.add_argument(
        "--aggregate",
        choices=["first", "max", "mean"],
        default="first",
        help="comment agréger plusieurs variantes d'un même élément (défaut : first)",
    )
    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="affiche le résultat sans écrire les fichiers",
    )
    return parser.parse_args()


def main() -> None:
    args = parse_args()

    langs_filter = {
        lang.strip() for lang in args.langs.split(",") if lang.strip()
    }

    paths = sorted(args.fiches_dir.glob("*.json"))
    if not paths:
        sys.exit(f"Aucune fiche trouvée dans {args.fiches_dir}")

    # Rassembler toutes les langues pour ne sonder chaque dépendance qu'une fois.
    all_langs: set[str] = set()
    for path in paths:
        with path.open(encoding="utf-8") as f:
            all_langs.update(json.load(f).get("langs", []))
    if langs_filter:
        all_langs &= langs_filter

    available, errors = check_languages(all_langs)
    for lang, error in sorted(errors.items()):
        print(f"WARNING: langue '{lang}' ignorée ({error})")

    if not available:
        sys.exit("Aucune langue calculable : vérifie l'installation de wordfreq.")

    print(f"Langues calculées : {', '.join(sorted(available))}")
    print(f"Agrégation : {args.aggregate}")
    print()

    total = 0
    for path in paths:
        computed = process_fiche(
            path, langs_filter, available, args.aggregate, args.dry_run
        )
        total += computed
        print(f"{path.name}: {computed} valeurs")

    print(f"\n{total} valeur(s) d'importance calculée(s)")
    if args.dry_run:
        print("(dry-run : aucun fichier modifié)")


if __name__ == "__main__":
    main()
