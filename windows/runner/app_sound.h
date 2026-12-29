#ifndef RUNNER_APP_SOUND_H_
#define RUNNER_APP_SOUND_H_

#include <flutter/binary_messenger.h>
#include <flutter/encodable_value.h>
#include <flutter/method_channel.h>

#include <memory>
#include <string>

namespace flutter_webrtc_plugin {
class LoopbackCapturer;
}

// Serves net.wiseless.wisetalk/app_sound (lib/data/app_sound.dart): records
// what a program plays, or everything but Wisetalk, into a WebRTC stream. And
// puts the cleaner of the microphone into WebRTC (lib/data/voice_cleaner.dart).
class AppSound {
 public:
  explicit AppSound(flutter::BinaryMessenger* messenger);
  // Ends the recording and its threads.
  ~AppSound();

 private:
  bool Start(const std::string& stream_id, const std::string& app);

  flutter::MethodChannel<flutter::EncodableValue> channel_;
  std::unique_ptr<flutter_webrtc_plugin::LoopbackCapturer> capturer_;
};

#endif  // RUNNER_APP_SOUND_H_
