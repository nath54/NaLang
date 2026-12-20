#!/usr/bin/env python3
"""Publish the current NaLang version as a GitHub release.

By default this script:
- reads the version from ``project.godot``;
- finds the GitHub owner/repository from ``git remote origin``;
- reads the release notes from ``build/release-notes-<version>.md``;
- creates (or updates) the GitHub release for tag ``v<version>``;
- uploads the Windows, Linux, Android APK/AAB and SHA-256 files.

Authentication is resolved in this order:
1. ``GH_TOKEN`` or ``GITHUB_TOKEN`` environment variable;
2. GitHub CLI (``gh auth token``) if available;
3. ``git credential fill`` for https://github.com;
4. on Windows, the generic credential stored by Git Credential Manager under
   ``git:https://github.com``.

The token is kept in memory only and is never printed.

Usage:
    python tools/publish_release.py
    python tools/publish_release.py --dry-run
    python tools/publish_release.py --replace-assets
"""

from __future__ import annotations

import argparse
import ctypes
import http.client
import json
import os
import re
import shutil
import subprocess
import sys
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PROJECT_PATH = ROOT / "project.godot"
API_URL = "https://api.github.com"
API_VERSION = "2022-11-28"


def read_version() -> str:
    text = PROJECT_PATH.read_text(encoding="utf-8")
    match = re.search(r'^config/version="([^"]+)"', text, re.MULTILINE)
    if not match:
        raise RuntimeError("could not read config/version from project.godot")
    return match.group(1)


def detect_repo(explicit: str | None) -> tuple[str, str]:
    if explicit:
        parts = explicit.strip().split("/")
        if len(parts) == 2 and all(parts):
            return parts[0], parts[1]
        raise RuntimeError("--repo must be in owner/repo format")
    result = subprocess.run(
        ["git", "remote", "get-url", "origin"],
        cwd=ROOT,
        text=True,
        capture_output=True,
    )
    if result.returncode != 0:
        raise RuntimeError("could not read git remote origin; pass --repo owner/repo")
    url = result.stdout.strip()
    match = re.search(r"github\.com[:/]([^/]+)/([^/.]+)(?:\.git)?$", url)
    if not match:
        raise RuntimeError(f"unsupported origin URL: {url}")
    return match.group(1), match.group(2)


def _read_git_credential() -> str:
    try:
        result = subprocess.run(
            ["git", "credential", "fill"],
            cwd=ROOT,
            input="protocol=https\nhost=github.com\n\n",
            text=True,
            capture_output=True,
            timeout=20,
            env={**os.environ, "GIT_TERMINAL_PROMPT": "0"},
        )
    except Exception:
        return ""
    if result.returncode != 0:
        return ""
    for line in result.stdout.splitlines():
        if line.startswith("password="):
            return line.split("=", 1)[1].strip()
    return ""


def _read_windows_git_credential() -> str:
    if sys.platform != "win32":
        return ""

    class FILETIME(ctypes.Structure):
        _fields_ = [
            ("dwLowDateTime", ctypes.c_uint32),
            ("dwHighDateTime", ctypes.c_uint32),
        ]

    class CREDENTIAL(ctypes.Structure):
        _fields_ = [
            ("Flags", ctypes.c_uint32),
            ("Type", ctypes.c_uint32),
            ("TargetName", ctypes.c_wchar_p),
            ("Comment", ctypes.c_wchar_p),
            ("LastWritten", FILETIME),
            ("CredentialBlobSize", ctypes.c_uint32),
            ("CredentialBlob", ctypes.POINTER(ctypes.c_ubyte)),
            ("Persist", ctypes.c_uint32),
            ("AttributeCount", ctypes.c_uint32),
            ("Attributes", ctypes.c_void_p),
            ("TargetAlias", ctypes.c_wchar_p),
            ("UserName", ctypes.c_wchar_p),
        ]

    advapi32 = ctypes.windll.advapi32
    advapi32.CredReadW.argtypes = [
        ctypes.c_wchar_p,
        ctypes.c_uint32,
        ctypes.c_uint32,
        ctypes.POINTER(ctypes.POINTER(CREDENTIAL)),
    ]
    advapi32.CredReadW.restype = ctypes.c_int
    advapi32.CredFree.argtypes = [ctypes.c_void_p]

    for target in ("git:https://github.com", "git:https://www.github.com"):
        credential_ptr = ctypes.POINTER(CREDENTIAL)()
        if not advapi32.CredReadW(target, 1, 0, ctypes.byref(credential_ptr)):
            continue
        try:
            credential = credential_ptr.contents
            raw = ctypes.string_at(
                credential.CredentialBlob,
                credential.CredentialBlobSize,
            )
        finally:
            advapi32.CredFree(credential_ptr)
        if not raw:
            continue
        for encoding in ("utf-16-le", "utf-8"):
            try:
                value = raw.decode(encoding).strip("\x00 \t\r\n")
            except UnicodeDecodeError:
                continue
            if value:
                return value
    return ""


