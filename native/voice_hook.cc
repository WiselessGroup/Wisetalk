// Compiled into the Linux and the Windows runner alike.

#include "voice_hook.h"

#include <cstddef>

namespace {

using Cleaner = void (*)(float* samples, size_t frames, size_t channels);

class Hook : public libwebrtc::RTCAudioProcessing::CustomProcessing {
 public:
  explicit Hook(Cleaner cleaner) : cleaner_(cleaner) {}

  void Initialize(int, int channels) override { channels_ = channels; }

  // |buffer| is the first channel; the others follow it, in the one block of
  // memory that webrtc::ChannelBuffer keeps.
  void Process(int, int frames, int, float* buffer) override {
    cleaner_(buffer, frames, channels_);
  }

  void Reset(int) override {}
  void Release() override {}

 private:
  const Cleaner cleaner_;
  size_t channels_ = 1;
};

}  // namespace

bool HookVoice(flutter_webrtc_plugin::FlutterWebRTC* webrtc, int64_t cleaner) {
  static Hook* hook = nullptr;
  if (hook != nullptr) return true;
  if (webrtc == nullptr || cleaner == 0) return false;
  auto processing = webrtc->audio_processing();
  if (!processing) return false;
  hook = new Hook(reinterpret_cast<Cleaner>(cleaner));
  processing->SetCapturePostProcessing(hook);
  return true;
}
