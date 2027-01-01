// What of the signed-in window rebuilds, and that nothing of it stops
// following what it shows (WLK-133).

import 'dart:async';
import 'dart:collection';

import 'package:flutter/gestures.dart' show kDoubleTapTimeout, kSecondaryButton;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:livekit_client/livekit_client.dart' as lk;
import 'package:wiseless_icons/wiseless_icons.dart';
import 'package:wisetalk/data/api.dart';
import 'package:wisetalk/data/chat.dart';
import 'package:wisetalk/data/connection.dart';
import 'package:wisetalk/data/device.dart';
import 'package:wisetalk/data/game_table.dart';
import 'package:wisetalk/data/gateway.dart';
import 'package:wisetalk/data/notifications.dart';
import 'package:wisetalk/data/picture_in_picture.dart';
import 'package:wisetalk/data/preferences.dart';
import 'package:wisetalk/data/protocol.dart';
import 'package:wisetalk/data/secrets.dart';
import 'package:wisetalk/data/servers.dart';
import 'package:wisetalk/data/session.dart';
import 'package:wisetalk/data/shortcuts.dart';
import 'package:wisetalk/data/updates.dart';
import 'package:wisetalk/data/voice.dart';
import 'package:wisetalk/l10n/app_localizations.dart';
import 'package:wisetalk/src/rust/api/device.dart';
import 'package:wisetalk/src/rust/frb_generated.dart';
import 'package:wisetalk/theme.dart';
import 'package:wisetalk/ui/call_stage.dart';
import 'package:wisetalk/ui/chat_panel.dart';
import 'package:wisetalk/ui/common.dart';
import 'package:wisetalk/ui/games/board.dart';
import 'package:wisetalk/ui/workspace_screen.dart';

import 'find_icon.dart';
import 'games/world.dart' show World, videos;

class _Api extends Fake implements Api {
  /// The lists of people asked for and not answered yet.
  final people = <Completer<List<AccountSummary>>>[];

  @override
  Future<List<AccountSummary>> accounts() {
    people.add(Completer());
    return people.last.future;
  }

  @override
  Future<ChatHistory> chatHistory(
    String channel,
    String device, {
    String? before,
  }) async =>
      const ChatHistory(messages: [], expiresAt: null, key: null, keys: []);
}

class _Session extends Fake implements Session {
  @override
  final _Api api = _Api();

  @override
  final me = const Me(displayName: 'Owl', id: 'owl', role: 'member');

  @override
  final server = SavedServer(
    origin: Uri.parse('https://talk.example'),
    name: 'Example',
  );
}

class _SignedIn extends SessionNotifier {
  _SignedIn(this.session);

  final Session session;

  @override
  Future<Session?> build() async => session;
}

class _Gateway extends Gateway {
  _Gateway(Session session)
    : super(session, LocalDevice('laptop', Device.generate())) {
    status = GatewayStatus.ready;
    sessionId = 's0';
    channels = [_view('lobby', people: 4), _view('kitchen'), _view('attic')];
  }

  final heard = StreamController<GatewayEvent>.broadcast(sync: true);

  static ChannelView _view(String id, {int people = 0, bool locked = false}) =>
      ChannelView(
        channel: Channel(
          id: id,
          name: id,
          position: 0,
          audio: const AudioQuality(bitrate: 64000, stereo: false),
        ),
        locked: locked,
        permissions: 'VIEW | SPEAK',
        participants: [for (var i = 0; i < people; i++) person(i)],
      );

  static Participant person(int i) => Participant(
    session: 's$i',
    displayName: 'Person $i',
    device: 'd$i',
    publicKey: '',
    serverMuted: false,
  );

  void change(void Function() change) {
    change();
    notifyListeners();
  }

  @override
  Stream<GatewayEvent> get events => heard.stream;

  @override
  void send(String type, [Object? data]) {}
}

class _Notifications extends Fake implements Notifications {
  @override
  Stream<NotificationTarget> get clicks => const Stream.empty();

  @override
  Future<bool> prepare() async => false;

  @override
  NotificationTarget? takeWaiting() => null;

  @override
  Future<void> takeBack(String channel, {String? message}) async {}
}

class _Room extends Fake implements lk.Room {
  @override
  lk.LocalParticipant? get localParticipant => null;

  @override
  UnmodifiableMapView<String, lk.RemoteParticipant> get remoteParticipants =>
      UnmodifiableMapView(const {});

  @override
  Future<void> disconnect() async {}

  @override
  Future<bool> dispose() async => true;
}

/// The window of someone signed in, in a call in the lobby.
class _Window {
  _Window(this.tester);

