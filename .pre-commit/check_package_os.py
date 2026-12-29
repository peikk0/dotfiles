#!/usr/bin/env python3
"""Each mise package has the `os` of its manager, without which mise would also
install the Homebrew ones on Linux."""

import sys
import tomllib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OS = {"pacman": "linux", "brew": "macos", "brew-cask": "macos"}


def main():
    config = tomllib.loads((ROOT / "mise/conf.d/packages.toml").read_text())
    status = 0
    for package, options in config["bootstrap"]["packages"].items():
        expected = OS.get(package.split(":")[0])
        if options.get("os") != expected:
            print(f'{package}: needs `os = "{expected}"`', file=sys.stderr)
            status = 1
    return status


if __name__ == "__main__":
    sys.exit(main())