def resolve_token() -> str:
    for name in ("GH_TOKEN", "GITHUB_TOKEN"):
        value = os.environ.get(name, "").strip()
        if value:
            return value
    gh = shutil.which("gh")
    if gh:
        try:
            result = subprocess.run(
                [gh, "auth", "token"],
                cwd=ROOT,
                text=True,
                capture_output=True,
                timeout=20,
            )
            if result.returncode == 0 and result.stdout.strip():
                return result.stdout.strip()
        except Exception:
            pass
    value = _read_git_credential()
    if value:
        return value
    return _read_windows_git_credential()


def _headers(token: str, content_type: str | None = None) -> dict[str, str]:
    headers = {
        "Authorization": f"Bearer {token}",
        "Accept": "application/vnd.github+json",
        "X-GitHub-Api-Version": API_VERSION,
        "User-Agent": "NaLang-release-publisher",
    }
    if content_type:
        headers["Content-Type"] = content_type
    return headers


def api_call(
    method: str,
    url: str,
    token: str,
    payload: dict | None = None,
) -> tuple[int, object]:
    data = None
    content_type = None
    if payload is not None:
        data = json.dumps(payload).encode("utf-8")
        content_type = "application/json"
    request = urllib.request.Request(
        url,
        data=data,
        headers=_headers(token, content_type),
        method=method,
    )
    try:
        with urllib.request.urlopen(request, timeout=120) as response:
            raw = response.read()
            parsed: object = {}
            if raw:
                try:
                    parsed = json.loads(raw.decode("utf-8"))
                except json.JSONDecodeError:
                    parsed = raw.decode("utf-8", errors="replace")
            return response.status, parsed
    except urllib.error.HTTPError as error:
        raw = error.read().decode("utf-8", errors="replace")
        try:
            parsed = json.loads(raw)
        except json.JSONDecodeError:
            parsed = raw
        return error.code, parsed


def upload_asset(
    upload_url: str,
    token: str,
    file_path: Path,
) -> tuple[int, object]:
    upload_base = upload_url.split("{", 1)[0]
    query = urllib.parse.urlencode({"name": file_path.name})
    parsed = urllib.parse.urlparse(f"{upload_base}?{query}")
    size = file_path.stat().st_size
    connection = http.client.HTTPSConnection(parsed.hostname, timeout=600)
    path = parsed.path + (f"?{parsed.query}" if parsed.query else "")
    try:
        connection.putrequest("POST", path)
        headers = _headers(token, "application/octet-stream")
        headers["Content-Length"] = str(size)
        for key, value in headers.items():
            connection.putheader(key, value)
        connection.endheaders()
        with file_path.open("rb") as handle:
            while True:
                chunk = handle.read(1024 * 1024)
                if not chunk:
                    break
                connection.send(chunk)
        response = connection.getresponse()
        raw = response.read().decode("utf-8", errors="replace")
        try:
            parsed_response: object = json.loads(raw)
        except json.JSONDecodeError:
            parsed_response = raw
        return response.status, parsed_response
    finally:
        connection.close()


