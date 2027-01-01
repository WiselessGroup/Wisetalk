// Screen sharing on Wayland (WLK-4). The capture inside libwebrtc keeps one
// portal session for the life of the app, so it asks once, and it can't take
// windows. This asks the portal anew for every share, reads the picture with
// GStreamer's pipewiresrc, and feeds it to WebRTC through a custom video
// source registered with flutter_webrtc like any other track. Sound without a
// picture goes the same way, over a channel of its own.

#include "screen_share.h"

#include <flutter_common.h>
#include <flutter_webrtc.h>
#include <flutter_webrtc/flutter_web_r_t_c_plugin.h>

#include <gio/gio.h>
#include <gio/gunixfdlist.h>
#include <gst/app/gstappsink.h>
#include <gst/gst.h>
#include <gst/video/video.h>
#include <unistd.h>

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <memory>
#include <string>
#include <vector>

#include "../../native/voice_hook.h"

namespace {

using flutter_webrtc_plugin::FlutterWebRTC;
using flutter_webrtc_plugin::LoopbackCapturer;
using libwebrtc::RTCMediaStream;
using libwebrtc::RTCPeerConnectionFactory;
using libwebrtc::RTCVideoFrame;
using libwebrtc::RTCVideoSource;
using libwebrtc::scoped_refptr;

constexpr char kPortal[] = "org.freedesktop.portal.Desktop";
constexpr char kPortalPath[] = "/org/freedesktop/portal/desktop";
constexpr char kScreenCast[] = "org.freedesktop.portal.ScreenCast";
constexpr char kRequest[] = "org.freedesktop.portal.Request";
constexpr char kSession[] = "org.freedesktop.portal.Session";
constexpr guint32 kMonitorsAndWindows = 1 | 2;
constexpr guint32 kCursorInPicture = 2;

// The plugin keeps its factory and streams protected and has no call for a
// custom video source.
struct Plugin : FlutterWebRTC {
  static RTCPeerConnectionFactory* Factory() {
    FlutterWebRTC* webrtc = flutter_webrtc_plugin_get_shared_instance();
    return webrtc == nullptr ? nullptr : (webrtc->*&Plugin::factory_).get();
  }

