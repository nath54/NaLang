#!/usr/bin/env python3
"""Run local checks before pushing a commit that may affect the webapp.

This script validates the Python/data tests, GDScript tests, headless boot,
and a real Web export bundle. It is intentionally dependency-free beyond the
same tools used by the project CI.

Usage:
    python tools/check_webapp.py --godot "D:/path/to/Godot_v4.7.2-stable_win64.exe"
    make check-webapp GODOT="D:/path/to/Godot_v4.7.2-stable_win64.exe"
"""

from __future__ import annotations

import argparse
import os
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
WEB_CHECK_DIR = ROOT / "build" / "web-check"
REQUIRED_WEB_FILES = ("index.html", "index.js", "index.wasm", "index.pck")


def find_godot(explicit: str | None) -> str:
    candidate = explicit or os.environ.get("GODOT") or shutil.which("godot") or shutil.which("godot4")
    if not candidate:
        raise RuntimeError("Godot executable not found; pass --godot PATH or set GODOT")
    return candidate


def run_step(name: str, command: list[str], allow_nonzero: bool = False) -> subprocess.CompletedProcess[str]:
    print(f"\n== {name} ==", flush=True)
    print(" ".join(command), flush=True)
    result = subprocess.run(command, cwd=ROOT, text=True, capture_output=True)
    if result.returncode != 0 and not allow_nonzero:
        print(result.stdout[-5000:], file=sys.stderr)
        print(result.stderr[-5000:], file=sys.stderr)
        raise RuntimeError(f"{name} failed (exit {result.returncode})")
    return result


def check_web_files() -> None:
    missing = [name for name in REQUIRED_WEB_FILES if not (WEB_CHECK_DIR / name).is_file()]
    if missing:
        raise RuntimeError("Web export is missing files: " + ", ".join(missing))
    empty = [
        name
        for name in REQUIRED_WEB_FILES
        if (WEB_CHECK_DIR / name).stat().st_size == 0
    ]
    if empty:
        raise RuntimeError("Web export has empty files: " + ", ".join(empty))
    index_html = (WEB_CHECK_DIR / "index.html").read_text(encoding="utf-8")
    if "index.js" not in index_html:
        raise RuntimeError("Web export index.html does not reference index.js")
    if '"experimentalVK":true' not in index_html:
        raise RuntimeError("Web export does not enable the touch virtual keyboard")
    if '"focusCanvas":true' not in index_html:
        raise RuntimeError("Web export does not focus the canvas on start")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--godot", help="Path to the Godot executable (or set GODOT).")
    parser.add_argument(
        "--skip-export",
        action="store_true",
        help="Skip the real Web export check (faster, but does not validate the bundle).",
    )
    args = parser.parse_args()
    godot = find_godot(args.godot)

    run_step("Python tests", [sys.executable, "-m", "pytest", "tests", "-q"])
    run_step("BBCode validation", [sys.executable, "data/verify_errors.py"])

    gdlint = shutil.which("gdlint")
    if gdlint:
        run_step("GDScript lint", [gdlint, "global", "pages", "tests"])
    else:
        print("\n== GDScript lint ==\nskipped (gdlint not installed)", flush=True)

    # Import twice: the first pass creates the import cache and registers
    # class_name scripts; the second pass settles it on a fresh checkout.
    run_step(
        "Godot import (pass 1)",
        [godot, "--headless", "--editor", "--quit-after", "5000", "--path", "."],
        allow_nonzero=True,
    )
    run_step(
        "Godot import (pass 2)",
        [godot, "--headless", "--editor", "--quit-after", "5000", "--path", "."],
        allow_nonzero=True,
    )
    run_step(
        "GDScript tests",
        [godot, "--headless", "--path", ".", "res://tests/test_runner.tscn"],
    )
    boot = run_step(
        "Headless boot smoke test",
        [godot, "--headless", "--path", ".", "--quit"],
        allow_nonzero=True,
    )
    boot_output = boot.stdout + "\n" + boot.stderr
    if "Failed loading scene" in boot_output:
        print(boot_output[-5000:], file=sys.stderr)
        raise RuntimeError("boot smoke test found a failed scene load")

    if not args.skip_export:
        shutil.rmtree(WEB_CHECK_DIR, ignore_errors=True)
        WEB_CHECK_DIR.mkdir(parents=True, exist_ok=True)
        run_step(
            "Web export",
            [
                godot,
                "--headless",
                "--path",
                ".",
                "--export-release",
                "Web",
                str(WEB_CHECK_DIR / "index.html"),
            ],
        )
        check_web_files()
        shutil.rmtree(WEB_CHECK_DIR, ignore_errors=True)

    print("\nAll local webapp checks passed.", flush=True)
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except RuntimeError as error:
        print(f"\nERROR: {error}", file=sys.stderr)
        raise SystemExit(1)
