#include "flutter_window.h"

#include <flutter/standard_method_codec.h>

#include <optional>

#include "flutter/generated_plugin_registrant.h"

FlutterWindow::FlutterWindow(const flutter::DartProject& project)
    : project_(project) {}

FlutterWindow::~FlutterWindow() {}

bool FlutterWindow::OnCreate() {
  if (!Win32Window::OnCreate()) {
    return false;
  }

  RECT frame = GetClientArea();

  // The size here must match the window dimensions to avoid unnecessary surface
  // creation / destruction in the startup path.
  flutter_controller_ = std::make_unique<flutter::FlutterViewController>(
      frame.right - frame.left, frame.bottom - frame.top, project_);
  // Ensure that basic setup of the controller was successful.
  if (!flutter_controller_->engine() || !flutter_controller_->view()) {
    return false;
  }
  RegisterPlugins(flutter_controller_->engine());
  SetChildContent(flutter_controller_->view()->GetNativeWindow());

  window_channel_ =
      std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
          flutter_controller_->engine()->messenger(),
          "net.wiseless.wisetalk/window",
          &flutter::StandardMethodCodec::GetInstance());
  window_channel_->SetMethodCallHandler(
      [this](const flutter::MethodCall<flutter::EncodableValue>& call,
             std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>>
                 result) {
        const auto* on = std::get_if<bool>(call.arguments());
        if (call.method_name() == "fullScreen") {
          SetFullScreen(on != nullptr && *on);
        } else if (call.method_name() == "floating") {
          SetFloating(on != nullptr && *on);
        } else if (call.method_name() == "keepRunning") {
          keep_running_ = on != nullptr && *on;
        } else if (call.method_name() == "present") {
          Present();
        } else {
          result->NotImplemented();
          return;
        }
        result->Success();
      });
  app_sound_ =
      std::make_unique<AppSound>(flutter_controller_->engine()->messenger());

  flutter_controller_->engine()->SetNextFrameCallback([&]() {
    this->Show();
  });

  // Flutter can complete the first frame before the "show window" callback is
  // registered. The following call ensures a frame is pending to ensure the
  // window is shown. It is a no-op if the first frame hasn't completed yet.
  flutter_controller_->ForceRedraw();

  return true;
}

void FlutterWindow::SetFullScreen(bool on) {
  HWND hwnd = GetHandle();
  if (hwnd == nullptr || on == full_screen_) {
    return;
  }
  if (on) {
    MONITORINFO monitor{sizeof(MONITORINFO)};
    if (!GetWindowPlacement(hwnd, &saved_placement_) ||
        !GetMonitorInfo(MonitorFromWindow(hwnd, MONITOR_DEFAULTTONEAREST),
                        &monitor)) {
      return;
    }
    saved_style_ = GetWindowLongPtr(hwnd, GWL_STYLE);
    SetWindowLongPtr(hwnd, GWL_STYLE, saved_style_ & ~WS_OVERLAPPEDWINDOW);
    const RECT& area = monitor.rcMonitor;
    SetWindowPos(hwnd, HWND_TOP, area.left, area.top, area.right - area.left,
                 area.bottom - area.top,
                 SWP_NOOWNERZORDER | SWP_FRAMECHANGED);
  } else {
    SetWindowLongPtr(hwnd, GWL_STYLE, saved_style_);
    SetWindowPlacement(hwnd, &saved_placement_);
    SetWindowPos(hwnd, nullptr, 0, 0, 0, 0,
                 SWP_NOMOVE | SWP_NOSIZE | SWP_NOZORDER | SWP_NOOWNERZORDER |
                     SWP_FRAMECHANGED);
  }
  full_screen_ = on;
}

void FlutterWindow::SetFloating(bool on) {
  HWND hwnd = GetHandle();
  if (hwnd == nullptr || on == floating_) {
    return;
  }
  if (on) {
    MONITORINFO monitor{sizeof(MONITORINFO)};
    if (!GetWindowPlacement(hwnd, &docked_placement_) ||
        !GetMonitorInfo(MonitorFromWindow(hwnd, MONITOR_DEFAULTTONEAREST),
                        &monitor)) {
      return;
    }
    if (IsZoomed(hwnd)) {
      ShowWindow(hwnd, SW_RESTORE);
    }
    const int dpi = static_cast<int>(FlutterDesktopGetDpiForHWND(hwnd));
    const int width = MulDiv(480, dpi, 96);
    const int height = MulDiv(310, dpi, 96);
    const int margin = MulDiv(16, dpi, 96);
    const RECT& area = monitor.rcWork;
    SetWindowPos(hwnd, HWND_TOPMOST, area.right - width - margin,
                 area.bottom - height - margin, width, height, 0);
  } else {
    SetWindowPos(hwnd, HWND_NOTOPMOST, 0, 0, 0, 0,
                 SWP_NOMOVE | SWP_NOSIZE | SWP_NOACTIVATE);
    // The share may end while the window is hidden or minimized: it keeps
    // its old place and stays out of sight.
    const bool maximized = docked_placement_.showCmd == SW_SHOWMAXIMIZED;
    if (!IsWindowVisible(hwnd)) {
      docked_placement_.showCmd = SW_HIDE;
      maximize_when_shown_ = maximized;
    } else if (IsIconic(hwnd)) {
      docked_placement_.showCmd = SW_SHOWMINNOACTIVE;
      if (maximized) {
        docked_placement_.flags |= WPF_RESTORETOMAXIMIZED;
      }
    } else if (docked_placement_.showCmd == SW_SHOWNORMAL) {
      docked_placement_.showCmd = SW_SHOWNOACTIVATE;
    }
    SetWindowPlacement(hwnd, &docked_placement_);
  }
  floating_ = on;
}

void FlutterWindow::Present() {
  HWND hwnd = GetHandle();
  if (hwnd == nullptr) {
    return;
  }
  ShowWindow(hwnd, IsIconic(hwnd) ? SW_RESTORE : SW_SHOW);
  SetForegroundWindow(hwnd);
}

void FlutterWindow::OnDestroy() {
  window_channel_ = nullptr;
  // Before the engine, which takes WebRTC with it.
  app_sound_ = nullptr;
  if (flutter_controller_) {
    flutter_controller_ = nullptr;
  }

  Win32Window::OnDestroy();
}

LRESULT
FlutterWindow::MessageHandler(HWND hwnd, UINT const message,
                              WPARAM const wparam,
                              LPARAM const lparam) noexcept {
  // Ahead of Flutter, which quits on it.
  if (message == WM_CLOSE && keep_running_) {
    ShowWindow(hwnd, SW_HIDE);
    return 0;
  }

  if (message == WM_SHOWWINDOW && wparam && maximize_when_shown_) {
    maximize_when_shown_ = false;
    PostMessage(hwnd, WM_SYSCOMMAND, SC_MAXIMIZE, 0);
  }

  // Give Flutter, including plugins, an opportunity to handle window messages.
  if (flutter_controller_) {
    std::optional<LRESULT> result =
        flutter_controller_->HandleTopLevelWindowProc(hwnd, message, wparam,
                                                      lparam);
    if (result) {
      return *result;
    }
  }

  switch (message) {
    case WM_FONTCHANGE:
      flutter_controller_->engine()->ReloadSystemFonts();
      break;
  }

  return Win32Window::MessageHandler(hwnd, message, wparam, lparam);
}
