#!/usr/bin/env python3
"""Fails on a Dart package whose licence rust/deny.toml does not allow.

  scripts/dart-licences.py

Run it after `flutter pub get`: it reads the packages of pubspec.lock where
that put them. Pub has no field for a licence, so the text tells which it is.
"""

import json
import re
import sys
from pathlib import Path
from urllib.parse import unquote, urljoin, urlparse

ROOT = Path(__file__).resolve().parent.parent

# Packages outside the list: the licences found there, and why they are fine.
# None stands for any.
EXCEPTIONS = {
    "asn1lib": ({"BSD-2-Clause"}, "asks for less than BSD-3-Clause, which is allowed"),
    "dbus": ({"MPL-2.0"}, "used unmodified; its source is on pub.dev"),
    "nm": ({"MPL-2.0"}, "used unmodified; its source is on pub.dev"),
    "sky_engine": (None, "Flutter's engine, with the licences of all its parts in one file"),
    "timezone": ({"BSD-2-Clause"}, "asks for less than BSD-3-Clause, which is allowed"),
}

# What only this licence says, in lower case with single spaces.
PHRASES = {
    "Apache-2.0": r"apache license,? version 2\.0",
    "MIT": r"hereby granted, free of charge, to any person obtaining a copy",
    "BSL-1.0": r"boost software license",
    "ISC": r"permission to use, copy, modify, and(/or)? distribute this software for any",
    "Zlib": r"altered source versions must be plainly marked",
    "Unlicense": r"released into the public domain",
    "BSD-4-Clause": r"all advertising materials mentioning",
    "MPL-2.0": r"mozilla public license,? version 2\.0",
    "GPL": r"gnu (affero |lesser |library )?general public license",
}


def licences(text):
    text = " ".join(text.lower().split())
    found = {name for name, phrase in PHRASES.items() if re.search(phrase, text)}
    if "redistributions of source code must retain" in text and "BSD-4-Clause" not in found:
        found.add("BSD-3-Clause" if "endorse or promote" in text else "BSD-2-Clause")
    # The MPL names the GPL as a licence its code may be combined with.
    if "MPL-2.0" in found:
        found.discard("GPL")
    return found or {"unknown"}


def main():
    deny = (ROOT / "rust/deny.toml").read_text()
    allowed = set(re.findall(r'"(.+?)"', re.search(r"^allow = \[(.*?)^\]", deny, re.M | re.S)[1]))

    lock = (ROOT / "pubspec.lock").read_text().split("\npackages:\n")[1].split("\nsdks:\n")[0]
    packages = dict(re.findall(r"^  (\w+):\n(?:    .*\n)*?    source: (\w+)$", lock, re.M))
    if len(packages) != len(re.findall(r"^  \w", lock, re.M)):
        sys.exit("pubspec.lock looks different from what this script reads")

    config = ROOT / ".dart_tool/package_config.json"
    roots = {
        package["name"]: Path(unquote(urlparse(urljoin(config.as_uri(), package["rootUri"])).path))
        for package in json.loads(config.read_text())["packages"]
    }

    problems = [f"{name}: has an exception but is not in pubspec.lock" for name in EXCEPTIONS if name not in packages]
    for name, source in packages.items():
        file = roots[name] / "LICENSE"
        # Flutter's own packages share the licence of its repository.
        if source == "sdk" and not file.exists():
            file = roots[name].parent.parent / "LICENSE"
        found = {"no LICENSE file"}
        if file.exists():
            # One file may hold several, divided the way Flutter reads them.
            parts = file.read_text(errors="replace").split("\n" + "-" * 80 + "\n")
            found = set().union(*map(licences, parts))
        expected, _ = EXCEPTIONS.get(name, (set(), ""))
        if expected is not None and not found <= allowed | expected:
            problems.append(f"{name}: {', '.join(sorted(found - allowed - expected))}")
    if problems:
        sys.exit(
            "Licences of Dart packages, allowed in rust/deny.toml or in EXCEPTIONS of "
            "scripts/dart-licences.py:\n  " + "\n  ".join(problems)
        )
    print(f"The licences of {len(packages)} Dart packages are allowed.")


if __name__ == "__main__":
    main()
