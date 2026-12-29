import 'dart:async';
import 'dart:collection';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:livekit_client/livekit_client.dart' as lk;
import 'package:wiseless_icons/wiseless_icons.dart';
import 'package:wisetalk/data/api.dart';
import 'package:wisetalk/data/device.dart';
import 'package:wisetalk/data/gateway.dart';
import 'package:wisetalk/data/preferences.dart';
import 'package:wisetalk/data/protocol.dart';
import 'package:wisetalk/data/secrets.dart';
import 'package:wisetalk/data/servers.dart';
import 'package:wisetalk/data/session.dart';
import 'package:wisetalk/data/shortcuts.dart';
import 'package:wisetalk/data/voice.dart';
import 'package:wisetalk/l10n/app_localizations.dart';
import 'package:wisetalk/src/rust/api/device.dart';
import 'package:wisetalk/src/rust/frb_generated.dart';
import 'package:wisetalk/theme.dart';
import 'package:wisetalk/ui/call_shortcuts.dart';
import 'package:wisetalk/ui/call_stage.dart';

import 'find_icon.dart';

class _Gateway extends Gateway {
  _Gateway()
    : super(
        Session(
          server: SavedServer(
            origin: Uri.parse('https://talk.example'),
            name: 'Example',
          ),
          me: const Me(displayName: 'owl', id: 'owl-account'),
          token: 'token',
        ),
        LocalDevice('laptop', Device.generate()),
      ) {
    sessionId = 'mine';
    channels = [
      ChannelView(
        channel: Channel(
          id: 'lobby',
          name: 'lobby',
          position: 0,
          audio: const AudioQuality(bitrate: 64000, stereo: false),
        ),
        locked: false,
        permissions: 'VIEW | SPEAK',
        participants: [],
      ),
    ];
  }

  final heard = StreamController<GatewayEvent>.broadcast(sync: true);

  @override
  Stream<GatewayEvent> get events => heard.stream;

  @override
  void send(String type, [Object? data]) {}
}

/// The published microphone, as slow to turn as a real one.
class _Microphone extends Fake
    implements lk.LocalTrackPublication<lk.LocalAudioTrack> {
  bool open = true;

  @override
  String get sid => 'mic';

  @override
  lk.LocalAudioTrack? get track => null;

  @override
  Future<void> mute({bool stopOnMute = true}) => _turn(false, stopOnMute);

  @override
  Future<void> unmute({bool stopOnMute = true}) => _turn(true, stopOnMute);

  Future<void> _turn(bool on, bool stopOnMute) async {
    expectSync(stopOnMute, isFalse);
    if (open == on) return;
    await Future<void>.microtask(() {});
    open = on;
  }
}

class _Local extends Fake implements lk.LocalParticipant {
  _Microphone? microphone = _Microphone();

  @override
  String get identity => 'mine';

  @override
  bool isMicrophoneEnabled() => microphone?.open ?? false;

  @override
  lk.LocalTrackPublication? getTrackPublicationBySource(
    lk.TrackSource source,
  ) => source == lk.TrackSource.microphone ? microphone : null;

  @override
  Future<void> removePublishedTrack(String sid, {bool notify = true}) async =>
      microphone = null;
}

class _Room extends Fake implements lk.Room {
  @override
  lk.LocalParticipant? localParticipant;

  @override
  UnmodifiableMapView<String, lk.RemoteParticipant> get remoteParticipants =>
      UnmodifiableMapView(const {});

  @override
  Future<void> disconnect() async {}

  @override
  Future<bool> dispose() async => true;
}

