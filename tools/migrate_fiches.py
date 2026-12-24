#!/usr/bin/env python3
"""
Migre les fiches de data/fiches/ vers le schéma v2.

Schéma v1 :
    "elements": [ { "es": [...], "fr": [...] }, ... ]

Schéma v2 :
    "schema": 2,
    "id": "<nom du fichier>",
    "elements": {
        "<uuid>": {
            "importance": { "default": 0.5, "es": 0.9, ... },
            "es": [...], "fr": [...], ...
        },
        ...
    }

Chaque élément reçoit un UUID aléatoire (stable une fois écrit : le script
ne retouche pas les fiches déjà en v2).

Usage :
    python tools/migrate_fiches.py
"""

from __future__ import annotations

import json
import uuid
from pathlib import Path
from typing import Any

SCHEMA_VERSION = 2
DEFAULT_IMPORTANCE = 0.5

FICHES_DIR = Path(__file__).resolve().parent.parent / "data" / "fiches"


def _normalize_importance(element: dict[str, Any]) -> dict[str, float]:
    """Conserve une importance existante, sinon met la valeur neutre."""
    importance = element.get("importance")
    if isinstance(importance, dict):
        return importance
    if isinstance(importance, (int, float)):
        return {"default": float(importance)}
    return {"default": DEFAULT_IMPORTANCE}


def migrate(path: Path) -> bool:
    """Retourne True si le fichier a été modifié, False s'il était déjà en v2."""
    with path.open(encoding="utf-8") as f:
        data = json.load(f)

    elements = data.get("elements")

    # Déjà migré : on ne régénère pas les UUID (sinon on perd le tracking).
    if isinstance(elements, dict) and data.get("schema") == SCHEMA_VERSION:
        return False

    if not isinstance(elements, list):
        raise ValueError(
            f"{path}: 'elements' doit être une liste (v1) ou un dict (v2), "
            f"reçu {type(elements).__name__}"
        )

    new_elements: dict[str, Any] = {}
    for element in elements:
        element_id = uuid.uuid4().hex
        new_element: dict[str, Any] = {"importance": _normalize_importance(element)}
        for key, value in element.items():
            if key == "importance":
                continue
            new_element[key] = value
        new_elements[element_id] = new_element

    migrated = {
        "schema": SCHEMA_VERSION,
        "id": path.stem,
        "name": data.get("name", {}),
        "langs": data.get("langs", []),
        "elements": new_elements,
    }

    with path.open("w", encoding="utf-8", newline="\n") as f:
        json.dump(migrated, f, ensure_ascii=False, indent="\t")
        f.write("\n")

    return True


def main() -> None:
    changed = 0
    for path in sorted(FICHES_DIR.rglob("*.json")):
        if migrate(path):
            changed += 1
            print(f"migrated {path.name}")
        else:
            print(f"skipped  {path.name} (already v{SCHEMA_VERSION})")
    print(f"\n{changed} fiche(s) migrated")


if __name__ == "__main__":
    main()
