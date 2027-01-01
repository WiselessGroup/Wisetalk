// What a person sets for themselves on this device: which microphone,
// camera and speakers, voice processing, how loud each person in a call is
// for them, which notifications to show, whether to show ping and loss,
// which spaces are folded, the keyboard shortcuts and the interface's
// language. The web client's Preferences, plus what only the app has.

import 'dart:async';
import 'dart:convert';
import 'dart:ui' show AppExitResponse;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../src/rust/api/voice.dart';
import 'crash_reports.dart' as reports;
import 'language.dart';
import 'protocol.dart';
import 'secrets.dart';
import 'servers.dart';
import 'shortcuts.dart';

const _key = 'preferences';

/// Stable key for per-person settings: the account, or the name for guests.
String personKey(Participant p) => p.account ?? 'guest:${p.displayName}';

class Preferences extends ChangeNotifier {
  Preferences(this._secrets) {
    language.addListener(() => appLanguage = language.value);
  }

  final Secrets _secrets;

  /// Device ids; `null` follows the system's default.
  String? microphone;
  String? camera;
  String? speaker;

  /// Android, which has no list of outputs: calls play on the loudspeaker
  /// rather than in the earpiece. A connected headset comes before both.
  bool speakerphone = true;

  /// Noise suppression, echo cancellation and automatic gain. Needs
  /// headphones when off.
  VoiceProcessing processing = VoiceProcessing.standard;

  /// The microphone opens only while the talk key or the microphone button is
  /// held.
  bool pushToTalk = false;

  /// Per person (see [personKey]): 0 to 2, 1 is unchanged.
  Map<String, double> volumes = {};

  /// Per person: muted only for me.
  Set<String> silenced = {};

  /// The same two for the sound they stream into a call, apart from the voice.
  Map<String, double> streamVolumes = {};
  Set<String> silencedStreams = {};

  /// Hoot when someone comes into or leaves my call, and tick when a
  /// shortcut turns something on or off.
  bool cues = true;

  /// Whether Howly, the owl who hosts the games, says aloud what she writes.
  bool howly = true;

  /// 0 to 1.
  double howlyVolume = 0.8;

  /// One of `tongues` (howly.dart); `null` follows the interface.
  String? howlyLanguage;

  /// Shortcuts bound to something other than their default; `null` for
  /// none at all. See [shortcut].
  Map<CallAction, KeyCombo?> shortcutChanges = {};

  /// Wayland: the actions the person let the desktop bind to keys; which
  /// keys, only the desktop knows (lib/data/portal_shortcuts.dart).
  Set<CallAction> portalShortcuts = {};

  /// System notifications while Wisetalk is in the background.
  bool notifyMessages = true;
  bool notifySummons = true;

  /// Desktop: closing the window leaves Wisetalk running (tray.dart).
  bool keepRunning = true;

  /// Android: keep a quiet connection while Wisetalk is closed, for
  /// summons (lib/data/stay_connected.dart). For accounts only.
  bool stayConnected = true;

  /// Android: the one-time question about battery optimization came.
  bool batteryAsked = false;

  /// Ping and loss next to the connection icon in a call, measured once a
  /// second while the window shows. Off: the icon alone costs nothing.
  bool showPingAndLoss = false;

  /// Share the sound with a screen or window, where the app can.
  bool screenSound = true;

  /// What the last screen share was tuned for: a ScreenQuality by name.
  String screenQuality = 'text';

  /// Send crash reports to the developers; off unless turned on.
  bool crashReports = false;

  /// Spaces folded in the channel list.
  Set<String> collapsed = {};

  /// The actions there is a use for now.
  Iterable<CallAction> get callActions =>
      CallAction.values.where((a) => a != CallAction.talk || pushToTalk);

  /// What [action] is bound to now, if anything.
  KeyCombo? shortcut(CallAction action) => shortcutChanges.containsKey(action)
      ? shortcutChanges[action]
      : action.defaultCombo;

  /// Binds [action] to [combo] (`null` for nothing), and saves.
  void setShortcut(CallAction action, KeyCombo? combo) {
    if (combo == action.defaultCombo) {
      shortcutChanges.remove(action);
    } else {
      shortcutChanges[action] = combo;
    }
    changed();
  }

  /// A key of `languages` (language.dart), `null` for the system's. Its own
  /// notifier: changing it rebuilds the whole app, a volume slider must not.
  final language = ValueNotifier<String?>(null);

  double volumeOf(Participant p) =>
      silenced.contains(personKey(p)) ? 0 : volumes[personKey(p)] ?? 1;

  double streamVolumeOf(Participant p) => silencedStreams.contains(personKey(p))
      ? 0
      : streamVolumes[personKey(p)] ?? 1;

  /// The store didn't answer: what it holds must not be written over.
  bool get unread => _unread;
  bool _unread = false;

  /// Done once [load] read what was saved, or found nothing.
  Future<void> get loaded => _loaded.future;
  final _loaded = Completer<void>();

  Future<void> load() async {
    try {
      await _read();
    } on SecretsUnavailable catch (e) {
      debugPrint('cannot read preferences: $e');
      _unread = true;
      return;
    }
    _unread = false;
    if (!_loaded.isCompleted) _loaded.complete();
  }

