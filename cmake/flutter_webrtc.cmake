# Builds our changed copy of one file of flutter_webrtc in place of the
# plugin's own, on Linux and Windows: native/flutter_webrtc says what changed.
# macOS, iOS and Android have renderers of their own and don't build the file.
#
# The copy was made from the version and the file below. Against any other it
# might lose the plugin's own fixes or not fit at all, so the build stops. How
# to renew it: docs/releasing.md.
set(_version "1.8.0")
set(_file "common/cpp/src/flutter_video_renderer.cc")
set(_sha256 "c4edbd4ec7c692ceb4f5a0b02f2dc2fe253d8a3a3a91fa79a3d8184026712ab6")

# scripts/check.sh runs this file alone, for the checks without a build:
#   cmake -DFLUTTER_WEBRTC=<folder of the plugin> -P cmake/flutter_webrtc.cmake
if(NOT CMAKE_SCRIPT_MODE_FILE)
  set(FLUTTER_WEBRTC
    "${CMAKE_CURRENT_SOURCE_DIR}/flutter/ephemeral/.plugin_symlinks/flutter_webrtc")
endif()
set(_how "Renew native/flutter_webrtc, see \"Our copy of a file of flutter_webrtc\" in docs/releasing.md.")

if(NOT EXISTS "${FLUTTER_WEBRTC}/pubspec.yaml" OR NOT EXISTS "${FLUTTER_WEBRTC}/${_file}")
  message(FATAL_ERROR "No ${_file} of flutter_webrtc in \"${FLUTTER_WEBRTC}\". ${_how}")
endif()
file(STRINGS "${FLUTTER_WEBRTC}/pubspec.yaml" _found REGEX "^version:")
string(REGEX REPLACE "^version:[ \t]*([^ \t]+).*$" "\\1" _found "${_found}")
if(NOT _found STREQUAL _version)
  message(FATAL_ERROR "flutter_webrtc is ${_found} now, and our copy of "
    "${_file} was made for ${_version}. ${_how}")
endif()
file(SHA256 "${FLUTTER_WEBRTC}/${_file}" _found)
if(NOT _found STREQUAL _sha256)
  message(FATAL_ERROR "${_file} of flutter_webrtc ${_version} has the SHA-256 "
    "${_found}, and our copy was made from ${_sha256}. ${_how}")
endif()

if(CMAKE_SCRIPT_MODE_FILE)
  return()
endif()

get_target_property(_sources flutter_webrtc_plugin SOURCES)
list(FIND _sources "../${_file}" _at)
if(_at EQUAL -1)
  message(FATAL_ERROR "flutter_webrtc ${_version} doesn't build ${_file} "
    "under that name here. ${_how}")
endif()
list(REMOVE_AT _sources ${_at})
get_filename_component(_ours
  "${CMAKE_CURRENT_LIST_DIR}/../native/flutter_webrtc/flutter_video_renderer.cc" ABSOLUTE)
list(APPEND _sources "${_ours}")
set_target_properties(flutter_webrtc_plugin PROPERTIES SOURCES "${_sources}")
# Looked at again when the plugin changes under a build folder that is there.
set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS
  "${FLUTTER_WEBRTC}/pubspec.yaml" "${FLUTTER_WEBRTC}/${_file}")
