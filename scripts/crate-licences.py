#!/usr/bin/env python3
"""Writes assets/licences/crates.txt, the licences of the crates in
rust/Cargo.lock, for the app's Licences page.

  (cd rust && cargo fetch --locked) && python3 scripts/crate-licences.py

Run it after the lock file changes; scripts/check.sh fails while the file is
out of date. All crates are in it, those only used while building too.

  python3 scripts/crate-licences.py <folder>

Writes assets/licences/livekit_ffi.txt instead, the licences inside the library
that the Dart package livekit_ffi downloads. The folder holds the source it was
built from (docs/releasing.md).
"""

import os
import re
import subprocess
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


def texts(name, version, source, crates, standard):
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
            yield from texts("error-code", *crates["error-code"], crates, standard)
        elif licence in standard:
            yield standard[licence].read_text()
        else:
            sys.exit(f"{name} {version} comes without the text of {licence}")
    for file in files:
        yield file.read_text(errors="replace")


def sections(crates, standard={}):
    by_name = {name: rest for name, *rest in crates}

    # One text and everyone who has it, as Flutter does with Dart packages.
    entries = {}
    for name, version, source in crates:
        for text in texts(name, version, source, by_name, standard):
            text = "\n".join(line.rstrip() for line in text.splitlines()).strip("\n")
            if SEPARATOR in f"\n{text}\n":
                sys.exit(f"{name} {version}: a licence has the line that divides licences")
            _, names = entries.setdefault(" ".join(text.split()), (text, []))
            if f"{name} {version}" not in names:
                names.append(f"{name} {version}")
    return ["\n".join(names) + "\n\n" + text for text, names in entries.values()]


def locked(lock):
    return re.findall(r'^name = "(.+)"\nversion = "(.+)"\nsource = "(.+)"$', lock.read_text(), re.M)


def livekit_ffi(source):
    manifest = source / "livekit-ffi/Cargo.toml"
    text = manifest.read_text()
    version = re.search(r'^version = "(.+)"', text, re.M)[1]
    features = ",".join(re.findall(r'"(.+?)"', re.search(r"^dart = .*features = \[(.*?)\]", text, re.M)[1]))
    # Downloads the crates too. Outside the folder, whose Rust version isn't needed.
    tree = subprocess.run(
        ["cargo", "tree", "--locked", "--manifest-path", manifest, "--no-default-features", "--features", features]
        + ["--target", "all", "--edges", "normal", "--prefix", "none", "--format", "{p}"],
        cwd=ROOT,
        check=True,
        text=True,
        stdout=subprocess.PIPE,
    ).stdout
    used = {tuple(line.split()[:2]) for line in tree.splitlines()}
    crates = [crate for crate in locked(source / "Cargo.lock") if (crate[0], "v" + crate[1]) in used]
    # For crates without a text of their own. The Dart package dbus has the MPL's.
    pub = Path(os.environ.get("PUB_CACHE") or Path.home() / ".pub-cache")
    standard = {
        "Apache-2.0": source / "LICENSE",
        "MPL-2.0": next(pub.glob("hosted/pub.dev/dbus-*/LICENSE")),
    }
    head = f"""livekit_ffi

Wisetalk carries livekit_ffi {version}, a part of LiveKit written in Rust, as a shared library built by LiveKit and unchanged by us. Source:
https://github.com/livekit/rust-sdks/tree/livekit-ffi/v{version}

The crates inside it are listed on this page under their own names, each with its version. Their sources are on https://crates.io, those under the Mozilla Public License (uniffi) too.

{(source / "NOTICE").read_text().strip()}"""
    (TEXTS / "livekit_ffi.txt").write_text(SEPARATOR.join([head, *sections(crates, standard)]) + "\n")


def main():
    if len(sys.argv) > 1:
        livekit_ffi(Path(sys.argv[1]).resolve())
    else:
        (TEXTS / "crates.txt").write_text(SEPARATOR.join(sections(locked(ROOT / "rust/Cargo.lock"))) + "\n")


if __name__ == "__main__":
    main()
