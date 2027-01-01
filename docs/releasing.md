# Releasing

The source of truth is `git.wiseless.net/Wisetalk/client`, which pushes to the
GitHub mirror, `WiselessGroup/Wisetalk`. `.github/workflows/build.yml` runs
there and only there: the server that hosts the source is too small to build
anything.

1. Add the version's section to `CHANGELOG.md`, which becomes the release's
   notes, and set `version` in `pubspec.yaml` (`0.7.0+7000`: the build number
   is major × 1000000 + minor × 1000 + patch).
2. Commit, tag `vX.Y.Z`, push both. A tag publishes to everyone once every
   check and package has come through. A version with a hyphen
   (`1.0.0-rc.1`) is a prerelease: installed apps and the Download button stay
   on the latest full release, so use one to try the pipeline out.

A tag builds faster when master's `warm` jobs have finished first: a tag can
only restore caches that master saved. They take seconds, unless the Rust
dependencies (`rust/Cargo.lock`, `rust/Cargo.toml`, `rust/rust-toolchain.toml`),
Flutter, the NDK, the Gradle files or a runner image changed; then each builds
its platform once, about as long as the tag's job. So after such a change, push
the commit, wait for the `warm` jobs, then push the tag. A tag pushed earlier
still builds, only from nothing. GitHub drops a cache nobody used for a week,
and the `warm` jobs fill it again on the next push.

The checks fail on a known vulnerability in a Rust crate, on a licence that is
not in `rust/deny.toml`, and on an ignored finding whose date there has passed.
Before a release, see whether the ignored ones can be fixed by now. The licences
of the Dart packages are held to the same list by `scripts/dart-licences.py`,
which has its own exceptions. Their vulnerabilities are not covered: `flutter
pub get` names the packages with a security advisory, but doesn't fail.

## Licences of what we ship

Settings › About opens a page with the licences of what is in the app. Flutter
collects the `LICENSE` of every Dart package itself and adds five files of ours
from `assets/licences`:

- `crates.txt`: the Rust crates;
- `dart.txt`: the notices of the Dart packages that Flutter leaves out;
- `libwebrtc.txt`: libwebrtc and the libraries inside it;
- `livekit_ffi.txt`: the Rust library that comes with `livekit_client`, and the
  crates inside it;
- `native.txt`: Android's libraries, code inside plugins that has no licence
  file of its own, Rust's standard library and the AppImage runtime.

One gap is known: vpk adds Velopack's updater to the packages, and only
Velopack's own licence is on the page, not those of the crates built into the
updater.

The build scripts unpack the same texts into `LICENCES.txt` in the AppImage
(`usr/share/licenses/wisetalk`), next to `wisetalk.exe` and in the `.dmg`. An
`.apk` has only the page.

After a change of `rust/Cargo.lock` or `pubspec.lock`, write the first two files
anew; the checks fail until they match:

```bash
(cd rust && cargo fetch --locked) && python3 scripts/crate-licences.py
flutter pub get && python3 scripts/dart-licences.py
```

