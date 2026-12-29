#ifndef NATIVE_VOICE_HOOK_H_
#define NATIVE_VOICE_HOOK_H_

#include <flutter_webrtc.h>

#include <cstdint>

// Lets the function at |cleaner| (voice_cleaner in rust/src/api/voice.rs) work
// on what the microphone records, after WebRTC's echo canceller and gain and
// before the encoder. For good: libwebrtc doesn't take null once it records.
bool HookVoice(flutter_webrtc_plugin::FlutterWebRTC* webrtc, int64_t cleaner);

// Lets the function at |mixer| (speech_mixer in rust/src/api/speech.rs) add to
// what the call is about to play, before the echo canceller takes note of it.
// For good as well.
bool HookSpeech(flutter_webrtc_plugin::FlutterWebRTC* webrtc, int64_t mixer);

#endif  // NATIVE_VOICE_HOOK_H_
