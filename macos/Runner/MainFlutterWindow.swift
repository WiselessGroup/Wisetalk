import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  private var dockIcon: DarkDockIcon?
  private var windowChannel: FlutterMethodChannel?

  /// Closing the window only hides it.
  private(set) var keepRunning = false

  override func close() {
    if keepRunning && styleMask.contains(.fullScreen) {
      // Hidden, its space would stay behind, black.
      toggleFullScreen(nil)
    } else if keepRunning {
      orderOut(nil)
    } else {
      super.close()
    }
  }

  override func awakeFromNib() {
    // macOS 26 draws AppIcon.icon light or dark itself, in the Dock, Finder
    // and Launchpad alike; a picture set here would replace it with a flat
    // one (WLK-59).
    if #unavailable(macOS 26) {
      dockIcon = DarkDockIcon()
    }

    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    RegisterGeneratedPlugins(registry: flutterViewController)

    // net.wiseless.wisetalk/window: "present", "fullScreen" on or off for a
    // video, and "keepRunning" on or off for closing (lib/data/app_window.dart).
    let channel = FlutterMethodChannel(
      name: "net.wiseless.wisetalk/window",
      binaryMessenger: flutterViewController.engine.binaryMessenger)
    channel.setMethodCallHandler { [weak self] call, result in
      guard let window = self else { return result(nil) }
      let on = call.arguments as? Bool ?? false
      switch call.method {
      case "fullScreen":
        if window.styleMask.contains(.fullScreen) != on {
          window.toggleFullScreen(nil)
        }
      case "keepRunning":
        window.keepRunning = on
      case "present":
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
      default:
        return result(FlutterMethodNotImplemented)
      }
      result(nil)
    }
    windowChannel = channel

    super.awakeFromNib()
  }
}
