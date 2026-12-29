#!/usr/bin/env python3
"""Fails on a Dart package whose licence rust/deny.toml does not allow, and
writes assets/licences/dart.txt for the app's Licences page: the notices in
the packages that Flutter leaves out, as it takes only their LICENSE.

  scripts/dart-licences.py

Run it after `flutter pub get`: it reads the packages of pubspec.lock where
that put them. Pub has no field for a licence, so the text tells which it is.
scripts/check.sh fails while dart.txt is out of date.

The libraries that packages download have their texts in libwebrtc.txt and
livekit_ffi.txt, so this only fails when those speak of another version than the
one the app ships.
"""

import json
import re
import sys
from pathlib import Path
from urllib.parse import unquote, urljoin, urlparse

ROOT = Path(__file__).resolve().parent.parent
TEXTS = ROOT / "assets/licences"

# What Flutter puts between licences (see LicenseCollector in flutter_tools).
SEPARATOR = "\n" + "-" * 80 + "\n"

# Pointy Castle's .html repeats its LICENSE.
NOTICE = re.compile(r"notice[^/]*|(third_party|licenses)/(.*/)?[^/]*(licen[cs]e|notice|copying)[^/]*(?<!\.html)", re.I)

# Packages outside the list: the licences found there, and why they are fine.
# None stands for any.
EXCEPTIONS = {
    "asn1lib": ({"BSD-2-Clause"}, "asks for less than BSD-3-Clause, which is allowed"),
    "dbus": ({"MPL-2.0"}, "used unmodified; its source is on pub.dev"),
    "nm": ({"MPL-2.0"}, "used unmodified; its source is on pub.dev"),
    "sky_engine": (None, "Flutter's engine, with the licences of all its parts in one file"),
    "timezone": ({"BSD-2-Clause"}, "asks for less than BSD-3-Clause, which is allowed"),
    "wiseless_icons": ({"CC-BY-NC-ND-4.0"}, "used by written permission of its author, fureunoir"),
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
    "CC-BY-NC-ND-4.0": r"attribution-noncommercial-noderivatives 4\.0 international",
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


def notices(name, package):
    for path in sorted(package.rglob("*")):
        file = path.relative_to(package).as_posix()
        # A build unpacks libwebrtc there; its texts are in libwebrtc.txt.
        if file.startswith("third_party/libwebrtc/"):
            continue
        if NOTICE.fullmatch(file) and path.is_file():
            text = "\n".join(line.rstrip() for line in path.read_text(errors="replace").splitlines()).strip("\n")
            if SEPARATOR in f"\n{text}\n":
                sys.exit(f"{path}: has the line that divides licences")
            yield f"{name}\n\n{text}"


def check_downloaded(flutter_webrtc, livekit_ffi):
    shipped = [
        # Linux and Windows, Android, macOS.
        ("libwebrtc.txt", flutter_webrtc / "third_party/libwebrtc_version.ini", r"binary_version *= *(\S+)"),
        ("libwebrtc.txt", flutter_webrtc / "android/build.gradle", r"io\.github\.webrtc-sdk:android:([\d.]+)"),
        ("libwebrtc.txt", flutter_webrtc / "macos/flutter_webrtc/Package.swift", r"/([\d.]+)/WebRTC\.xcframework\.zip"),
        ("livekit_ffi.txt", livekit_ffi / "hook/build.dart", r"_version = '(.+)'"),
    ]
    for name, file, pattern in shipped:
        version = re.search(pattern, file.read_text())
        if not version:
            sys.exit(f"{file} looks different from what this script reads")
        if not re.search(re.escape(version[1]) + r"(?!\.?\d)", (TEXTS / name).read_text()):
            sys.exit(f"assets/licences/{name} says nothing of {version[1]}: see docs/releasing.md")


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

    check_downloaded(roots["flutter_webrtc"], roots["livekit_ffi"])

    problems = [f"{name}: has an exception but is not in pubspec.lock" for name in EXCEPTIONS if name not in packages]
    for name, source in packages.items():
        file = roots[name] / "LICENSE"
        # Flutter's own packages share the licence of its repository.
        if source == "sdk" and not file.exists():
            file = roots[name].parent.parent / "LICENSE"
        found = {"no LICENSE file"}
        if file.exists():
            # One file may hold several, divided the way Flutter reads them.
            parts = file.read_text(errors="replace").split(SEPARATOR)
            found = set().union(*map(licences, parts))
        expected, _ = EXCEPTIONS.get(name, (set(), ""))
        if expected is not None and not found <= allowed | expected:
            problems.append(f"{name}: {', '.join(sorted(found - allowed - expected))}")
    if problems:
        sys.exit(
            "Licences of Dart packages, allowed in rust/deny.toml or in EXCEPTIONS of "
            "scripts/dart-licences.py:\n  " + "\n  ".join(problems)
        )
    hosted = sorted(name for name, source in packages.items() if source != "sdk")
    texts = [text for name in hosted for text in notices(name, roots[name])]
    (TEXTS / "dart.txt").write_text(SEPARATOR.join(texts) + "\n")
    print(f"The licences of {len(packages)} Dart packages are allowed.")


if __name__ == "__main__":
    main()
