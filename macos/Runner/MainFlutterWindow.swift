import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  private var dockIcon: DarkDockIcon?
  private var windowChannel: FlutterMethodChannel?
  private var screenSound: ScreenSoundChannel?

  /// Closing the window only hides it.
  private(set) var keepRunning = false

  /// Where the window was before it became the small one.
  private var dockedFrame: NSRect?

  /// What waits for the window to come out of full screen, which is animated.
  private var afterFullScreen: (() -> Void)?

  private func leaveFullScreen(then action: @escaping () -> Void) {
    let leaving = afterFullScreen != nil
    afterFullScreen = action
    if !leaving { toggleFullScreen(nil) }
  }

  @objc private func runAfterFullScreen(_ notification: Notification) {
    let action = afterFullScreen
    afterFullScreen = nil
    action?()
  }

  /// A small window over the others for a shared screen, or back (WLK-65).
  private func setFloating(_ on: Bool) {
    if on == (dockedFrame != nil) {
      if !on { afterFullScreen = nil }
      return
    }
    if !on {
      level = .normal
      setFrame(dockedFrame!, display: true)
      dockedFrame = nil
      return
    }
    if styleMask.contains(.fullScreen) {
      leaveFullScreen { [weak self] in self?.setFloating(true) }
      return
    }
    dockedFrame = frame
    level = .floating
    let area = (screen ?? NSScreen.main)?.visibleFrame ?? frame
    let size = NSSize(width: 480, height: 298)
    setFrame(
      NSRect(
        x: area.maxX - size.width - 16, y: area.minY + 16,
        width: size.width, height: size.height),
      display: true)
  }

  override func close() {
    if keepRunning && styleMask.contains(.fullScreen) {
      // Hidden, its space would stay behind, black.
      leaveFullScreen { [weak self] in self?.orderOut(nil) }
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

    NotificationCenter.default.addObserver(
      self, selector: #selector(runAfterFullScreen),
      name: NSWindow.didExitFullScreenNotification, object: self)

    // net.wiseless.wisetalk/window: "present", "fullScreen" on or off for a
    // video, "floating" on or off for the small window, and "keepRunning" on
    // or off for closing (lib/data/app_window.dart).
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
      case "floating":
        window.setFloating(on)
      case "keepRunning":
        window.keepRunning = on
      case "present":
        NSApp.activate(ignoringOtherApps: true)
        if window.isMiniaturized { window.deminiaturize(nil) }
        window.makeKeyAndOrderFront(nil)
      default:
        return result(FlutterMethodNotImplemented)
      }
      result(nil)
    }
    windowChannel = channel
    screenSound = ScreenSoundChannel(
      messenger: flutterViewController.engine.binaryMessenger)

    super.awakeFromNib()
  }
}
