#!/usr/bin/env python3
"""Export every preset from export_presets.cfg and write SHA-256 checksums.

Usage:
    python tools/export_all.py --godot "D:/Apps/Godot.../Godot_v4.2-stable_win64_console.exe"

The Android keystore environment file is read from
~/.config/NaLang/nalang-release.env when it exists.
"""

from __future__ import annotations

import argparse
import configparser
import hashlib
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
PRESETS_PATH = ROOT / "export_presets.cfg"
PROJECT_PATH = ROOT / "project.godot"
ENV_PATH = Path.home() / ".config" / "NaLang" / "nalang-release.env"


def load_env(path: Path) -> None:
    """Load simple KEY=value lines without printing any secret value."""
    if not path.is_file():
        return
    for raw_line in path.read_text(encoding="utf-8").splitlines():
        line = raw_line.strip()
        if not line or line.startswith("#"):
            continue
        if line.startswith("export "):
            line = line[len("export ") :]
        if "=" not in line:
            continue
        key, value = line.split("=", 1)
        key = key.strip()
        value = value.strip().strip('"').strip("'")
        if key:
            os.environ[key] = value


def read_presets() -> list[tuple[str, str]]:
    parser = configparser.ConfigParser(interpolation=None, strict=False)
    parser.read(PRESETS_PATH, encoding="utf-8")
    presets: list[tuple[str, str]] = []
    for section in parser.sections():
        if not re.fullmatch(r"preset\.\d+", section):
            continue
        name = parser.get(section, "name", fallback="").strip().strip('"')
        export_path = parser.get(section, "export_path", fallback="").strip().strip('"')
        if name and export_path:
            presets.append((name, export_path))
    return presets


def read_version() -> str:
    match = re.search(r'^config/version="([^"]+)"', PROJECT_PATH.read_text(encoding="utf-8"), re.MULTILINE)
    if not match:
        raise RuntimeError("could not read config/version from project.godot")
    return match.group(1)


def find_godot(explicit: str | None) -> str:
    candidate = explicit or os.environ.get("GODOT") or shutil.which("godot") or shutil.which("godot4")
    if not candidate:
        raise RuntimeError("Godot executable not found; pass --godot PATH or set GODOT")
    return candidate


def run_export(godot: str, name: str, export_path: str) -> None:
    target = ROOT / export_path
    target.parent.mkdir(parents=True, exist_ok=True)
    command = [
        godot,
        "--headless",
        "--path",
        str(ROOT),
        "--export-release",
        name,
        str(target),
    ]
    print(f"\n=== Exporting {name} -> {export_path} ===", flush=True)
    result = subprocess.run(command, cwd=ROOT, text=True, capture_output=True)
    if result.returncode != 0:
        print(result.stdout[-4000:], file=sys.stderr)
        print(result.stderr[-4000:], file=sys.stderr)
        raise RuntimeError(f"export failed for {name} (exit {result.returncode})")


def sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def write_checksums(paths: list[Path], version: str) -> Path:
    checksum_path = ROOT / "build" / f"SHA256SUMS-{version}.txt"
    lines = []
    for path in paths:
        relative = path.relative_to(ROOT).as_posix()
        lines.append(f"{sha256(path)} *{relative}")
    checksum_path.write_text("\n".join(lines) + "\n", encoding="utf-8")
    return checksum_path


def main() -> int:
    parser = argparse.ArgumentParser(description="Export all Godot presets and write checksums.")
    parser.add_argument("--godot", help="Path to the Godot executable (or set GODOT).")
    parser.add_argument("--dry-run", action="store_true", help="Print commands without running them.")
    args = parser.parse_args()

    load_env(ENV_PATH)
    godot = find_godot(args.godot)
    presets = read_presets()
    if not presets:
        raise RuntimeError(f"no presets found in {PRESETS_PATH}")
    version = read_version()

    print(f"Godot: {godot}")
    print(f"Version: {version}")
    for name, export_path in presets:
        if args.dry_run:
            print(f"[dry-run] {name} -> {export_path}")
        else:
            run_export(godot, name, export_path)

    if args.dry_run:
        return 0

    exported_paths = [ROOT / export_path for _, export_path in presets]
    missing = [path for path in exported_paths if not path.is_file()]
    if missing:
        raise RuntimeError("missing export(s): " + ", ".join(str(path) for path in missing))

    checksum_path = write_checksums(exported_paths, version)
    print(f"\nChecksums: {checksum_path.relative_to(ROOT)}")
    for path in exported_paths:
        print(f"  {path.relative_to(ROOT)} ({path.stat().st_size} bytes)")
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except RuntimeError as error:
        print(f"ERROR: {error}", file=sys.stderr)
        raise SystemExit(1)
