# Fails the build when a library that a package downloaded isn't the one we
# know. flutter_webrtc doesn't check libwebrtc at all, and livekit_ffi takes the
# checksum from the place it takes the library from.
#
# libwebrtc: the archive, as in the .shasum files of
# https://github.com/webrtc-sdk/webrtc-build/releases/tag/m150.7871.10
set(_libwebrtc_linux-x64 "74472289b318d4302ac70ab6d1a55ae051b6914dac13935fd7a63954c3f407ab")
set(_libwebrtc_linux-arm64 "f5e55c772548796797212fa3bfdb456ef7858f676ae8d0771b39e805216e9bda")
set(_libwebrtc_win-x64 "07bbc368878aa79b4e1dc30f94f6184f34ce6d9b7bec48452b0850221be98120")
set(_libwebrtc_win-arm64 "f1bd5513f09f1420d72aa49c730ac84a0b4cac2c3277c67fbc8825c4c07ef155")
# livekit_ffi: the library inside build-<target>.zip of
# https://github.com/livekit/rust-sdks/releases/tag/livekit-ffi/v0.19.0
set(_livekit_ffi_linux-x64 "917fd2b0e20f37336ccc2980f8f65dbc2ae4d9b0fb5cff4a4194ddea55efb57f")
set(_livekit_ffi_linux-arm64 "acbe6ab1b49ea2b2fcc73fba7ec3c18bf836441c73b6b713e3645bd7350cb70b")
set(_livekit_ffi_win-x64 "56bd0b54d7f8e4dd2795e7dde36e29ebb386e7ee5b756e53d4db767c2fce24ea")
set(_livekit_ffi_win-arm64 "df6f5585a59c020a268a3a111d7b07fd9a2b2ef20deb7deb04562a42ba1065d8")

# What flutter_webrtc's own CMake files worked out.
string(TOLOWER "${CMAKE_SYSTEM_NAME}" _os)
set(_plugin "${CMAKE_CURRENT_SOURCE_DIR}/flutter/ephemeral/.plugin_symlinks/flutter_webrtc/${_os}")
get_directory_property(_zip DIRECTORY "${_plugin}" DEFINITION ZIPFILE)
get_directory_property(_webrtc_os DIRECTORY "${_plugin}" DEFINITION LIBWEBRTC_OS)
get_directory_property(_webrtc_arch DIRECTORY "${_plugin}" DEFINITION LIBWEBRTC_ARCH)
set(_platform "${_webrtc_os}-${_webrtc_arch}")

file(SHA256 "${_zip}" _found)
if(NOT _found STREQUAL "${_libwebrtc_${_platform}}")
  message(FATAL_ERROR "${_zip} has the SHA-256 ${_found}, "
    "not the one in cmake/downloads.cmake: \"${_libwebrtc_${_platform}}\"")
endif()

# Its build hook runs during the build, so this waits for the install step.
set(_ffi "${PROJECT_BUILD_DIR}native_assets/${_os}/${CMAKE_SHARED_LIBRARY_PREFIX}livekit_ffi${CMAKE_SHARED_LIBRARY_SUFFIX}")
install(CODE "
  file(SHA256 \"${_ffi}\" _found)
  if(NOT _found STREQUAL \"${_livekit_ffi_${_platform}}\")
    message(FATAL_ERROR \"${_ffi} has the SHA-256 \${_found}, \"
      \"not the one in cmake/downloads.cmake: ${_livekit_ffi_${_platform}}\")
  endif()
  " COMPONENT Runtime)
