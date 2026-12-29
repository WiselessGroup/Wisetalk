#include "app_sound.h"

#include <flutter_common.h>
#include <flutter_webrtc.h>
#include <flutter_webrtc/flutter_web_r_t_c_plugin.h>
#include <helper.h>

#include <cstdlib>
#include <utility>

#include "../../native/voice_hook.h"
#include "application_loopback_capturer.h"

namespace {

using flutter_webrtc_plugin::ApplicationLoopbackCapturer;
using flutter_webrtc_plugin::FlutterWebRTC;
using libwebrtc::RTCAudioSource;

// The plugin keeps its factory and streams protected and has no call for a
// custom audio source.
struct Plugin : FlutterWebRTC {
  Plugin() = delete;

  static libwebrtc::RTCPeerConnectionFactory* Factory(FlutterWebRTC* webrtc) {
    return (webrtc->*&Plugin::factory_).get();
  }

  static libwebrtc::scoped_refptr<libwebrtc::RTCMediaStream> Stream(
      FlutterWebRTC* webrtc, const std::string& id) {
    auto& streams = webrtc->*&Plugin::local_streams_;
    auto found = streams.find(id);
    return found == streams.end() ? nullptr : found->second;
  }
};

}  // namespace

AppSound::AppSound(flutter::BinaryMessenger* messenger)
    : channel_(messenger, "net.wiseless.wisetalk/app_sound",
               &flutter::StandardMethodCodec::GetInstance()) {
  channel_.SetMethodCallHandler(
      [this](const flutter::MethodCall<flutter::EncodableValue>& call,
             std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>>
                 result) {
        if (call.method_name() == "start") {
          const auto* arguments =
              std::get_if<flutter::EncodableMap>(call.arguments());
          result->Success(flutter::EncodableValue(
              arguments != nullptr && Start(findString(*arguments, "stream"),
                                            findString(*arguments, "app"))));
        } else if (call.method_name() == "stop") {
          capturer_.reset();
          result->Success();
        } else if (call.method_name() == "cleanVoice") {
          const auto* cleaner = std::get_if<int64_t>(call.arguments());
          result->Success(flutter::EncodableValue(
              cleaner != nullptr &&
              HookVoice(FlutterWebRTCPluginSharedInstance(), *cleaner)));
        } else if (call.method_name() == "mixSpeech") {
          const auto* mixer = std::get_if<int64_t>(call.arguments());
          result->Success(flutter::EncodableValue(
              mixer != nullptr &&
              HookSpeech(FlutterWebRTCPluginSharedInstance(), *mixer)));
        } else {
          result->NotImplemented();
        }
      });
}

AppSound::~AppSound() = default;

// |app| is "pid/file" from screen_sound.rs, or empty for everything but
// Wisetalk.
bool AppSound::Start(const std::string& stream_id, const std::string& app) {
  capturer_.reset();
  const DWORD pid = std::strtoul(app.c_str(), nullptr, 10);
  // The capturer takes 0 for everything.
  if (!app.empty() && pid == 0) return false;

  FlutterWebRTC* webrtc = FlutterWebRTCPluginSharedInstance();
  if (webrtc == nullptr) return false;
  auto* factory = Plugin::Factory(webrtc);
  auto stream = Plugin::Stream(webrtc, stream_id);
  if (factory == nullptr || !stream) return false;

  libwebrtc::RTCAudioOptions untouched;
  untouched.echo_cancellation = false;
  untouched.auto_gain_control = false;
  untouched.noise_suppression = false;
  const auto id = libwebrtc::Helper::CreateRandomUuid();
  auto source = factory->CreateAudioSource(
      id, RTCAudioSource::SourceType::kCustom, untouched);
  auto capturer = std::make_unique<ApplicationLoopbackCapturer>();
  capturer->SetTargetProcessId(pid);
  if (!capturer->Start(source)) return false;
  stream->AddTrack(factory->CreateAudioTrack(source, id));
  capturer_ = std::move(capturer);
  return true;
}