void main() {
  setUpAll(() async => RustLib.init());

  late _Gateway gateway;
  late Preferences preferences;
  late Voice voice;
  late _Local local;

  bool open() => local.microphone?.open ?? false;

  /// In a call, with the microphone published.
  Future<void> call() async {
    gateway = _Gateway();
    preferences = Preferences(MemorySecrets())
      ..cues = false
      ..pushToTalk = true;
    voice = Voice(gateway, preferences);
    local = _Local();
    voice.join('lobby');
    // Publishing takes a device: the microphone is put there after it.
    final room = _Room();
    await voice.arrive(room);
    room.localParticipant = local;
    preferences.changed();
  }

  void hangUp() {
    voice.dispose();
    gateway.dispose();
  }

  const tail = Duration(milliseconds: 250);

  testWidgets('opens at once and closes a moment after the key', (
    tester,
  ) async {
    await call();
    await tester.pump();
    expect(open(), isFalse);
    voice.talk(true);
    await tester.pump();
    expect(open(), isTrue);
    voice.talk(false);
    await tester.pump(tail - const Duration(milliseconds: 1));
    expect(open(), isTrue);
    // Back within that moment: it never closes.
    voice.talk(true);
    await tester.pump(tail * 2);
    expect(open(), isTrue);
    voice.talk(false);
    await tester.pump(tail);
    expect(open(), isFalse);
    hangUp();
  });

  testWidgets('a press right after a lost key opens it again', (tester) async {
    await call();
    voice.talk(true);
    await tester.pump();
    voice.talk(false, atOnce: true);
    voice.talk(true);
    await tester.pump();
    expect(open(), isTrue);
    hangUp();
  });

  testWidgets('the key never turns on a microphone that is off', (
    tester,
  ) async {
    await call();
    for (final off in [
      voice.toggleAway,
      () async => gateway.heard.add((
        type: 'participant_updated',
        data: {
          'channel': 'lobby',
          'participant': {
            'session': 'mine',
            'display_name': 'owl',
            'device': 'laptop',
            'public_key': '',
            'server_muted': true,
          },
        },
      )),
      voice.toggleMute,
    ]) {
      local.microphone = _Microphone();
      voice.muted = false;
      voice.talk(true);
      await tester.pump();
      expect(open(), isTrue);
      await off();
      await tester.pump();
      expect(open(), isFalse);
      voice.talk(false, atOnce: true);
      voice.talk(true);
      await tester.pump();
      expect(open(), isFalse);
      voice.talk(false, atOnce: true);
      voice.away = false;
      voice.serverMuted = false;
    }
    hangUp();
  });

  testWidgets('follows the mode when it is switched in a call', (tester) async {
    await call();
    await tester.pump();
    preferences.pushToTalk = false;
    preferences.changed();
    await tester.pump();
    expect(open(), isTrue);
    preferences.pushToTalk = true;
    preferences.changed();
    await tester.pump();
    expect(open(), isFalse);
    hangUp();
  });

  testWidgets('leaving lets go of the key', (tester) async {
    await call();
    voice.talk(true);
    voice.leave();
    expect(voice.talking, isFalse);
    hangUp();
  });

  Future<void> show(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: themeFor(Brightness.dark),
      home: Scaffold(
        body: ListenableBuilder(
          listenable: Listenable.merge([voice, preferences]),
          builder: (context, _) => CallShortcuts(
            voice: voice,
            preferences: preferences,
            child: CallControls(gateway: gateway, voice: voice),
          ),
        ),
      ),
    ),
  );

  testWidgets('the key in the window, and a window that loses it', (
    tester,
  ) async {
    await call();
    await show(tester);
    const f8 = KeyCombo(PhysicalKeyboardKey.f8, control: true);
    preferences.setShortcut(CallAction.talk, f8);
    await tester.pump();
    expect(find.byTooltip('Hold Ctrl+F8 to talk, click to mute'), findsOne);

    Future<void> press() async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.f8);
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.f8);
      await tester.pump();
      expect(open(), isTrue);
    }

    Future<void> letGo() async {
      await tester.sendKeyUpEvent(LogicalKeyboardKey.f8);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    }

    await press();
    expect(find.byTooltip('Talking'), findsOne);
    await letGo();
    await tester.pump(tail);
    expect(open(), isFalse);

    // The modifier goes up first: macOS may say nothing of the key then.
    await press();
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump(tail);
    expect(open(), isFalse);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.f8);

    await press();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(open(), isFalse);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await letGo();

    // Taken off the screen with the key down, as on signing out.
    await press();
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    expect(open(), isFalse);
    await letGo();
    hangUp();
  }, variant: TargetPlatformVariant.only(TargetPlatform.linux));

  testWidgets('a finger held on the button talks, a tap mutes', (tester) async {
    await call();
    await show(tester);
    await tester.pump();
    final button = find.byTooltip('Hold to talk, tap to mute');
    expect(button, findsOne);
    final at = tester.getCenter(button);

    for (final held in const [400, 900]) {
      final finger = await tester.startGesture(at);
      await tester.pump();
      expect(open(), isTrue);
      await tester.pump(Duration(milliseconds: held));
      expect(open(), isTrue);
      await finger.up(timeStamp: Duration(milliseconds: held));
      await tester.pump(tail);
      expect(open(), isFalse);
      expect(voice.muted, isFalse);
    }

    final taken = await tester.startGesture(at);
    await tester.pump();
    await taken.cancel(timeStamp: const Duration(seconds: 1));
    await tester.pump(tail);
    expect(open(), isFalse);

    await tester.tapAt(at);
    await tester.pump();
    expect(voice.muted, isTrue);
    expect(open(), isFalse);
    // The tooltip of the long press hides on a timer.
    await tester.pump(const Duration(seconds: 5));
    hangUp();
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  group('a game that hushes', () {
    Future<void> talking({bool push = false}) async {
      await call();
      preferences.pushToTalk = push;
      voice.muted = false;
      preferences.changed();
    }

    Future<void> hush(WidgetTester tester, {required bool on}) async {
      voice.hush(on);
      await tester.pump();
    }

    testWidgets('closes the microphone and gives it back', (tester) async {
      await talking();
      await tester.pump();
      expect(open(), isTrue);
      await hush(tester, on: true);
      expect(open(), isFalse);
      await voice.toggleMute();
      await voice.perform(CallAction.mute);
      await hush(tester, on: false);
      expect(voice.muted, isFalse);
      expect(open(), isTrue);
      hangUp();
    });

    testWidgets('leaves off what the person turned off', (tester) async {
      await talking();
      await voice.toggleMute();
      await hush(tester, on: true);
      await hush(tester, on: false);
      expect(voice.muted, isTrue);
      expect(open(), isFalse);
      hangUp();
    });

    testWidgets('does not lift what a moderator did meanwhile', (tester) async {
      await talking();
      await hush(tester, on: true);
      gateway.heard.add((
        type: 'participant_updated',
        data: {
          'channel': 'lobby',
          'participant': {
            'session': 'mine',
            'display_name': 'owl',
            'device': 'laptop',
            'public_key': '',
            'server_muted': true,
          },
        },
      ));
      await hush(tester, on: false);
      expect(voice.muted, isTrue);
      expect(open(), isFalse);
      hangUp();
    });

    testWidgets('keeps the talk key without a voice until it is over', (
      tester,
    ) async {
      await talking(push: true);
      voice.talk(true);
      await tester.pump();
      expect(open(), isTrue);
      await hush(tester, on: true);
      expect(open(), isFalse);
      voice.talk(true);
      await tester.pump();
      expect(open(), isFalse);
      voice.talk(false, atOnce: true);
      // Held through the end of the last night, but let go since.
      await hush(tester, on: false);
      expect(open(), isFalse);
      voice.talk(true);
      await tester.pump();
      expect(open(), isTrue);
      hangUp();
    });

    testWidgets('turns off the button', (tester) async {
      await talking();
      await hush(tester, on: true);
      await show(tester);
      await tester.tap(findIcon(WiselessIcons.micOff));
      await tester.pump();
      expect(voice.muted, isFalse);
      expect(
        find.byTooltip('The game keeps your microphone off for now'),
        findsOne,
      );
      hangUp();
    });
  });
}
