#!/usr/bin/env python3
"""Create a signed GitHub release for Kaspium Wallet.

Uploads the release APK and AAB with the GitHub REST API. The token is read
from an environment variable so it is never written to disk or printed.

Usage:
    GITHUB_TOKEN=... python scripts/create_github_release.py --tag v1.3.1 --name "Kaspium Wallet v1.3.1"
"""

from __future__ import annotations

import argparse
import json
import os
import mimetypes
import sys
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

REPO = "karyalangitdigital/kaspa-wallet"
API = "https://api.github.com"


def api(path: str, token: str, method: str = "GET", payload: dict | None = None):
    data = None
    headers = {
        "Authorization": f"Bearer {token}",
        "Accept": "application/vnd.github+json",
        "X-GitHub-Api-Version": "2022-11-28",
        "User-Agent": "kaspium-release-script",
    }
    if payload is not None:
        data = json.dumps(payload).encode()
        headers["Content-Type"] = "application/json"
    request = urllib.request.Request(f"{API}{path}", data=data, headers=headers, method=method)
    with urllib.request.urlopen(request, timeout=60) as response:
        body = response.read()
    return json.loads(body) if body else {}


def upload_asset(upload_url: str, path: Path, token: str) -> None:
    name = path.name
    content_type = mimetypes.guess_type(name)[0] or "application/octet-stream"
    size = path.stat().st_size
    url = f"{upload_url.replace('{?name,label}', '')}?name={urllib.parse.quote(name)}"
    headers = {
        "Authorization": f"Bearer {token}",
        "Accept": "application/vnd.github+json",
        "Content-Type": content_type,
        "Content-Length": str(size),
        "User-Agent": "kaspium-release-script",
    }
    with path.open("rb") as handle:
        request = urllib.request.Request(url, data=handle, headers=headers, method="POST")
        with urllib.request.urlopen(request, timeout=600) as response:
            result = json.loads(response.read())
    print(f"  uploaded {name} ({size / 1024 / 1024:.1f} MiB) -> {result.get('browser_download_url')}")


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--tag", required=True)
    parser.add_argument("--name", required=True)
    parser.add_argument("--body-file", type=Path)
    parser.add_argument("--apk", type=Path, default=Path("build/app/outputs/flutter-apk/app-release.apk"))
    parser.add_argument("--aab", type=Path, default=Path("build/app/outputs/bundle/release/app-release.aab"))
    parser.add_argument("--dry-run", action="store_true")
    args = parser.parse_args()

    token = os.environ.get("GITHUB_TOKEN")
    if not token and not args.dry_run:
        print("error: GITHUB_TOKEN is not set", file=sys.stderr)
        return 2

    for artifact in (args.apk, args.aab):
        if not artifact.is_file():
            print(f"error: missing artifact {artifact}", file=sys.stderr)
            return 2

    body = args.body_file.read_text(encoding="utf-8") if args.body_file else f"Release {args.tag}"

    if args.dry_run:
        print(f"would release {args.tag}: {args.apk} + {args.aab}")
        return 0

    try:
        existing = api(f"/repos/{REPO}/releases/tags/{args.tag}", token)
    except urllib.error.HTTPError as error:
        if error.code != 404:
            raise
        existing = None

    if existing:
        print(f"release {args.tag} already exists ({existing['html_url']}); uploading assets only")
        release = existing
    else:
        release = api(
            f"/repos/{REPO}/releases",
            token,
            method="POST",
            payload={
                "tag_name": args.tag,
                "name": args.name,
                "body": body,
                "draft": False,
                "prerelease": "-" in args.tag,
            },
        )
        print(f"created release {release['html_url']}")

    already = {asset["name"] for asset in release.get("assets", [])}
    for artifact in (args.apk, args.aab):
        if artifact.name in already:
            print(f"  {artifact.name} already attached, skipping")
            continue
        upload_asset(release["upload_url"], artifact, token)

    print(f"done: {release['html_url']}")
    return 0


if __name__ == "__main__":
    sys.exit(main())