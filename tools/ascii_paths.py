#!/usr/bin/env python3
"""Rename data/ paths to plain ASCII without spaces, and update references.

The game data ships files and directories with French accents and CJK
characters (``Débutant``, ``Ba_吧.txt``, ``Se_présenter.json``...). Those names
break exports on some platforms and are painful in scripts. This tool applies
a deterministic transliteration (``unidecode`` handles CJK) and rewrites the
curriculum ``course``/``exercises`` paths.

Usage::

    python tools/ascii_paths.py            # dry run, prints the plan
    python tools/ascii_paths.py --apply    # performs the renames

The tool is idempotent: running it on an already-clean tree does nothing.

Requires ``unidecode`` for non-Latin scripts::

    python -m pip install unidecode
"""

from __future__ import annotations

import argparse
import json
import re
import sys
import unicodedata
from pathlib import Path

try:
    from unidecode import unidecode
except ImportError:  # pragma: no cover - only used for non-Latin names
    unidecode = None

ROOT = Path(__file__).resolve().parent.parent
DATA = ROOT / "data"
CURRICULUM_DIR = DATA / "curriculum"

# Keep the meaning of a few CJK filenames where unidecode's reading is wrong
# or unconventional (Chinese particles, aspect markers).
OVERRIDES = {
    "Ba_吧": "Ba_ba",
    "De_的": "De_de",
    "Le_了": "Le_le",
    "Ma_吗": "Ma_ma",
    "Continuatif_着": "Continuatif_zhe",
    "Expérientiel_过": "Experientiel_guo",
    "Perfectif_了": "Perfectif_le",
    "Progressif_在_正在": "Progressif_zai_zhengzai",
}


def _transliterate(text: str) -> str:
    """Turn accents and non-Latin scripts into ASCII."""
    text = unicodedata.normalize("NFKD", text)
    text = "".join(char for char in text if not unicodedata.combining(char))
    if unidecode is not None:
        text = unidecode(text)
    else:
        text = text.encode("ascii", "ignore").decode("ascii")
    return text


def _sanitize(text: str) -> str:
    text = _transliterate(text)
    text = re.sub(r"[^A-Za-z0-9._-]+", "_", text)
    text = re.sub(r"_+", "_", text).strip("_")
    return text or "item"


def ascii_name(name: str) -> str:
    """Return an ASCII, space-free version of a single path component."""
    path = Path(name)
    suffix = path.suffix
    stem = path.stem
    hidden = stem.startswith(".")

    clean_stem = OVERRIDES.get(stem, _sanitize(stem.lstrip(".")))
    if hidden:
        clean_stem = "." + clean_stem

    if not suffix:
        return clean_stem

    clean_suffix = _sanitize(suffix.lstrip("."))
    return f"{clean_stem}.{clean_suffix}" if clean_suffix else clean_stem


def needs_rename(name: str) -> bool:
    return ascii_name(name) != name


def _split_name(name: str) -> tuple[str, str]:
    path = Path(name)
    return path.stem, path.suffix


def build_plan(data_dir: Path) -> dict[Path, str]:
    """Map every path that needs renaming to its new basename."""
    plan: dict[Path, str] = {}
    # Bottom-up so that children are handled before their parent directory.
    for dirpath, _dirnames, _filenames in os_walk(data_dir):
        parent = Path(dirpath)
        entries = [
            entry
            for entry in parent.iterdir()
            if entry.name != "__pycache__" and not entry.name.endswith(".pyc")
        ]
        # Reserve names that are already clean first, so a transliterated name
        # cannot steal an existing file's name.
        entries.sort(key=lambda entry: (needs_rename(entry.name), entry.name.casefold()))

        used: set[str] = set()
        for entry in entries:
            candidate = ascii_name(entry.name)
            if candidate != entry.name:
                stem, suffix = _split_name(candidate)
                index = 2
                while candidate.casefold() in used:
                    candidate = f"{stem}_{index}{suffix}"
                    index += 1
            used.add(candidate.casefold())
            if candidate != entry.name:
                plan[entry] = candidate
    return plan


