#!/usr/bin/env python3
"""A quick check that what a commit adds to the mise configs exists, installing
nothing: CI does the full install. Needs the network.

Only the names which HEAD does not have are looked up, to spare the APIs."""

import os
import shutil
import subprocess
import sys
import tempfile
import tomllib
import urllib.request
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def names(config):
    for tool in config.get("tools", {}):
        yield "tool", tool
    for package in config.get("bootstrap", {}).get("packages", {}):
        yield tuple(package.split(":", 1))


def declared():
    for path in (ROOT / "mise").rglob("*.toml"):
        yield from names(tomllib.loads(path.read_text()))


def committed():
    """The same, as of HEAD."""
    listing = run(
        "git", "ls-tree", "-r", "--name-only", "HEAD", "mise", cwd=ROOT, check=True
    )
    for path in listing.stdout.decode().splitlines():
        if path.endswith(".toml"):
            blob = run("git", "show", f"HEAD:{path}", cwd=ROOT, check=True)
            yield from names(tomllib.loads(blob.stdout.decode()))


def run(*command, **kwargs):
    return subprocess.run(command, capture_output=True, **kwargs)


def exists(kind, name, empty):
    if kind == "tool":
        # away from the configs of the repository, which mise could run
        env = os.environ | {"MISE_CONFIG_DIR": empty}
        out = run("mise", "ls-remote", name, cwd=empty, env=env)
        return bool(out.stdout.strip())
    if kind == "pacman":
        if not shutil.which("pacman"):
            return True
        return any(run("pacman", flag, name).returncode == 0 for flag in ("-Si", "-Sg"))
    api = {"brew": "formula", "brew-cask": "cask"}[kind]
    url = f"https://formulae.brew.sh/api/{api}/{name}.json"
    try:
        urllib.request.urlopen(urllib.request.Request(url, method="HEAD"), timeout=30)
    except OSError:
        return False
    return True


def main():
    with tempfile.TemporaryDirectory() as empty, ThreadPoolExecutor(8) as pool:
        entries = sorted(set(declared()) - set(committed()))
        found = pool.map(lambda e: exists(*e, empty), entries)
        missing = [e for e, ok in zip(entries, found) if not ok]
    for kind, name in missing:
        print(f"mise: no such {kind}: {name}", file=sys.stderr)
    return 1 if missing else 0


if __name__ == "__main__":
    sys.exit(main())
