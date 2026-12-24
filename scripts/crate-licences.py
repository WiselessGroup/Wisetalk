#!/usr/bin/env python3
"""Writes assets/licences/crates.txt, the licences of the crates in
rust/Cargo.lock, for the app's Licences page.

  (cd rust && cargo fetch --locked) && python3 scripts/crate-licences.py

Run it after the lock file changes; scripts/check.sh fails while the file is
out of date. All crates are in it, those only used while building too.

assets/licences/libwebrtc.txt is written by hand, so this only fails when it
speaks of another version than the one the app ships.
"""

import os
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TEXTS = ROOT / "assets/licences"
CARGO = Path(os.environ.get("CARGO_HOME") or Path.home() / ".cargo")

# What Flutter puts between licences (see LicenseCollector in flutter_tools).
SEPARATOR = "\n" + "-" * 80 + "\n"

LICENCE_FILE = re.compile(r"(un)?licen[cs]e|copying|copyright|notice", re.I)

# For crates published without the text: all of them offer MIT, or are
# clipboard-win, whose text is the one of error-code by the same author.
MIT = """MIT License

Copyright (c) {authors}

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE."""


def folder(name, version, source):
    if source.startswith("registry+"):
        found = CARGO.glob(f"registry/src/*/{name}-{version}")
    else:
        found = CARGO.glob(f"git/checkouts/*/{source.rpartition('#')[2][:7]}*")
    return next(found, None) or sys.exit(f"{name} {version} isn't in {CARGO}: run cargo fetch --locked in rust/")


def licence_files(crate):
    for path in sorted(crate.rglob("*")):
        inside = path.relative_to(crate).parts
        if (
            LICENCE_FILE.match(path.name)
            and path.suffix not in (".rs", ".spdx")
            and not {"tests", "assets"} & set(inside)
            and path.is_file()
        ):
            yield path


def texts(name, version, source, crates):
    crate = folder(name, version, source)
    files = list(licence_files(crate))
    if not any(file.parent == crate for file in files):
        manifest = (crate / "Cargo.toml").read_text()
        licence = re.search(r'^license = "(.+)"', manifest, re.M)[1]
        if "MIT" in licence:
            authors = re.search(r"^authors = \[(.*?)\]", manifest, re.M | re.S)
            names = re.findall(r'"(.+?)(?: <.*?>)?"', authors[1]) if authors else []
            yield MIT.format(authors=", ".join(names) or f"the authors of {name}")
        elif licence == "BSL-1.0":
            yield from texts("error-code", *crates["error-code"], crates)
        else:
            sys.exit(f"{name} {version} comes without the text of {licence}")
    for file in files:
        yield file.read_text(errors="replace")


def check_libwebrtc():
    shipped = [
        re.search(r'set\(_version "(.+)"\)', (ROOT / "cmake/libwebrtc.cmake").read_text())[1],
        re.search(r"io\.github\.webrtc-sdk:android:([\d.]+)", (ROOT / "android/app/build.gradle.kts").read_text())[1],
    ]
    text = (TEXTS / "libwebrtc.txt").read_text()
    for version in shipped:
        if not re.search(re.escape(version) + r"(?!\.?\d)", text):
            sys.exit(f"assets/licences/libwebrtc.txt says nothing of {version}: see docs/releasing.md")


def main():
    lock = (ROOT / "rust/Cargo.lock").read_text()
    crates = re.findall(r'^name = "(.+)"\nversion = "(.+)"\nsource = "(.+)"$', lock, re.M)
    by_name = {name: rest for name, *rest in crates}

    # One text and everyone who has it, as Flutter does with Dart packages.
    entries = {}
    for name, version, source in crates:
        for text in texts(name, version, source, by_name):
            text = "\n".join(line.rstrip() for line in text.splitlines()).strip("\n")
            if SEPARATOR in f"\n{text}\n":
                sys.exit(f"{name} {version}: a licence has the line that divides licences")
            _, names = entries.setdefault(" ".join(text.split()), (text, []))
            if f"{name} {version}" not in names:
                names.append(f"{name} {version}")
    sections = ("\n".join(names) + "\n\n" + text for text, names in entries.values())
    (TEXTS / "crates.txt").write_text(SEPARATOR.join(sections) + "\n")
    check_libwebrtc()


if __name__ == "__main__":
    main()
