#ifndef NATIVE_VOICE_HOOK_H_
#define NATIVE_VOICE_HOOK_H_

#include <flutter_webrtc.h>

#include <cstdint>

// Lets the function at |cleaner| (voice_cleaner in rust/src/api/voice.rs) work
// on what the microphone records, after WebRTC's echo canceller and gain and
// before the encoder. For good: libwebrtc doesn't take null once it records.
bool HookVoice(flutter_webrtc_plugin::FlutterWebRTC* webrtc, int64_t cleaner);

#endif  // NATIVE_VOICE_HOOK_H_
