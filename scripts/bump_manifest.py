#!/usr/bin/env python3
"""Bump semver in Home Assistant manifest.json (version line only)."""

from __future__ import annotations

import re
import sys
from pathlib import Path


def main() -> None:
    if len(sys.argv) != 3:
        print(f"usage: {sys.argv[0]} <manifest.json> patch|minor|major", file=sys.stderr)
        sys.exit(2)
    path = Path(sys.argv[1])
    part = sys.argv[2].lower()
    if part not in {"patch", "minor", "major"}:
        print("bump must be patch, minor, or major", file=sys.stderr)
        sys.exit(2)

    text = path.read_text(encoding="utf-8")
    match = re.search(r'"version":\s*"([^"]+)"', text)
    if not match:
        print("version key not found in manifest", file=sys.stderr)
        sys.exit(1)

    major, minor, patch = (int(x) for x in match.group(1).split(".")[:3])
    if part == "patch":
        patch += 1
    elif part == "minor":
        minor += 1
        patch = 0
    else:
        major += 1
        minor = patch = 0

    new_version = f"{major}.{minor}.{patch}"
    text = re.sub(
        r'"version":\s*"[^"]+"',
        f'"version": "{new_version}"',
        text,
        count=1,
    )
    path.write_text(text, encoding="utf-8")
    print(new_version)


if __name__ == "__main__":
    main()