def release_assets(version: str) -> list[Path]:
    return [
        ROOT / "build" / "windows" / "NaLang.exe",
        ROOT / "build" / "linux" / "NaLang.x86_64",
        ROOT / "build" / "android" / "NaLang.apk",
        ROOT / "build" / "android" / "NaLang.aab",
        ROOT / "build" / f"SHA256SUMS-{version}.txt",
    ]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--version", default=None)
    parser.add_argument("--repo", default=None, help="owner/repo")
    parser.add_argument("--tag", default=None)
    parser.add_argument("--notes-file", default=None)
    parser.add_argument("--dry-run", action="store_true")
    parser.add_argument(
        "--replace-assets",
        action="store_true",
        help="delete existing release assets with the same names before upload",
    )
    args = parser.parse_args()

    version = args.version or read_version()
    tag = args.tag or f"v{version}"
    owner, repo = detect_repo(args.repo)
    notes_path = (
        Path(args.notes_file)
        if args.notes_file
        else ROOT / "build" / f"release-notes-{version}.md"
    )
    if not notes_path.is_file():
        raise RuntimeError(f"release notes not found: {notes_path}")
    assets = release_assets(version)
    missing = [path for path in assets if not path.is_file()]
    if missing:
        raise RuntimeError(
            "missing export(s): " + ", ".join(str(path) for path in missing)
        )
    body = notes_path.read_text(encoding="utf-8")
    print(f"Repository: {owner}/{repo}")
    print(f"Version: {version} (tag {tag})")
    print(f"Release notes: {notes_path.relative_to(ROOT)}")
    for asset in assets:
        print(f"  asset: {asset.relative_to(ROOT)} ({asset.stat().st_size} bytes)")
    if args.dry_run:
        print("Dry run: release not created and no asset uploaded.")
        return 0

    token = resolve_token()
    if not token:
        raise RuntimeError(
            "no GitHub token found (set GH_TOKEN/GITHUB_TOKEN or authenticate Git Credential Manager / gh)"
        )
    status, user = api_call("GET", f"{API_URL}/user", token)
    if status != 200 or not isinstance(user, dict):
        raise RuntimeError(f"GitHub authentication failed ({status}): {user}")
    print(f"Authenticated as: {user.get('login', '?')}")

    release_url = f"{API_URL}/repos/{owner}/{repo}/releases"
    status, existing = api_call(
        "GET",
        f"{release_url}/tags/{urllib.parse.quote(tag, safe='')}",
        token,
    )
    release_payload = {
        "tag_name": tag,
        "target_commitish": "main",
        "name": f"NaLang {version}",
        "body": body,
        "draft": False,
        "prerelease": False,
        "make_latest": "true",
    }
    if status == 200 and isinstance(existing, dict):
        release = existing
        release_id = int(release["id"])
        print(f"Release already exists (id {release_id}); updating notes")
        update_status, updated = api_call(
            "PATCH",
            f"{release_url}/{release_id}",
            token,
            {"name": release_payload["name"], "body": body},
        )
        if update_status != 200:
            raise RuntimeError(f"failed to update release ({update_status}): {updated}")
        release = updated if isinstance(updated, dict) else release
    elif status == 404:
        create_status, created = api_call("POST", release_url, token, release_payload)
        if create_status not in (200, 201) or not isinstance(created, dict):
            raise RuntimeError(
                f"failed to create release ({create_status}): {created}"
            )
        release = created
        release_id = int(release["id"])
        print(f"Created release id {release_id}")
    else:
        raise RuntimeError(f"failed to look up release ({status}): {existing}")

    assets_status, raw_assets = api_call(
        "GET",
        f"{release_url}/{release_id}/assets?per_page=100",
        token,
    )
    existing_assets: dict[str, int] = {}
    if assets_status == 200 and isinstance(raw_assets, list):
        for raw_asset in raw_assets:
            if isinstance(raw_asset, dict):
                existing_assets[str(raw_asset.get("name", ""))] = int(
                    raw_asset.get("id", 0)
                )

    upload_url = str(release.get("upload_url", ""))
    if not upload_url:
        raise RuntimeError("release response has no upload_url")

    for asset in assets:
        if asset.name in existing_assets:
            if not args.replace_assets:
                print(f"Skipping existing asset: {asset.name}")
                continue
            asset_id = existing_assets[asset.name]
            delete_status, deleted = api_call(
                "DELETE",
                f"{API_URL}/repos/{owner}/{repo}/releases/assets/{asset_id}",
                token,
            )
            if delete_status not in (200, 204):
                raise RuntimeError(
                    f"failed to delete old asset {asset.name} ({delete_status}): {deleted}"
                )
            print(f"Deleted old asset: {asset.name}")
        print(f"Uploading {asset.name} ...", flush=True)
        upload_status, upload_result = upload_asset(upload_url, token, asset)
        if upload_status not in (200, 201):
            raise RuntimeError(
                f"failed to upload {asset.name} ({upload_status}): {upload_result}"
            )
        print(f"  uploaded: {asset.name}")

    print(f"Release published: https://github.com/{owner}/{repo}/releases/tag/{tag}")
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except RuntimeError as error:
        print(f"ERROR: {error}", file=sys.stderr)
        raise SystemExit(1)