  final WidgetTester tester;
  final session = _Session();
  late final gateway = _Gateway(session);
  late final preferences = Preferences(MemorySecrets())..cues = false;
  late final voice = Voice(gateway, preferences);
  late final chats = Chats(gateway, gateway.device, account: 'owl');
  late final table = GameTable(gateway, voice);
  late final pip = PictureInPicture(voice);
  late final updates = Updates(() => null, preferences);
  int _said = 0;

  Future<void> open({Size size = const Size(1280, 860)}) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    addTearDown(tester.view.reset);
    voice.join('lobby');
    await voice.arrive(_Room());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          secretsProvider.overrideWithValue(MemorySecrets()),
          preferencesProvider.overrideWithValue(preferences),
          updatesProvider.overrideWithValue(updates),
          notificationsProvider.overrideWithValue(_Notifications()),
          sessionProvider.overrideWith(() => _SignedIn(session)),
          connectionProvider.overrideWith(
            (ref) async => Connection(gateway, voice, chats, pip, table),
          ),
        ],
        child: MaterialApp(
          theme: themeFor(Brightness.dark),
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const WorkspaceScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> close() async {
    await tester.pumpWidget(const SizedBox());
    pip.dispose();
    chats.dispose();
    table.dispose();
    voice.dispose();
    updates.dispose();
    gateway.dispose();
    preferences.dispose();
  }

  void message(String channel) => gateway.heard.add((
    type: 'chat_message',
    data: {
      'message': {
        'id': 'm${_said++}',
        'channel': channel,
        'author': 'ada',
        'author_name': 'Ada',
        'sealed': {'key': 'k'},
        'sent_at': 1000,
      },
      'expires_at': 2000,
    },
  ));

  void talk(List<String> sessions) => voice.speakers.set(sessions);

  /// The elements built again in the frame after [change].
  Future<List<Element>> rebuilt(void Function() change) async {
    final elements = <Element>[];
    debugOnRebuildDirtyWidget = (element, _) => elements.add(element);
    try {
      change();
      await tester.pump();
    } finally {
      debugOnRebuildDirtyWidget = null;
    }
    return elements;
  }

  /// How many avatars are ringed in green.
  int get ringed => tester
      .widgetList<Container>(
        find.descendant(
          of: find.byType(Avatar),
          matching: find.byType(Container),
        ),
      )
      .where(
        (ring) => switch (ring.decoration) {
          BoxDecoration(:final Border border) =>
            border.top.color == Palette.dark.speaking,
          _ => false,
        },
      )
      .length;
}

bool _within<T extends Widget>(Element element) =>
    element.widget is T || element.findAncestorWidgetOfExactType<T>() != null;