`livekit_ffi.txt` needs the source of that library, and the checks fail when the
app moves to a version it doesn't name. Get the tag `livekit-ffi/v<version>` of
[rust-sdks](https://github.com/livekit/rust-sdks), look at the licences `cargo
tree` shows for its crates, as neither `rust/deny.toml` nor
`scripts/dart-licences.py` sees them, and write the file anew:

```bash
python3 scripts/crate-licences.py <folder of rust-sdks>
```

`native.txt` is written by hand, and no check covers it. Go through it after an
update of Rust, of `vpk` or of a plugin with Android code: the libraries that
stay in the `.apk` are in `build/app/outputs/mapping/release/mapping.txt`.

`libwebrtc.txt` is written by hand too, and the checks fail when the app moves
to a libwebrtc it doesn't name. Then go through it: the versions and addresses come
from `DEPS` of the [webrtc](https://github.com/webrtc-sdk/webrtc) commit the
library was built from, and the texts from the sources there. Whether FFmpeg and
OpenH264 are inside is `rtc_use_h264` in the build scripts of
[webrtc-build](https://github.com/webrtc-sdk/webrtc-build); its release notes name
the commits of webrtc and of the
[libwebrtc](https://github.com/webrtc-sdk/libwebrtc) wrapper (Linux, Windows).
FFmpeg is LGPL, so the file also has to say where its source is and how to put
a changed copy in, and libwebrtc has to stay a library of its own that people
can replace. The release job reads the revision from that address and puts the
source next to the packages, as `ffmpeg-<revision>.tar.xz`.

## Checksums of downloaded libraries

`cmake/downloads.cmake` holds the SHA-256 of libwebrtc and `livekit_ffi` for
Linux and Windows, and a build fails when they differ. After an update of either
take the new ones from the releases named there. For libwebrtc it is the archive's,
as in the `.shasum` next to it. For `livekit_ffi` check the archive against its
`.sha256` and write down the hash of the library inside.

On macOS Xcode checks libwebrtc against a checksum in flutter_webrtc. Not covered
are libwebrtc on Android, which Gradle fetches, and `livekit_ffi` on both, which
is changed while it is packed.

## Our copy of a file of flutter_webrtc

`native/flutter_webrtc/flutter_video_renderer.cc` is a changed copy of
`common/cpp/src/flutter_video_renderer.cc` of the plugin, and
`cmake/flutter_webrtc.cmake` has Linux and Windows build it in place of the
plugin's own. That goes for every build: the scripts, the workflow and
`flutter run`. macOS and the phones have renderers of their own, which we leave
as they are. Our changes are marked `Wisetalk:` in the file, and its first lines
say why they are there. It stays under the plugin's licence, which lies next to
it.

The build stops, and so does `scripts/check.sh`, when the plugin has another
version than the copy was made from, or its file another checksum. Then renew
the copy:

1. Get the plugin's old and new version of the file, from
   `~/.pub-cache/hosted/pub.dev/flutter_webrtc-<version>` or the
   [repository](https://github.com/flutter-webrtc/flutter-webrtc), and see what
   changed in between: `diff -u <old> <new>`. Look whether it still does what
   ours is there for. If the plugin does it by itself now, delete
   `native/flutter_webrtc` and `cmake/flutter_webrtc.cmake`, with its lines in
   the two `CMakeLists.txt` and in `scripts/check.sh`.
2. Bring our marked changes into the new file:
   `git merge-file native/flutter_webrtc/flutter_video_renderer.cc <old> <new>`.
3. Write the new version into the first lines of the copy, and the version and
   the checksum (`sha256sum <new>`) into `cmake/flutter_webrtc.cmake`. Copy the
   plugin's `LICENSE` if it changed.
4. Build for Linux and for Windows, and look at a call with two videos.

## Measuring

Before a release, `scripts/measure.sh [seconds] [pid]` prints the CPU, wakeups
and memory of a running release build. Take the window idle, minimized, in a
call and with video, and compare with the release before: the app is supposed
to cost nothing while nobody is talking.

## Secrets of the GitHub repository

| Name | What |
|---|---|
| `ANDROID_KEYSTORE` | The release keystore, base64 (`base64 -w0 release.jks`). Keep a copy somewhere safe: losing it means nobody can update the app without reinstalling |
| `ANDROID_KEYSTORE_PASSWORD` | Its password |
| `ANDROID_KEY_PASSWORD` | The key's password, only if it differs |
| `WISETALK_SENTRY_DSN` | Where crash reports go; without it the builds can't send any |

## Two updaters on Linux, and what keeps them working

Velopack updates the app on every desktop. On Linux, Gear Lever can update the
same AppImage, and it reads where from out of the image's `.upd_info` section.

It decides whether there is an update by comparing the SHA-1 of the local file
with the header of the release's `.zsync`, and a release holds the image twice:
the published file, and `lib/app/Wisetalk.AppImage` in the `.nupkg` that
Velopack installs. So both copies must carry the string and stay identical, or
the first update through Velopack loses Gear Lever's source and Gear Lever
offers an update forever.

`vpk` has no option for the string. `scripts/set-update-info.sh` writes it into
the runtime `vpk` builds images from, before packing, and
`scripts/build-linux.sh` refuses to go on if the copies differ or the string
is missing. The `.zsync` is made last, from the finished file. Moving to a new
`vpk` version keeps working as long as it ships that runtime with a
`.upd_info` section; the script stops with an error if it doesn't.

`.zsync` names follow the AppImage (`Wisetalk-X.Y.Z-x86_64.AppImage.zsync`):
Gear Lever finds the newest one by the mask in the update string and takes the
AppImage named the same without the suffix.