  static scoped_refptr<RTCMediaStream> Stream(const std::string& id) {
    FlutterWebRTC* webrtc = flutter_webrtc_plugin_get_shared_instance();
    if (webrtc == nullptr) return nullptr;
    auto& streams = webrtc->*&Plugin::local_streams_;
    auto found = streams.find(id);
    return found == streams.end() ? nullptr : found->second;
  }
};

// BT.601 in the limited range, which is what WebRTC takes its frames for.
constexpr uint8_t Luma(int r, int g, int b) {
  return static_cast<uint8_t>(((66 * r + 129 * g + 25 * b + 128) >> 8) + 16);
}
constexpr uint8_t ChromaBlue(int r, int g, int b) {
  return static_cast<uint8_t>(((-38 * r - 74 * g + 112 * b + 128) >> 8) + 128);
}
constexpr uint8_t ChromaRed(int r, int g, int b) {
  return static_cast<uint8_t>(((112 * r - 94 * g - 18 * b + 128) >> 8) + 128);
}
static_assert(Luma(0, 0, 0) == 16 && Luma(255, 255, 255) == 235, "luma");
static_assert(ChromaBlue(90, 90, 90) == 128 && ChromaRed(90, 90, 90) == 128,
              "grey has no colour");
static_assert(ChromaBlue(0, 0, 255) == 240 && ChromaRed(255, 0, 0) == 240,
              "chroma");

// Four bytes per pixel, red and blue at the given offsets, to I420. Width and
// height are even.
template <int kRed, int kBlue>
void ToI420(const uint8_t* source, int stride, int width, int height,
            uint8_t* y, uint8_t* u, uint8_t* v) {
  for (int row = 0; row < height; row++) {
    const uint8_t* in = source + static_cast<ptrdiff_t>(row) * stride;
    for (int x = 0; x < width; x++) {
      y[x] = Luma(in[4 * x + kRed], in[4 * x + 1], in[4 * x + kBlue]);
    }
    y += width;
  }
  for (int row = 0; row < height; row += 2) {
    const uint8_t* top = source + static_cast<ptrdiff_t>(row) * stride;
    const uint8_t* low = top + stride;
    for (int x = 0; x < width / 2; x++) {
      const int at = 8 * x;
      auto mean = [&](int channel) {
        const int i = at + channel;
        return (top[i] + top[i + 4] + low[i] + low[i + 4] + 2) >> 2;
      };
      const int r = mean(kRed), g = mean(1), b = mean(kBlue);
      u[x] = ChromaBlue(r, g, b);
      v[x] = ChromaRed(r, g, b);
    }
    u += width / 2;
    v += width / 2;
  }
}

// Makes a picture smaller by averaging: every pixel of the small one is the
// mean of the part of the large one it covers. Four bytes per pixel.
class Shrinker {
 public:
  // The picture, its stride being four times `to_width`. Good until the next.
  const uint8_t* Run(const uint8_t* source, int stride, int width, int height,
                     int to_width, int to_height) {
    if (width != columns_.from || to_width != columns_.to) {
      columns_ = Cover(width, to_width);
    }
    if (height != rows_.from || to_height != rows_.to) {
      rows_ = Cover(height, to_height);
    }
    sums_.resize(4 * static_cast<size_t>(width));
    small_.resize(4 * static_cast<size_t>(to_width) * to_height);
    uint8_t* out = small_.data();
    for (int y = 0; y < to_height; y++) {
      std::fill(sums_.begin(), sums_.end(), 0);
      for (int part = rows_.start[y]; part < rows_.start[y + 1]; part++) {
        const uint8_t* in =
            source + static_cast<ptrdiff_t>(rows_.at[part]) * stride;
        const uint16_t share = rows_.share[part];
        uint16_t* sums = sums_.data();
        for (int i = 0; i < 4 * width; i++) {
          sums[i] = static_cast<uint16_t>(sums[i] + in[i] * share);
        }
      }
      for (int x = 0; x < to_width; x++) {
        uint32_t pixel[4] = {1 << 15, 1 << 15, 1 << 15, 1 << 15};
        for (int part = columns_.start[x]; part < columns_.start[x + 1];
             part++) {
          const uint16_t* sums = sums_.data() + 4 * columns_.at[part];
          for (int i = 0; i < 4; i++) pixel[i] += sums[i] * columns_.share[part];
        }
        for (int i = 0; i < 4; i++) *out++ = static_cast<uint8_t>(pixel[i] >> 16);
      }
    }
    return small_.data();
  }

 private:
  // Of which pixels each of fewer pixels is made, and the share of each in
  // 256ths. Those of pixel n are from start[n] to before start[n + 1].
  struct Parts {
    int from = 0;
    int to = 0;
    std::vector<int> start;
    std::vector<int> at;
    std::vector<uint16_t> share;
  };

  static Parts Cover(int from, int to) {
    Parts parts;
    parts.from = from;
    parts.to = to;
    for (int64_t n = 0; n < to; n++) {
      parts.start.push_back(static_cast<int>(parts.at.size()));
      // In units of 1 / to of a large pixel, `from` of which make a small one.
      const int64_t begin = n * from;
      const int64_t end = begin + from;
      // Rounded as a running sum, so that the shares make up 256.
      int64_t before = 0;
      for (int64_t at = begin / to; at * to < end; at++) {
        const int64_t covered = std::min((at + 1) * to, end) - begin;
        const int64_t sum = (256 * covered + from / 2) / from;
        if (sum == before) continue;
        parts.at.push_back(static_cast<int>(at));
        parts.share.push_back(static_cast<uint16_t>(sum - before));
        before = sum;
      }
    }
    parts.start.push_back(static_cast<int>(parts.at.size()));
    return parts;
  }

