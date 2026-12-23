import CoreMedia
import FlutterMacOS
import ScreenCaptureKit
import WebRTC
import flutter_webrtc

/// net.wiseless.wisetalk/screen_sound (lib/data/screen_sound.dart).
final class ScreenSoundChannel {
  private let channel: FlutterMethodChannel
  /// A ScreenSound, which a stored property can't say before macOS 13.
  private var running: AnyObject?
  /// Bumped by every start and stop, so a start still waiting for the system
  /// knows it is over.
  private var attempt = 0

  init(messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(
      name: "net.wiseless.wisetalk/screen_sound", binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      guard #available(macOS 13.0, *), let self = self else {
        return result(call.method == "start" ? false : nil)
      }
      self.handle(call, result)
    }
  }

  @available(macOS 13.0, *)
  private func handle(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
    let arguments = call.arguments as? [String: Any]
    switch call.method {
    case "start":
      stop()
      let mine = attempt
      let source = arguments?["source"] as? String
      Task { @MainActor in
        guard let sound = await ScreenSound.start(source: source) else {
          return result(false)
        }
        guard mine == self.attempt else {
          sound.stop()
          return result(false)
        }
        self.running = sound
        result(true)
      }
    case "microphone":
      (running as? ScreenSound)?.setMicrophone(arguments?["on"] as? Bool ?? true)
      result(nil)
    case "stop":
      stop()
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  @available(macOS 13.0, *)
  private func stop() {
    attempt += 1
    (running as? ScreenSound)?.stop()
    running = nil
  }
}

/// The shared screen's sound on macOS (WLK-60): what other apps play, or the
/// shared window's app alone, recorded by ScreenCaptureKit and mixed into what
/// the microphone sends after WebRTC has cleaned the voice up. Wisetalk's own
/// sound stays out, the call's voices with it.
///
/// WebRTC's Objective-C build records from one place, the microphone, and
/// every audio track carries that, so the sound can't have a track of its own;
/// the same as on Android (ScreenSound.kt).
@available(macOS 13.0, *)
final class ScreenSound: NSObject, ExternalAudioProcessingDelegate, SCStreamOutput {
  private static let rate = 48000
  /// Sound buffered before it starts or after it ran dry, against gaps.
  private static let primed = ScreenSound.rate * 40 / 1000
  /// More than this waiting means the clocks drifted: the oldest goes.
  private static let most = ScreenSound.rate * 200 / 1000

  private let queue = DispatchQueue(label: "net.wiseless.wisetalk.screen-sound")
  private var stream: SCStream?

  // Filled by the recording, emptied by WebRTC every 10 ms.
  private let lock = NSLock()
  private var ring = [Float](repeating: 0, count: ScreenSound.most)
  private var first = 0
  private var count = 0
  private var flowing = false
  private var microphone = true

  /// Starts recording for the shared screen or window with this id, as
  /// flutter_webrtc lists them; nil when the system doesn't let it.
  static func start(source: String?) async -> ScreenSound? {
    do {
      let content = try await SCShareableContent.excludingDesktopWindows(
        false, onScreenWindowsOnly: false)
      let filter: SCContentFilter
      let window = content.windows.first { String($0.windowID) == source }
      if let window = window,
        !content.displays.contains(where: { String($0.displayID) == source })
      {
        filter = SCContentFilter(desktopIndependentWindow: window)
      } else if let display = content.displays.first {
        // Sound has no place on a screen: any display brings all of it.
        filter = SCContentFilter(
          display: display, excludingApplications: [], exceptingWindows: [])
      } else {
        return nil
      }

      let configuration = SCStreamConfiguration()
      configuration.capturesAudio = true
      configuration.excludesCurrentProcessAudio = true
      configuration.sampleRate = rate
      configuration.channelCount = 1
      // A stream always has a picture too: the least of it, thrown away.
      configuration.width = 2
      configuration.height = 2
      configuration.minimumFrameInterval = CMTime(value: 1, timescale: 1)

      let sound = ScreenSound()
      let stream = SCStream(filter: filter, configuration: configuration, delegate: nil)
      try stream.addStreamOutput(sound, type: .audio, sampleHandlerQueue: sound.queue)
      try stream.addStreamOutput(sound, type: .screen, sampleHandlerQueue: sound.queue)
      try await stream.startCapture()
      sound.stream = stream
      AudioManager.sharedInstance().capturePostProcessingAdapter.addProcessing(sound)
      return sound
    } catch {
      NSLog("cannot record the screen's sound: %@", "\(error)")
      return nil
    }
  }

  func stop() {
    AudioManager.sharedInstance().capturePostProcessingAdapter.removeProcessing(self)
    stream?.stopCapture { _ in }
    stream = nil
  }

  /// Whether the voice goes out too, or the screen's sound alone.
  func setMicrophone(_ on: Bool) {
    lock.lock()
    microphone = on
    lock.unlock()
  }

  func stream(
    _ stream: SCStream, didOutputSampleBuffer sampleBuffer: CMSampleBuffer,
    of type: SCStreamOutputType
  ) {
    guard type == .audio, sampleBuffer.isValid else { return }
    let frames = sampleBuffer.numSamples
    try? sampleBuffer.withAudioBufferList { buffers, _ in
      lock.lock()
      defer { lock.unlock() }
      for frame in 0..<frames {
        var sum: Float = 0
        var channels = 0
        for buffer in buffers {
          let width = Int(buffer.mNumberChannels)
          guard let data = buffer.mData?.assumingMemoryBound(to: Float.self),
            (frame + 1) * width * MemoryLayout<Float>.size <= Int(buffer.mDataByteSize)
          else { continue }
          for channel in 0..<width { sum += data[frame * width + channel] }
          channels += width
        }
        if count == ring.count {
          first = (first + 1) % ring.count
          count -= 1
        }
        // WebRTC's floats are on the 16-bit scale.
        ring[(first + count) % ring.count] = channels == 0 ? 0 : sum / Float(channels) * 32768
        count += 1
      }
    }
  }

  func audioProcessingInitialize(withSampleRate sampleRateHz: Int, channels: Int) {}

  func audioProcessingRelease() {}

  /// 10 ms of the microphone, the voice in it already cleaned up.
  func audioProcessingProcess(_ audioBuffer: RTCAudioBuffer) {
    let frames = audioBuffer.frames
    guard frames > 0 else { return }
    lock.lock()
    defer { lock.unlock() }
    // shortcut: neighbours averaged when WebRTC runs below 48 kHz, a real
    // resampler if anyone hears it.
    let needed = ScreenSound.rate / 100
    if !flowing && count >= ScreenSound.primed { flowing = true }
    // Ran dry: wait for some sound again rather than crackle.
    if count < needed { flowing = false }
    for frame in 0..<frames {
      var mixed: Float = 0
      if flowing {
        let from = frame * needed / frames
        let to = max(from + 1, (frame + 1) * needed / frames)
        for at in from..<to { mixed += ring[(first + at) % ring.count] }
        mixed /= Float(to - from)
      }
      for channel in 0..<audioBuffer.channels {
        let samples = audioBuffer.rawBuffer(forChannel: channel)
        let voice = microphone ? samples[frame] : 0
        samples[frame] = min(max(voice + mixed, -32768), 32767)
      }
    }
    if flowing {
      first = (first + needed) % ring.count
      count -= needed
    }
  }
}
