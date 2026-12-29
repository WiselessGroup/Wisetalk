#ifndef RUNNER_FLUTTER_WINDOW_H_
#define RUNNER_FLUTTER_WINDOW_H_

#include <flutter/dart_project.h>
#include <flutter/encodable_value.h>
#include <flutter/flutter_view_controller.h>
#include <flutter/method_channel.h>

#include <memory>

#include "app_sound.h"
#include "win32_window.h"

// A window that does nothing but host a Flutter view.
class FlutterWindow : public Win32Window {
 public:
  // Creates a new FlutterWindow hosting a Flutter view running |project|.
  explicit FlutterWindow(const flutter::DartProject& project);
  virtual ~FlutterWindow();

 protected:
  // Win32Window:
  bool OnCreate() override;
  void OnDestroy() override;
  LRESULT MessageHandler(HWND window, UINT const message, WPARAM const wparam,
                         LPARAM const lparam) noexcept override;

 private:
  // The project to run.
  flutter::DartProject project_;

  // The Flutter instance hosted by this window.
  std::unique_ptr<flutter::FlutterViewController> flutter_controller_;

  // net.wiseless.wisetalk/window: "present", "fullScreen" on or off for a
  // video, "floating" on or off for the small window, and "keepRunning" on or
  // off for closing (lib/data/app_window.dart).
  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>>
      window_channel_;

  std::unique_ptr<AppSound> app_sound_;

  // Covers the whole monitor without a frame, or puts the window back as
  // it was.
  void SetFullScreen(bool on);

  // A small window over the others for a shared screen, or back (WLK-65).
  void SetFloating(bool on);

  bool floating_ = false;
  WINDOWPLACEMENT docked_placement_{sizeof(WINDOWPLACEMENT)};
  // It was maximized before, and hidden when it stopped being the small one.
  bool maximize_when_shown_ = false;

  // Shows the window, hidden or minimized, and brings it forward.
  void Present();

  // Closing the window only hides it.
  bool keep_running_ = false;

  // How the window was before going full screen.
  bool full_screen_ = false;
  LONG_PTR saved_style_ = 0;
  WINDOWPLACEMENT saved_placement_{sizeof(WINDOWPLACEMENT)};
};

#endif  // RUNNER_FLUTTER_WINDOW_H_