void main() {
  setUpAll(() async => RustLib.init());

  testWidgets('while people talk only the rings of avatars rebuild', (
    tester,
  ) async {
    final window = _Window(tester);
    await window.open();
    unawaited(window.chats.show('lobby'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 20; i++) {
      window.message('lobby');
    }
    await tester.pumpAndSettle();
    expect(window.ringed, 0);

    final started = await window.rebuilt(() => window.talk(['s1', 's2']));
    debugPrint('someone starts to talk: ${started.length} rebuilt');
    // In the channel list and on the stage.
    expect(window.ringed, 4);
    expect(started, isNotEmpty);
    expect(started.where((e) => !_within<Avatar>(e)), isEmpty);
    expect(started.where(_within<CircleAvatar>), isEmpty);

    final louder = await window.rebuilt(() => window.talk(['s2', 's1']));
    debugPrint('the same people, louder: ${louder.length} rebuilt');
    expect(louder, isEmpty);

    await window.rebuilt(() => window.talk(['s2']));
    expect(window.ringed, 2);
    window.voice.leave();
    await tester.pump();
    expect(window.ringed, 0);
    await window.close();
  });

  testWidgets('a message rebuilds the chat it is for', (tester) async {
    final window = _Window(tester);
    await window.open();
    unawaited(window.chats.show('lobby'));
    await tester.pumpAndSettle();
    window.message('lobby');
    await tester.pumpAndSettle();

    final elsewhere = await window.rebuilt(() => window.message('kitchen'));
    debugPrint('a message in another channel: ${elsewhere.length} rebuilt');
    expect(find.text('1'), findsOne);
    expect(elsewhere.where(_within<ChatPanel>), isEmpty);
    expect(elsewhere.where(_within<CallArea>), isEmpty);
    expect(elsewhere.where(_within<ListTile>), isEmpty);

    final here = await window.rebuilt(() => window.message('lobby'));
    debugPrint('a message in the open chat: ${here.length} rebuilt');
    expect(window.chats.room('lobby').messages, hasLength(2));
    expect(here.where(_within<ChatPanel>), isNotEmpty);
    expect(here.where(_within<CallArea>), isEmpty);

    // Opening the other chat takes its count away.
    unawaited(window.chats.show('kitchen'));
    await tester.pumpAndSettle();
    expect(find.text('1'), findsNothing);
    expect(find.text('Chat of kitchen'), findsOne);
    await window.close();
  });

  testWidgets('the window follows the call', (tester) async {
    final window = _Window(tester);
    final _Window(:gateway, :voice, :chats) = window;
    await window.open();
    // Once in the list, once on the stage.
    expect(find.text('Person 3'), findsNWidgets(2));
    gateway.change(
      () => gateway.channels.first.participants.add(_Gateway.person(4)),
    );
    await tester.pump();
    expect(find.text('Person 4'), findsNWidgets(2));

    final muted = findIcon(WiselessIcons.micOff).evaluate().length;
    voice
      ..micOff = {'s1'}
      ..notifyListeners();
    await tester.pump();
    expect(findIcon(WiselessIcons.micOff).evaluate().length, muted + 2);

    voice
      ..tiles = videos(share: true)
      ..notifyListeners();
    await tester.pump();
    expect(find.byType(lk.VideoTrackRenderer), findsOne);
    voice
      ..tiles = const []
      ..notifyListeners();
    await tester.pump();
    expect(find.byType(lk.VideoTrackRenderer), findsNothing);

    // Beside a call the chat is narrow, without one it takes the stage.
    unawaited(chats.show('lobby'));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(ChatPanel)).width, lessThan(400));
    voice.leave();
    await tester.pumpAndSettle();
    expect(find.byType(CallArea), findsNothing);
    expect(tester.getSize(find.byType(ChatPanel)).width, greaterThan(800));
    chats.hide();
    await tester.pumpAndSettle();
    expect(find.byType(ChatPanel), findsNothing);
    expect(find.text('Person 4'), findsOne);

    voice.join('kitchen');
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(CallArea),
        matching: find.text('kitchen'),
      ),
      findsOne,
    );
    await window.close();
  });

  testWidgets('the window follows the server', (tester) async {
    final window = _Window(tester);
    final _Window(:gateway, :chats) = window;
    await window.open();
    unawaited(chats.show('kitchen'));
    await tester.pumpAndSettle();
    gateway.change(() => gateway.channels[1] = _Gateway._view('attic'));
    await tester.pumpAndSettle();
    expect(find.text('kitchen'), findsNothing);
    expect(find.byType(ChatPanel), findsNothing);

    unawaited(chats.show('lobby'));
    await tester.pumpAndSettle();
    gateway.change(
      () => gateway.channels.first = _Gateway._view('lobby', locked: true),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ChatPanel), findsNothing);

    gateway.change(() => gateway.status = GatewayStatus.offline);
    await tester.pump();
    expect(find.textContaining('Offline'), findsOne);
    await window.close();
  });

  testWidgets('my own videos are drawn only for who sees them', (tester) async {
    final window = _Window(tester);
    final _Window(:voice) = window;
    await window.open();
    final drawn = find.byType(lk.VideoTrackRenderer);
    voice
      ..tiles = videos(cameras: 1)
      ..notifyListeners();
    await tester.pump();
    expect(drawn, findsOne);
    voice.outOfSight = true;
    await tester.pump();
    expect(drawn, findsNothing);
    voice.outOfSight = false;
    await tester.pump();
    expect(drawn, findsOne);

    voice
      ..tiles = [
        VideoTile(
          id: 'mine',
          session: 's0',
          name: 'You',
          screen: true,
          local: true,
          track: voice.tiles.single.track,
        ),
      ]
      ..notifyListeners();
    await tester.pump();
    expect(drawn, findsNothing);
    await tester.tap(find.text('You’re sharing your screen'));
    // It could have become a double click.
    await tester.pump(kDoubleTapTimeout);
    await tester.pump();
    expect(drawn, findsOne);
    await window.close();
  });

  testWidgets('a crowd has pages, and whoever speaks is on the first', (
    tester,
  ) async {
    final window = _Window(tester);
    final _Window(:gateway, :voice) = window;
    gateway.channels.first = _Gateway._view('lobby', people: 30);
    await window.open();
    voice
      ..tiles = videos(cameras: 1)
      ..notifyListeners();
    await tester.pump();
    final last = find.byKey(const ValueKey('person:s29'));
    expect(find.textContaining('Page 1 of'), findsOne);
    expect(last, findsNothing);
    expect(find.byType(lk.VideoTrackRenderer), findsOne);

    await tester.tap(find.byTooltip('Next Page'));
    await tester.pump();
    expect(find.textContaining('Page 2 of'), findsOne);
    expect(find.byType(lk.VideoTrackRenderer), findsNothing);
    await tester.tap(find.byTooltip('Previous Page'));
    await tester.pump();

    window.talk(['s29']);
    await tester.pump();
    expect(last, findsOne);
    // And stays there.
    window.talk([]);
    await tester.pump();
    expect(last, findsOne);
    await window.close();
  });

  testWidgets('the menu of a person does not wait for the server', (
    tester,
  ) async {
    final window = _Window(tester);
    final _Window(:gateway) = window;
    final people = window.session.api.people;
    gateway
      ..role = 'owner'
      ..channels.first = ChannelView(
        channel: gateway.channels.first.channel,
        locked: false,
        permissions: 'VIEW | SPEAK | MODERATE',
        participants: [
          Participant(
            session: 's1',
            displayName: 'Ada',
            device: 'd1',
            publicKey: gateway.device.keys.publicKey,
            serverMuted: false,
            account: 'ada',
          ),
        ],
      );
    await window.open();
    expect(people, hasLength(1));

    Future<void> menu() async {
      await tester.tap(find.text('Ada').first, buttons: kSecondaryButton);
      await tester.pumpAndSettle();
      expect(find.text('Mute for Me'), findsOne);
    }

    await menu();
    expect(find.text('Remove Server Admin'), findsNothing);
    await tester.tapAt(const Offset(900, 840));
    await tester.pumpAndSettle();
    people.last.complete(const [
      AccountSummary(
        id: 'ada',
        username: 'ada',
        displayName: 'Ada',
        role: 'admin',
      ),
    ]);
    await tester.pump();
    await menu();
    expect(find.text('Remove Server Admin'), findsOne);
    await window.close();
  });

  testWidgets('a game comes and goes', (tester) async {
    final window = _Window(tester);
    await window.open();
    void game(Object? view) => window.gateway.heard.add((
      type: 'game',
      data: {'channel': 'lobby', 'game': view},
    ));
    game(
      World(count: 3).view('lobby-few', DateTime.now().millisecondsSinceEpoch),
    );
    await tester.pump();
    expect(find.byType(Board), findsOne);
    game(null);
    await tester.pump();
    expect(find.byType(Board), findsNothing);
    await window.close();
  });

  testWidgets('settings and updates reach the window', (tester) async {
    final window = _Window(tester);
    final _Window(:preferences, :updates, :voice) = window;
    await window.open();
    expect(findIcon(WiselessIcons.volumeX), findsNothing);
    preferences
      ..silenced.add('guest:Person 1')
      ..changed();
    await tester.pump();
    expect(findIcon(WiselessIcons.volumeX), findsOne);

    updates
      ..ready = '9.9.9'
      ..notifyListeners();
    await tester.pump();
    expect(find.text('Restart to Update'), findsOne);

    // A key bound just now works.
    preferences
      ..shortcutChanges[CallAction.toggleAway] = const KeyCombo(
        PhysicalKeyboardKey.keyJ,
        control: true,
      )
      ..changed();
    await tester.pump();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyJ);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();
    expect(voice.away, isTrue);
    await window.close();
  }, variant: TargetPlatformVariant.only(TargetPlatform.linux));

  testWidgets('a phone: the row, the list and the chat', (tester) async {
    final window = _Window(tester);
    final _Window(:gateway, :voice, :chats) = window;
    await window.open(size: const Size(390, 844));
    expect(find.byType(CallArea), findsOne);
    expect(find.text('4 in voice'), findsOne);
    gateway.change(gateway.channels.first.participants.removeLast);
    await tester.pump();
    expect(find.text('3 in voice'), findsOne);

    await tester.tap(find.text('3 in voice'));
    await tester.pumpAndSettle();
    expect(find.byType(CallArea), findsNothing);
    expect(find.byType(CallControls), findsOne);
    window.talk(['s1']);
    await tester.pump();
    expect(window.ringed, 1);

    unawaited(chats.show('kitchen'));
    await tester.pumpAndSettle();
    expect(find.byType(ChatPanel), findsOne);
    chats.hide();
    await tester.pumpAndSettle();
    expect(find.byType(CallArea), findsOne);
    voice.leave();
    await tester.pumpAndSettle();
    expect(find.text('attic'), findsOne);
    await window.close();
  });
}
