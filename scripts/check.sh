#!/bin/sh
# What has to pass before a push: the Rust bridge, the licences of the Dart
# packages, up-to-date texts of the licences we ship, bindings and
# translations, formatting, the analyzer and the tests. Runs here; the server
# builds nothing of the client.
set -eu
cd "$(dirname "$0")/.."

(
    cd rust
    cargo fmt --check
    cargo clippy --all-targets --locked -- -D warnings
    cargo test --locked
    # flutter test loads the library from here.
    cargo build --release --locked
    # The sources of every platform's crates, for their licences.
    cargo fetch --locked
)
python3 scripts/crate-licences.py
flutter pub get --enforce-lockfile
# Our copy of a file of flutter_webrtc still belongs to the version we use. The
# builds for Linux and Windows check it too.
cmake -DFLUTTER_WEBRTC=linux/flutter/ephemeral/.plugin_symlinks/flutter_webrtc \
    -P cmake/flutter_webrtc.cmake
python3 scripts/dart-licences.py
flutter_rust_bridge_codegen generate
# Committed like the bindings, so a build needs neither step.
flutter gen-l10n
git diff --exit-code -- lib/src/rust rust/src/frb_generated.rs lib/l10n assets/licences
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