  Parts columns_;
  Parts rows_;
  // 255 times 256 still fits.
  std::vector<uint16_t> sums_;
  std::vector<uint8_t> small_;
};

struct Share {
  FlMethodChannel* channel = nullptr;
  // The start call, until the person has answered the portal.
  FlMethodCall* call = nullptr;
  GCancellable* cancellable = nullptr;
  GDBusConnection* bus = nullptr;
  guint response_signal = 0;
  guint closed_signal = 0;
  guint32 source_types = 0;
  guint32 cursor_modes = 0;
  std::string session;
  std::string stream_id;
  int64_t fps = 30;
  // No larger than 1080p, whichever way the picture is turned.
  bool shrink = false;

  int remote = -1;
  GstElement* pipeline = nullptr;
  guint pipeline_watch = 0;
  scoped_refptr<RTCVideoSource> video;
  std::unique_ptr<LoopbackCapturer> sound;
  // Used by GStreamer's thread alone.
  std::vector<uint8_t> i420;
  Shrinker shrinker;
};

FlMethodChannel* g_channel = nullptr;
Share* g_share = nullptr;
std::unique_ptr<LoopbackCapturer> g_sound;

void Answer(Share* share, const char* outcome) {
  if (share->call == nullptr) return;
  g_autoptr(FlValue) value = fl_value_new_string(outcome);
  fl_method_call_respond_success(share->call, value, nullptr);
  g_clear_object(&share->call);
}

void Unsubscribe(Share* share, guint* signal) {
  if (*signal == 0) return;
  g_dbus_connection_signal_unsubscribe(share->bus, *signal);
  *signal = 0;
}

// Every pending D-Bus call holds the cancellable, and a cancelled one comes
// back without touching the share, so it can go right away.
void End(const char* outcome) {
  Share* share = g_share;
  if (share == nullptr) return;
  g_share = nullptr;
  g_cancellable_cancel(share->cancellable);
  if (share->sound) share->sound->Stop();
  if (share->pipeline != nullptr) {
    if (share->pipeline_watch != 0) g_source_remove(share->pipeline_watch);
    // Waits for the streaming thread: no frame comes after this.
    gst_element_set_state(share->pipeline, GST_STATE_NULL);
    gst_object_unref(share->pipeline);
  }
  if (share->remote >= 0) close(share->remote);
  if (share->bus != nullptr) {
    Unsubscribe(share, &share->response_signal);
    Unsubscribe(share, &share->closed_signal);
    if (!share->session.empty()) {
      g_dbus_connection_call(share->bus, kPortal, share->session.c_str(),
                             kSession, "Close", nullptr, nullptr,
                             G_DBUS_CALL_FLAGS_NONE, -1, nullptr, nullptr,
                             nullptr);
    }
    g_object_unref(share->bus);
  }
  Answer(share, outcome);
  g_object_unref(share->cancellable);
  delete share;
}

// The share stopped from outside: the desktop's own button, the shared window
// closed, or the picture broke off.
void EndedOutside(bool failed) {
  End("cancelled");
  g_autoptr(FlValue) value = fl_value_new_bool(failed);
  fl_method_channel_invoke_method(g_channel, "ended", value, nullptr, nullptr,
                                  nullptr);
}

GstFlowReturn NewSample(GstAppSink* sink, gpointer user_data) {
  Share* share = static_cast<Share*>(user_data);
  g_autoptr(GstSample) sample = gst_app_sink_pull_sample(sink);
  if (sample == nullptr) return GST_FLOW_EOS;
  GstBuffer* buffer = gst_sample_get_buffer(sample);
  GstVideoInfo info;
  if (buffer == nullptr ||
      !gst_video_info_from_caps(&info, gst_sample_get_caps(sample))) {
    return GST_FLOW_OK;
  }
  // Only the pointer moved: a buffer with no picture in it.
  if (gst_buffer_get_size(buffer) < GST_VIDEO_INFO_SIZE(&info)) {
    return GST_FLOW_OK;
  }
  int left = 0, top = 0;
  int width = GST_VIDEO_INFO_WIDTH(&info);
  int height = GST_VIDEO_INFO_HEIGHT(&info);
  // A window comes in a buffer the size of its monitor, with the part it
  // takes up marked.
  GstVideoCropMeta* crop = gst_buffer_get_video_crop_meta(buffer);
  if (crop != nullptr && crop->width > 0 && crop->height > 0 &&
      crop->x + crop->width <= static_cast<guint>(width) &&
      crop->y + crop->height <= static_cast<guint>(height)) {
    left = static_cast<int>(crop->x);
    top = static_cast<int>(crop->y);
    width = static_cast<int>(crop->width);
    height = static_cast<int>(crop->height);
  }
  width &= ~1;
  height &= ~1;
  if (width == 0 || height == 0) return GST_FLOW_OK;

  GstVideoFrame frame;
  if (!gst_video_frame_map(&frame, &info, buffer, GST_MAP_READ)) {
    return GST_FLOW_OK;
  }
  int stride = GST_VIDEO_FRAME_PLANE_STRIDE(&frame, 0);
  const uint8_t* pixels =
      static_cast<const uint8_t*>(GST_VIDEO_FRAME_PLANE_DATA(&frame, 0)) +
      static_cast<ptrdiff_t>(top) * stride + 4 * left;
  const double scale = std::min(1920.0 / std::max(width, height),
                                1080.0 / std::min(width, height));
  if (share->shrink && scale < 1) {
    const int to_width = static_cast<int>(std::lround(width * scale)) & ~1;
    const int to_height = static_cast<int>(std::lround(height * scale)) & ~1;
    if (to_width > 0 && to_height > 0) {
      pixels = share->shrinker.Run(pixels, stride, width, height, to_width,
                                   to_height);
      width = to_width;
      height = to_height;
      stride = 4 * to_width;
    }
  }
  const size_t luma = static_cast<size_t>(width) * height;
  share->i420.resize(luma + luma / 2);
  uint8_t* y = share->i420.data();
  uint8_t* u = y + luma;
  uint8_t* v = u + luma / 4;
  const GstVideoFormat format = GST_VIDEO_INFO_FORMAT(&info);
  if (format == GST_VIDEO_FORMAT_RGBx || format == GST_VIDEO_FORMAT_RGBA) {
    ToI420<0, 2>(pixels, stride, width, height, y, u, v);
  } else {
    ToI420<2, 0>(pixels, stride, width, height, y, u, v);
  }
  gst_video_frame_unmap(&frame);
  share->video->OnCapturedFrame(RTCVideoFrame::Create(
      width, height, y, width, u, width / 2, v, width / 2));
  return GST_FLOW_OK;
}

gboolean PipelineMessage(GstBus* bus, GstMessage* message, gpointer) {
  if (GST_MESSAGE_TYPE(message) == GST_MESSAGE_ERROR) {
    g_autoptr(GError) error = nullptr;
    gst_message_parse_error(message, &error, nullptr);
    g_warning("The screen share broke off: %s", error->message);
  } else if (GST_MESSAGE_TYPE(message) != GST_MESSAGE_EOS) {
    return G_SOURCE_CONTINUE;
  }
  // Removed by returning, not by End().
  if (g_share != nullptr) g_share->pipeline_watch = 0;
  EndedOutside(GST_MESSAGE_TYPE(message) == GST_MESSAGE_ERROR);
  return G_SOURCE_REMOVE;
}

// The picture of PipeWire's node as a video track in the stream.
bool StartPicture(Share* share, guint32 node) {
  scoped_refptr<RTCMediaStream> stream = Plugin::Stream(share->stream_id);
  RTCPeerConnectionFactory* factory = Plugin::Factory();
  if (!stream || factory == nullptr) return false;

  // Plain memory rather than DMA-BUF. A still screen sends no frames, so the
  // last one repeats for whoever starts watching later.
  g_autofree gchar* description = g_strdup_printf(
      "pipewiresrc fd=%d path=%u do-timestamp=true keepalive-time=200 ! "
      "video/x-raw,format={BGRx,BGRA,RGBx,RGBA},max-framerate=%d/1 ! "
      "appsink name=sink sync=false max-buffers=1 drop=true",
      share->remote, node, static_cast<int>(share->fps));
  g_autoptr(GError) error = nullptr;
  share->pipeline = gst_parse_launch(description, &error);
  if (error != nullptr || share->pipeline == nullptr) {
    g_warning("Cannot read the shared screen: %s",
              error != nullptr ? error->message : "no pipeline");
    return false;
  }

  g_autofree gchar* id = g_uuid_string_random();
  share->video = factory->CreateCustomVideoSource(
      id, libwebrtc::RTCMediaConstraints::Create());
  if (!share->video) return false;

  g_autoptr(GstElement) sink =
      gst_bin_get_by_name(GST_BIN(share->pipeline), "sink");
  GstAppSinkCallbacks callbacks = {};
  callbacks.new_sample = NewSample;
  gst_app_sink_set_callbacks(GST_APP_SINK(sink), &callbacks, share, nullptr);
  g_autoptr(GstBus) messages = gst_element_get_bus(share->pipeline);
  share->pipeline_watch = gst_bus_add_watch(messages, PipelineMessage, nullptr);
  if (gst_element_set_state(share->pipeline, GST_STATE_PLAYING) ==
      GST_STATE_CHANGE_FAILURE) {
    return false;
  }
  stream->AddTrack(factory->CreateVideoTrack(share->video, id));
  return true;
}

// The portal answers a request with a signal, at a path known beforehand, so
// it is listened to before asking.
std::string ExpectResponse(Share* share, GDBusSignalCallback answered) {
  Unsubscribe(share, &share->response_signal);
  std::string token = "wisetalk" + std::to_string(g_random_int());
  std::string sender = g_dbus_connection_get_unique_name(share->bus) + 1;
  std::replace(sender.begin(), sender.end(), '.', '_');
  const std::string path =
      std::string(kPortalPath) + "/request/" + sender + "/" + token;
  share->response_signal = g_dbus_connection_signal_subscribe(
      share->bus, kPortal, kRequest, "Response", path.c_str(), nullptr,
      G_DBUS_SIGNAL_FLAGS_NONE, answered, share, nullptr);
  return token;
}

// What a request brought, or null when the person or the portal refused.
GVariant* Results(GVariant* parameters) {
  guint32 response = 2;
  GVariant* results = nullptr;
  g_variant_get(parameters, "(u@a{sv})", &response, &results);
  if (response != 0) g_clear_pointer(&results, g_variant_unref);
  return results;
}

// The reply of a call that only starts a request; its answer comes later.
void Asked(GObject* bus, GAsyncResult* result, gpointer) {
  g_autoptr(GError) error = nullptr;
  g_autoptr(GVariant) reply =
      g_dbus_connection_call_finish(G_DBUS_CONNECTION(bus), result, &error);
  if (reply != nullptr ||
      g_error_matches(error, G_IO_ERROR, G_IO_ERROR_CANCELLED)) {
    return;
  }
  g_warning("The screen share portal refused: %s", error->message);
  End("unavailable");
}

void Ask(Share* share, const char* method, GVariant* parameters) {
  g_dbus_connection_call(share->bus, kPortal, kPortalPath, kScreenCast, method,
                         parameters, nullptr, G_DBUS_CALL_FLAGS_NONE, -1,
                         share->cancellable, Asked, nullptr);
}

struct Remote {
  Share* share;
  guint32 node;
};

void RemoteOpened(GObject* bus, GAsyncResult* result, gpointer user_data) {
  std::unique_ptr<Remote> remote(static_cast<Remote*>(user_data));
  g_autoptr(GError) error = nullptr;
  g_autoptr(GUnixFDList) descriptors = nullptr;
  g_autoptr(GVariant) reply = g_dbus_connection_call_with_unix_fd_list_finish(
      G_DBUS_CONNECTION(bus), &descriptors, result, &error);
  if (reply == nullptr) {
    if (g_error_matches(error, G_IO_ERROR, G_IO_ERROR_CANCELLED)) return;
    g_warning("Cannot reach the shared screen: %s", error->message);
    End("failed");
    return;
  }
  gint32 index = -1;
  g_variant_get(reply, "(h)", &index);
  Share* share = remote->share;
  if (descriptors != nullptr) {
    share->remote = g_unix_fd_list_get(descriptors, index, nullptr);
  }
  if (share->remote < 0 || !StartPicture(share, remote->node)) {
    End("failed");
    return;
  }
  Answer(share, "shared");
}

void Picked(GDBusConnection*, const gchar*, const gchar*, const gchar*,
            const gchar*, GVariant* parameters, gpointer user_data) {
  Share* share = static_cast<Share*>(user_data);
  g_autoptr(GVariant) results = Results(parameters);
  g_autoptr(GVariant) streams =
      results == nullptr
          ? nullptr
          : g_variant_lookup_value(results, "streams",
                                   G_VARIANT_TYPE("a(ua{sv})"));
  if (streams == nullptr || g_variant_n_children(streams) == 0) {
    End("cancelled");
    return;
  }
  guint32 node = 0;
  g_variant_get_child(streams, 0, "(ua{sv})", &node, nullptr);
  GVariantBuilder options;
  g_variant_builder_init(&options, G_VARIANT_TYPE_VARDICT);
  g_dbus_connection_call_with_unix_fd_list(
      share->bus, kPortal, kPortalPath, kScreenCast, "OpenPipeWireRemote",
      g_variant_new("(oa{sv})", share->session.c_str(), &options),
      G_VARIANT_TYPE("(h)"), G_DBUS_CALL_FLAGS_NONE, -1, nullptr,
      share->cancellable, RemoteOpened, new Remote{share, node});
}

void SourcesSelected(GDBusConnection*, const gchar*, const gchar*,
                     const gchar*, const gchar*, GVariant* parameters,
                     gpointer user_data) {
  Share* share = static_cast<Share*>(user_data);
  g_autoptr(GVariant) results = Results(parameters);
  if (results == nullptr) {
    End("unavailable");
    return;
  }
  const std::string token = ExpectResponse(share, Picked);
  GVariantBuilder options;
  g_variant_builder_init(&options, G_VARIANT_TYPE_VARDICT);
  g_variant_builder_add(&options, "{sv}", "handle_token",
                        g_variant_new_string(token.c_str()));
  Ask(share, "Start",
      g_variant_new("(osa{sv})", share->session.c_str(), "", &options));
}

void SessionClosed(GDBusConnection*, const gchar*, const gchar*, const gchar*,
                   const gchar*, GVariant*, gpointer user_data) {
  // Before the picture started, this is only the person backing out.
  if (static_cast<Share*>(user_data)->call != nullptr) {
    End("cancelled");
  } else {
    EndedOutside(false);
  }
}

void SessionCreated(GDBusConnection*, const gchar*, const gchar*, const gchar*,
                    const gchar*, GVariant* parameters, gpointer user_data) {
  Share* share = static_cast<Share*>(user_data);
  g_autoptr(GVariant) results = Results(parameters);
  const gchar* session = nullptr;
  if (results == nullptr ||
      !g_variant_lookup(results, "session_handle", "&s", &session)) {
    End("unavailable");
    return;
  }
  share->session = session;
  share->closed_signal = g_dbus_connection_signal_subscribe(
      share->bus, kPortal, kSession, "Closed", session, nullptr,
      G_DBUS_SIGNAL_FLAGS_NONE, SessionClosed, share, nullptr);
  const std::string token = ExpectResponse(share, SourcesSelected);
  GVariantBuilder options;
  g_variant_builder_init(&options, G_VARIANT_TYPE_VARDICT);
  g_variant_builder_add(&options, "{sv}", "handle_token",
                        g_variant_new_string(token.c_str()));
  g_variant_builder_add(
      &options, "{sv}", "types",
      g_variant_new_uint32(share->source_types & kMonitorsAndWindows));
  if (share->cursor_modes & kCursorInPicture) {
    g_variant_builder_add(&options, "{sv}", "cursor_mode",
                          g_variant_new_uint32(kCursorInPicture));
  }
  Ask(share, "SelectSources",
      g_variant_new("(oa{sv})", share->session.c_str(), &options));
}

void PropertiesRead(GObject* bus, GAsyncResult* result, gpointer user_data) {
  g_autoptr(GError) error = nullptr;
  g_autoptr(GVariant) reply =
      g_dbus_connection_call_finish(G_DBUS_CONNECTION(bus), result, &error);
  if (g_error_matches(error, G_IO_ERROR, G_IO_ERROR_CANCELLED)) return;
  Share* share = static_cast<Share*>(user_data);
  if (reply != nullptr) {
    g_autoptr(GVariant) properties = g_variant_get_child_value(reply, 0);
    g_variant_lookup(properties, "AvailableSourceTypes", "u",
                     &share->source_types);
    g_variant_lookup(properties, "AvailableCursorModes", "u",
                     &share->cursor_modes);
  }
  if ((share->source_types & kMonitorsAndWindows) == 0) {
    End("unavailable");
    return;
  }
  const std::string token = ExpectResponse(share, SessionCreated);
  GVariantBuilder options;
  g_variant_builder_init(&options, G_VARIANT_TYPE_VARDICT);
  g_variant_builder_add(&options, "{sv}", "handle_token",
                        g_variant_new_string(token.c_str()));
  g_variant_builder_add(&options, "{sv}", "session_handle_token",
                        g_variant_new_string(token.c_str()));
  Ask(share, "CreateSession", g_variant_new("(a{sv})", &options));
}

void BusReady(GObject*, GAsyncResult* result, gpointer user_data) {
  g_autoptr(GError) error = nullptr;
  GDBusConnection* bus = g_bus_get_finish(result, &error);
  if (g_error_matches(error, G_IO_ERROR, G_IO_ERROR_CANCELLED)) return;
  Share* share = static_cast<Share*>(user_data);
  share->bus = bus;
  if (bus == nullptr) {
    End("unavailable");
    return;
  }
  g_dbus_connection_call(bus, kPortal, kPortalPath,
                         "org.freedesktop.DBus.Properties", "GetAll",
                         g_variant_new("(s)", kScreenCast),
                         G_VARIANT_TYPE("(a{sv})"), G_DBUS_CALL_FLAGS_NONE, -1,
                         share->cancellable, PropertiesRead, share);
}

// Whether GStreamer and its PipeWire plugin are here; the plugin comes in a
// package of its own.
bool CanReadPicture() {
  if (!gst_init_check(nullptr, nullptr, nullptr)) return false;
  g_autoptr(GstElementFactory) source =
      gst_element_factory_find("pipewiresrc");
  return source != nullptr;
}

void Start(FlMethodCall* call) {
  End("cancelled");
  FlValue* arguments = fl_method_call_get_args(call);
  FlValue* stream = fl_value_lookup_string(arguments, "stream");
  FlValue* fps = fl_value_lookup_string(arguments, "fps");
  FlValue* shrink = fl_value_lookup_string(arguments, "shrink");
  if (!CanReadPicture()) {
    g_autoptr(FlValue) outcome = fl_value_new_string("no-plugin");
    fl_method_call_respond_success(call, outcome, nullptr);
    return;
  }
  g_share = new Share();
  g_share->call = FL_METHOD_CALL(g_object_ref(call));
  g_share->cancellable = g_cancellable_new();
  g_share->stream_id = fl_value_get_string(stream);
  g_share->fps = fl_value_get_int(fps);
  g_share->shrink = fl_value_get_bool(shrink);
  g_bus_get(G_BUS_TYPE_SESSION, g_share->cancellable, BusReady, g_share);
}

// Records the system's sound into the stream, for screen_sound.rs to move
// onto the mix without the call; null when it can't.
std::unique_ptr<LoopbackCapturer> RecordSound(const std::string& stream_id) {
  RTCPeerConnectionFactory* factory = Plugin::Factory();
  scoped_refptr<RTCMediaStream> stream = Plugin::Stream(stream_id);
  if (!stream || factory == nullptr) return nullptr;
  libwebrtc::RTCAudioOptions untouched;
  untouched.echo_cancellation = false;
  untouched.auto_gain_control = false;
  untouched.noise_suppression = false;
  g_autofree gchar* id = g_uuid_string_random();
  auto source = factory->CreateAudioSource(
      id, libwebrtc::RTCAudioSource::SourceType::kCustom, untouched);
  auto capturer = flutter_webrtc_plugin::CreateLoopbackCapturer("");
  if (!capturer || !capturer->Start(source)) return nullptr;
  stream->AddTrack(factory->CreateAudioTrack(source, id));
  return capturer;
}

bool AddSound() {
  if (g_share == nullptr || g_share->sound) return false;
  g_share->sound = RecordSound(g_share->stream_id);
  return g_share->sound != nullptr;
}

void StopSound() {
  if (g_sound) g_sound->Stop();
  g_sound.reset();
}

void MethodCalled(FlMethodChannel*, FlMethodCall* call, gpointer) {
  const gchar* method = fl_method_call_get_name(call);
  if (g_strcmp0(method, "start") == 0) {
    Start(call);
  } else if (g_strcmp0(method, "sound") == 0) {
    g_autoptr(FlValue) added = fl_value_new_bool(AddSound());
    fl_method_call_respond_success(call, added, nullptr);
  } else if (g_strcmp0(method, "stop") == 0) {
    End("cancelled");
    fl_method_call_respond_success(call, nullptr, nullptr);
  } else {
    fl_method_call_respond_not_implemented(call, nullptr);
  }
}

// Which program it is, screen_sound.rs knows.
void SoundMethodCalled(FlMethodChannel*, FlMethodCall* call, gpointer) {
  const gchar* method = fl_method_call_get_name(call);
  if (g_strcmp0(method, "start") == 0) {
    StopSound();
    FlValue* stream =
        fl_value_lookup_string(fl_method_call_get_args(call), "stream");
    g_sound = RecordSound(fl_value_get_string(stream));
    g_autoptr(FlValue) started = fl_value_new_bool(g_sound != nullptr);
    fl_method_call_respond_success(call, started, nullptr);
  } else if (g_strcmp0(method, "stop") == 0) {
    StopSound();
    fl_method_call_respond_success(call, nullptr, nullptr);
  } else if (g_strcmp0(method, "cleanVoice") == 0) {
    g_autoptr(FlValue) hooked = fl_value_new_bool(
        HookVoice(flutter_webrtc_plugin_get_shared_instance(),
                  fl_value_get_int(fl_method_call_get_args(call))));
    fl_method_call_respond_success(call, hooked, nullptr);
  } else if (g_strcmp0(method, "mixSpeech") == 0) {
    g_autoptr(FlValue) hooked = fl_value_new_bool(
        HookSpeech(flutter_webrtc_plugin_get_shared_instance(),
                   fl_value_get_int(fl_method_call_get_args(call))));
    fl_method_call_respond_success(call, hooked, nullptr);
  } else {
    fl_method_call_respond_not_implemented(call, nullptr);
  }
}

}  // namespace

void screen_share_register(FlBinaryMessenger* messenger) {
  g_autoptr(FlStandardMethodCodec) codec = fl_standard_method_codec_new();
  g_channel = fl_method_channel_new(messenger,
                                    "net.wiseless.wisetalk/screen_share",
                                    FL_METHOD_CODEC(codec));
  fl_method_channel_set_method_call_handler(g_channel, MethodCalled, nullptr,
                                            nullptr);
  // Lives as long as the application, as the one above.
  FlMethodChannel* sound = fl_method_channel_new(
      messenger, "net.wiseless.wisetalk/app_sound", FL_METHOD_CODEC(codec));
  fl_method_channel_set_method_call_handler(sound, SoundMethodCalled, nullptr,
                                            nullptr);
}
