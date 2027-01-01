// This file is common/cpp/src/flutter_video_renderer.cc of flutter_webrtc 1.8.0
// (https://github.com/flutter-webrtc/flutter-webrtc), CHANGED FOR WISETALK in
// 2027: the videos of a window share one beat (WLK-156). The changes are
// between "Wisetalk:" and "Wisetalk end". cmake/flutter_webrtc.cmake builds it
// in place of the plugin's own, and docs/releasing.md says how to renew it.
//
// It stays under the MIT licence of flutter_webrtc, in LICENSE next to it.

#include "flutter_video_renderer.h"

// Wisetalk:
#include <chrono>
#include <condition_variable>
#include <map>
#include <thread>
// Wisetalk end

namespace flutter_webrtc_plugin {

// Wisetalk:
namespace {

// Every texture marked has the engine draw the window again, on Linux all of
// it. Several videos come each in a time of its own, and the window was drawn
// for every one of them. Here a frame waits for the others, up to one beat. A
// video on its own waits for nothing.
class Beat {
 public:
  static Beat& Shared() {
    // Never destroyed: its thread outlives whatever else ends with the app.
    static Beat* beat = new Beat();
    return *beat;
  }

  void Frame(TextureRegistrar* registrar, int64_t texture_id) {
    const Clock::time_point now = Clock::now();
    std::lock_guard<std::mutex> lock(mutex_);
    seen_[texture_id] = now;
    const bool first = waiting_.empty();
    waiting_[texture_id] = registrar;
    if (now - marked_ >= kBeat || Alone(texture_id, now)) {
      MarkWaiting(now);
      return;
    }
    if (!running_) {
      running_ = true;
      std::thread([this] { Run(); }).detach();
    }
    if (first) wake_.notify_one();
  }

  // Once this returns the texture is not marked any more.
  void Forget(int64_t texture_id) {
    std::lock_guard<std::mutex> lock(mutex_);
    seen_.erase(texture_id);
    waiting_.erase(texture_id);
  }

 private:
  using Clock = std::chrono::steady_clock;
  // A little less than a frame of 30 a second, or they would fall behind.
  static constexpr std::chrono::milliseconds kBeat{30};
  // A video that has shown nothing for this long keeps nobody waiting.
  static constexpr std::chrono::milliseconds kStill{250};

  bool Alone(int64_t texture_id, Clock::time_point now) const {
    for (const auto& other : seen_) {
      if (other.first != texture_id && now - other.second < kStill) {
        return false;
      }
    }
    return true;
  }

  // With the lock, so that none of them is gone before it is marked.
  void MarkWaiting(Clock::time_point now) {
    for (const auto& texture : waiting_) {
      texture.second->MarkTextureFrameAvailable(texture.first);
    }
    waiting_.clear();
    marked_ = now;
  }

  void Run() {
    std::unique_lock<std::mutex> lock(mutex_);
    while (true) {
      wake_.wait(lock, [this] { return !waiting_.empty(); });
      const Clock::time_point due = marked_ + kBeat;
      if (Clock::now() < due) {
        wake_.wait_until(lock, due);
        // Woken too early, or a frame after the beat took them all along.
        continue;
      }
      MarkWaiting(Clock::now());
    }
  }