  Future<void> _read() async {
    final raw = await _secrets.read(_key);
    if (raw == null) return;
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      microphone = json['microphone'] as String?;
      camera = json['camera'] as String?;
      speaker = json['speaker'] as String?;
      speakerphone = json['speakerphone'] as bool? ?? true;
      processing = switch ((json['processing'], json['voice_isolation'])) {
        (false, _) => VoiceProcessing.off,
        (_, true) => VoiceProcessing.isolation,
        _ => VoiceProcessing.standard,
      };
      pushToTalk = json['push_to_talk'] as bool? ?? false;
      volumes = {
        for (final MapEntry(:key, :value)
            in (json['volumes'] as Map<String, dynamic>? ?? {}).entries)
          key: (value as num).toDouble(),
      };
      silenced = {
        for (final key in json['silenced'] as List<dynamic>? ?? [])
          key as String,
      };
      streamVolumes = {
        for (final MapEntry(:key, :value)
            in (json['stream_volumes'] as Map<String, dynamic>? ?? {}).entries)
          key: (value as num).toDouble(),
      };
      silencedStreams = {
        for (final key in json['silenced_streams'] as List<dynamic>? ?? [])
          key as String,
      };
      cues = json['cues'] as bool? ?? true;
      howly = json['howly'] as bool? ?? true;
      howlyVolume = (json['howly_volume'] as num?)?.toDouble() ?? 0.8;
      howlyLanguage = json['howly_language'] as String?;
      shortcutChanges = {
        for (final MapEntry(:key, :value)
            in (json['shortcuts'] as Map<String, dynamic>? ?? {}).entries)
          // Actions this version doesn't know are dropped.
          ?CallAction.values.asNameMap()[key]: value == null
              ? null
              : KeyCombo.parse(value as String),
      };
      portalShortcuts = {
        for (final name in json['portal_shortcuts'] as List<dynamic>? ?? [])
          ?CallAction.values.asNameMap()[name],
      };
      crashReports = json['crash_reports'] as bool? ?? false;
      showPingAndLoss = json['show_ping_and_loss'] as bool? ?? false;
      notifyMessages = json['notify_messages'] as bool? ?? true;
      notifySummons = json['notify_summons'] as bool? ?? true;
      keepRunning = json['keep_running'] as bool? ?? true;
      stayConnected = json['stay_connected'] as bool? ?? true;
      batteryAsked = json['battery_asked'] as bool? ?? false;
      screenSound = json['screen_sound'] as bool? ?? true;
      screenQuality = json['screen_quality'] as String? ?? 'text';
      collapsed = {
        for (final id in json['collapsed'] as List<dynamic>? ?? [])
          id as String,
      };
      language.value = json['language'] as String?;
      notifyListeners();
    } catch (e) {
      debugPrint('ignoring unreadable preferences: $e');
    }
  }

  @override
  void dispose() {
    unawaited(save());
    language.dispose();
    super.dispose();
  }

  /// Saves and tells everyone listening (the call applies the change).
  /// [sliding] while a slider moves: it is saved once it rests, since a
  /// write to the system's store may hold up the window.
  void changed({bool sliding = false}) {
    notifyListeners();
    _resting?.cancel();
    if (sliding) {
      _resting = Timer(const Duration(milliseconds: 500), _write);
    } else {
      unawaited(_write());
    }
  }

  Timer? _resting;

  /// Writes what a slider left unsaved, before the app goes.
  Future<void> save() async {
    if (!(_resting?.isActive ?? false)) return;
    _resting!.cancel();
    try {
      await _write();
    } on SecretsUnavailable catch (e) {
      debugPrint('cannot save preferences: $e');
    }
  }

  Future<void> _write() async {
    if (_unread) return;
    await _secrets.write(
      _key,
      jsonEncode({
        'microphone': microphone,
        'camera': camera,
        'speaker': speaker,
        'speakerphone': speakerphone,
        // Two, as versions before 2.0 read the first.
        'processing': processing != VoiceProcessing.off,
        'voice_isolation': processing == VoiceProcessing.isolation,
        'push_to_talk': pushToTalk,
        'volumes': volumes,
        'silenced': silenced.toList(),
        'stream_volumes': streamVolumes,
        'silenced_streams': silencedStreams.toList(),
        'cues': cues,
        'howly': howly,
        'howly_volume': howlyVolume,
        'howly_language': howlyLanguage,
        'shortcuts': {
          for (final MapEntry(:key, :value) in shortcutChanges.entries)
            key.name: value?.toString(),
        },
        'portal_shortcuts': [for (final a in portalShortcuts) a.name],
        'crash_reports': crashReports,
        'show_ping_and_loss': showPingAndLoss,
        'notify_messages': notifyMessages,
        'notify_summons': notifySummons,
        'keep_running': keepRunning,
        'stay_connected': stayConnected,
        'battery_asked': batteryAsked,
        'screen_sound': screenSound,
        'screen_quality': screenQuality,
        'collapsed': collapsed.toList(),
        'language': language.value,
      }),
    );
  }
}

/// Has the preferences saved before the app is hidden or closed.
final preferencesSavedProvider = Provider<void>((ref) {
  final preferences = ref.read(preferencesProvider);
  final life = AppLifecycleListener(
    onHide: () => unawaited(preferences.save()),
    onExitRequested: () async {
      await preferences.save();
      return AppExitResponse.exit;
    },
  );
  ref.onDispose(life.dispose);
});

final preferencesProvider = Provider<Preferences>((ref) {
  final preferences = Preferences(ref.read(secretsProvider));
  // Reports start once the saved choice is read, and follow it.
  preferences.addListener(
    () => unawaited(reports.crashReports.setEnabled(preferences.crashReports)),
  );
  unawaited(preferences.load());
  // The servers came through, so the store answers again.
  ref.listen(serversProvider, (_, next) {
    if (next.hasValue && preferences.unread) unawaited(preferences.load());
  });
  ref.onDispose(preferences.dispose);
  return preferences;
});