def os_walk(data_dir: Path):
    """Yield (dirpath, dirnames, filenames) deepest-first."""
    stack = [data_dir]
    order: list[Path] = []
    while stack:
        current = stack.pop()
        order.append(current)
        stack.extend(path for path in current.iterdir() if path.is_dir())
    for path in reversed(order):
        dirs = [child.name for child in path.iterdir() if child.is_dir()]
        files = [child.name for child in path.iterdir() if child.is_file()]
        yield str(path), dirs, files


def apply_plan(plan: dict[Path, str]) -> None:
    # Deepest paths first: renaming a child never invalidates its parent's path.
    for old_path, new_name in sorted(plan.items(), key=lambda item: len(item[0].parts), reverse=True):
        new_path = old_path.with_name(new_name)
        if old_path.exists():
            old_path.rename(new_path)


def map_relative(base: Path, relative: str, plan: dict[Path, str]) -> str:
    """Apply the rename plan to a path relative to *base*."""
    current = base
    parts: list[str] = []
    for part in Path(relative).parts:
        old = current / part
        parts.append(plan.get(old, part))
        current = old
    return "/".join(parts)


def update_curricula(plan: dict[Path, str]) -> list[Path]:
    changed: list[Path] = []
    for curriculum_path in sorted(CURRICULUM_DIR.glob("*.json")):
        data = json.loads(curriculum_path.read_text(encoding="utf-8"))
        src = data.get("src")
        dst = data.get("dst")
        if not src or not dst:
            continue

        courses_base = DATA / "cours" / f"{src}_{dst}"
        exercises_base = DATA / "exercises" / f"{src}_{dst}"
        updated = False
        for unit in data.get("units", []):
            for lesson in unit.get("lessons", []):
                course = lesson.get("course")
                exercises = lesson.get("exercises")
                if course:
                    new_course = map_relative(courses_base, course, plan)
                    if new_course != course:
                        lesson["course"] = new_course
                        updated = True
                if exercises:
                    new_exercises = map_relative(exercises_base, exercises, plan)
                    if new_exercises != exercises:
                        lesson["exercises"] = new_exercises
                        updated = True

        if updated:
            with curriculum_path.open("w", encoding="utf-8", newline="\n") as handle:
                json.dump(data, handle, ensure_ascii=False, indent="\t")
                handle.write("\n")
            changed.append(curriculum_path)
    return changed


def update_generator(plan: dict[Path, str]) -> bool:
    """Keep tools/build_fr_de_content.py in sync with the new paths."""
    generator = ROOT / "tools" / "build_fr_de_content.py"
    if not generator.exists():
        return False

    source = generator.read_text(encoding="utf-8")
    courses_base = DATA / "cours" / "fr_de"

    def replace(match: re.Match[str]) -> str:
        relative = match.group(1)
        new_relative = map_relative(courses_base, relative, plan)
        return f'"course": "{new_relative}"'

    updated = re.sub(r'"course": "([^"]+)"', replace, source)
    if updated != source:
        generator.write_text(updated, encoding="utf-8", newline="\n")
        return True
    return False


def main(argv: list[str] | None = None) -> int:
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")

    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true", help="perform the renames")
    args = parser.parse_args(argv)

    if unidecode is None:
        print("warning: unidecode is not installed; non-Latin names will be dropped")
        print("         install it with: python -m pip install unidecode")

    plan = build_plan(DATA)
    if not plan:
        print("All data paths are already ASCII.")
        return 0

    for old_path, new_name in sorted(plan.items()):
        print(f"{old_path.relative_to(ROOT)} -> {new_name}")

    print(f"\n{len(plan)} path(s) to rename.")
    if not args.apply:
        print("Dry run. Re-run with --apply to rename.")
        return 0

    apply_plan(plan)
    changed = update_curricula(plan)
    generator_updated = update_generator(plan)
    print(f"Renamed {len(plan)} path(s).")
    print(f"Updated {len(changed)} curriculum file(s).")
    if generator_updated:
        print("Updated tools/build_fr_de_content.py.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