  std::mutex mutex_;
  std::condition_variable wake_;
  bool running_ = false;
  Clock::time_point marked_;
  std::map<int64_t, Clock::time_point> seen_;
  std::map<int64_t, TextureRegistrar*> waiting_;
};

}  // namespace
// Wisetalk end

FlutterVideoRenderer::~FlutterVideoRenderer() {}

void FlutterVideoRenderer::initialize(
    TextureRegistrar* registrar,
    BinaryMessenger* messenger,
    TaskRunner* task_runner,
    std::unique_ptr<flutter::TextureVariant> texture,
    int64_t trxture_id) {
  registrar_ = registrar;
  texture_ = std::move(texture);
  texture_id_ = trxture_id;
  std::string channel_name =
      "FlutterWebRTC/Texture" + std::to_string(texture_id_);
  event_channel_ = EventChannelProxy::Create(messenger, task_runner, channel_name);
}

const FlutterDesktopPixelBuffer* FlutterVideoRenderer::CopyPixelBuffer(
    size_t width,
    size_t height) const {
  mutex_.lock();
  if (pixel_buffer_.get() && frame_.get()) {
    if (pixel_buffer_->width != frame_->width() ||
        pixel_buffer_->height != frame_->height()) {
      size_t buffer_size =
          (size_t(frame_->width()) * size_t(frame_->height())) * (32 >> 3);
      rgb_buffer_.reset(new uint8_t[buffer_size]);
      pixel_buffer_->width = frame_->width();
      pixel_buffer_->height = frame_->height();
    }

    frame_->ConvertToARGB(RTCVideoFrame::Type::kABGR, rgb_buffer_.get(), 0,
                          static_cast<int>(pixel_buffer_->width),
                          static_cast<int>(pixel_buffer_->height));

    pixel_buffer_->buffer = rgb_buffer_.get();
    mutex_.unlock();
    return pixel_buffer_.get();
  }
  mutex_.unlock();
  return nullptr;
}

void FlutterVideoRenderer::OnFrame(scoped_refptr<RTCVideoFrame> frame) {
  if (!first_frame_rendered) {
    EncodableMap params;
    params[EncodableValue("event")] = "didFirstFrameRendered";
    params[EncodableValue("id")] = EncodableValue(texture_id_);
    event_channel_->Success(EncodableValue(params));
    pixel_buffer_.reset(new FlutterDesktopPixelBuffer());
    pixel_buffer_->width = 0;
    pixel_buffer_->height = 0;
    first_frame_rendered = true;
  }
  if (rotation_ != frame->rotation()) {
    EncodableMap params;
    params[EncodableValue("event")] = "didTextureChangeRotation";
    params[EncodableValue("id")] = EncodableValue(texture_id_);
    params[EncodableValue("rotation")] =
        EncodableValue((int32_t)frame->rotation());
    event_channel_->Success(EncodableValue(params));
    rotation_ = frame->rotation();
  }
  if (last_frame_size_.width != frame->width() ||
      last_frame_size_.height != frame->height()) {
    EncodableMap params;
    params[EncodableValue("event")] = "didTextureChangeVideoSize";
    params[EncodableValue("id")] = EncodableValue(texture_id_);
    params[EncodableValue("width")] = EncodableValue((int32_t)frame->width());
    params[EncodableValue("height")] = EncodableValue((int32_t)frame->height());
    event_channel_->Success(EncodableValue(params));

    last_frame_size_ = {(size_t)frame->width(), (size_t)frame->height()};
  }
  mutex_.lock();
  frame_ = frame;
  mutex_.unlock();
  // Wisetalk: was registrar_->MarkTextureFrameAvailable(texture_id_).
  Beat::Shared().Frame(registrar_, texture_id_);
  // Wisetalk end
}

void FlutterVideoRenderer::SetVideoTrack(scoped_refptr<RTCVideoTrack> track) {
  if (track_ != track) {
    if (track_)
      track_->RemoveRenderer(this);
    track_ = track;
    last_frame_size_ = {0, 0};
    first_frame_rendered = false;
    if (track_)
      track_->AddRenderer(this);
  }
}

void FlutterVideoRenderer::Dispose() {
  // RemoveRenderer() takes the track's broadcaster lock, so once this returns
  // OnFrame() is not running and will not run again.
  SetVideoTrack(nullptr);
  // Wisetalk:
  Beat::Shared().Forget(texture_id_);
  // Wisetalk end
  event_channel_.reset();
}

bool FlutterVideoRenderer::CheckMediaStream(std::string mediaId) {
  if (0 == mediaId.size() || 0 == media_stream_id.size()) {
    return false;
  }
  return mediaId == media_stream_id;
}

bool FlutterVideoRenderer::CheckVideoTrack(std::string mediaId) {
  if (0 == mediaId.size() || !track_) {
    return false;
  }
  return mediaId == track_->id().std_string();
}

FlutterVideoRendererManager::FlutterVideoRendererManager(
    FlutterWebRTCBase* base)
    : base_(base) {}

void FlutterVideoRendererManager::CreateVideoRendererTexture(
    std::unique_ptr<MethodResultProxy> result) {
  auto texture = new RefCountedObject<FlutterVideoRenderer>();
  auto textureVariant =
      std::make_unique<flutter::TextureVariant>(flutter::PixelBufferTexture(
          [texture](size_t width,
                    size_t height) -> const FlutterDesktopPixelBuffer* {
            return texture->CopyPixelBuffer(width, height);
          }));

  auto texture_id = base_->textures_->RegisterTexture(textureVariant.get());
  texture->initialize(base_->textures_, base_->messenger_, base_->task_runner_,
                      std::move(textureVariant), texture_id);
  renderers_[texture_id] = texture;
  EncodableMap params;
  params[EncodableValue("textureId")] = EncodableValue(texture_id);
  result->Success(EncodableValue(params));
}

void FlutterVideoRendererManager::VideoRendererSetSrcObject(
    int64_t texture_id,
    const std::string& stream_id,
    const std::string& owner_tag,
    const std::string& track_id) {
  scoped_refptr<RTCMediaStream> stream =
      base_->MediaStreamForId(stream_id, owner_tag);

  auto it = renderers_.find(texture_id);
  if (it != renderers_.end()) {
    FlutterVideoRenderer* renderer = it->second.get();
    if (stream.get()) {
      auto video_tracks = stream->video_tracks();
      if (video_tracks.size() > 0) {
        if (track_id == std::string()) {
          renderer->SetVideoTrack(video_tracks[0]);
        } else {
          for (auto track : video_tracks.std_vector()) {
            if (track->id().std_string() == track_id) {
              renderer->SetVideoTrack(track);
              break;
            }
          }
        }
        renderer->media_stream_id = stream_id;
      }
    } else {
      renderer->SetVideoTrack(nullptr);
    }
  }
}

void FlutterVideoRendererManager::VideoRendererDispose(
    int64_t texture_id,
    std::unique_ptr<MethodResultProxy> result) {
  auto it = renderers_.find(texture_id);
  if (it != renderers_.end()) {
    // Take the renderer out of the map right away, on the platform thread, so
    // that a second dispose of the same texture fails cleanly and the map is
    // never touched from another thread.
    scoped_refptr<FlutterVideoRenderer> renderer = it->second;
    renderers_.erase(it);
    // Close the event channel now, while the texture id still belongs to this
    // renderer. On Windows the id is the address of the engine's texture and
    // can go to a new renderer as soon as the texture is released; closing the
    // channel later would clear the new renderer's handler.
    renderer->Dispose();
#if defined(_WINDOWS)
    // The engine may keep calling CopyPixelBuffer() on the raster thread until
    // it has released the texture, and runs this callback after that, also on
    // the raster thread. Keep the renderer alive until then.
    base_->textures_->UnregisterTexture(
        texture_id, [renderer]() mutable { renderer = nullptr; });
#else
    base_->textures_->UnregisterTexture(texture_id);
#endif
    result->Success();
    return;
  }
  result->Error("VideoRendererDisposeFailed",
                "VideoRendererDispose() texture not found!");
}

}  // namespace flutter_webrtc_plugin
