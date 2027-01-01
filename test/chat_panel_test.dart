// The menu of a message: every way in, and what it offers for whose message.

import 'dart:async';
import 'dart:convert';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wiseless_icons/wiseless_icons.dart';
import 'package:wisetalk/data/api.dart';
import 'package:wisetalk/data/chat.dart';
import 'package:wisetalk/data/device.dart';
import 'package:wisetalk/data/gateway.dart';
import 'package:wisetalk/data/pictures.dart';
import 'package:wisetalk/data/protocol.dart';
import 'package:wisetalk/data/servers.dart';
import 'package:wisetalk/data/session.dart';
import 'package:wisetalk/l10n/app_localizations.dart';
import 'package:wisetalk/src/rust/api/device.dart';
import 'package:wisetalk/src/rust/frb_generated.dart';
import 'package:wisetalk/theme.dart';
import 'package:wisetalk/ui/chat_panel.dart';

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
      );

  final sent = <(String, Object?)>[];
  final heard = StreamController<GatewayEvent>.broadcast(sync: true);

  @override
  Stream<GatewayEvent> get events => heard.stream;

  @override
  void send(String type, [Object? data]) => sent.add((type, data));
}

/// A picture of one pixel.
final _pixel = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwAD'
  'hgGAWjR9awAAAABJRU5ErkJggg==',
);

ChatMessage _message(
  String? text, {
  String id = 'm1',
  String? author = 'ada-account',
  ChatImage? image,
}) => ChatMessage(
  id: id,
  channel: 'lobby',
  author: author,
  authorName: author == 'owl-account' ? 'owl' : 'Ada',
  avatar: null,
  sealed: const {'key': 'k1'},
  image: image,
  sentAt: DateTime(2026, 12, 23, 18, 5, 47),
  text: text,
);

void main() {
  setUpAll(() async => RustLib.init());

  late _Gateway gateway;
  late Chats chats;
  late List<String> toasts;
  String? copied;

  setUp(() {
    gateway = _Gateway();
    chats = Chats(gateway, gateway.device, account: 'owl-account');
    toasts = [];
    copied = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String?;
          }
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
    chats.dispose();
    gateway.dispose();
  });

  Future<void> show(
    WidgetTester tester,
    ChatMessage message, {
    String permissions = '',
    List<ChatMessage> before = const [],
  }) async {
    gateway.channels = [
      ChannelView(
        channel: const Channel(
          id: 'lobby',
          name: 'Lobby',
          position: 0,
          audio: AudioQuality(bitrate: 64000, stereo: false),
        ),
        locked: false,
        permissions: permissions,
        participants: [],
      ),
    ];
    // An empty chat that counts as loaded.
    gateway.heard.add((type: 'chat_cleared', data: {'channel': 'lobby'}));
    chats.room('lobby').messages = [...before, message];
    await tester.pumpWidget(
      MaterialApp(
        theme: themeFor(Brightness.light),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ChatPanel(
            chats: chats,
            gateway: gateway,
            view: gateway.channels.single,
            toast: toasts.add,
            onClose: () {},
          ),
        ),
      ),
    );
    await tester.pump();
  }

  Future<void> rightClick(WidgetTester tester, Offset at) async {
    await tester.tapAt(
      at,
      buttons: kSecondaryButton,
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the right button deletes our own message', (tester) async {
    await show(tester, _message('See you', author: 'owl-account'));
    await rightClick(tester, tester.getCenter(find.text('See you')));
    expect(find.text('Reply'), findsOneWidget);
    expect(find.text('Open Link'), findsNothing);
    expect(find.text('Save Picture'), findsNothing);

    await tester.tap(find.text('Delete Message'));
    await tester.pumpAndSettle();
    expect(gateway.sent.last.$1, 'delete_message');
    expect(gateway.sent.last.$2, {'channel': 'lobby', 'message': 'm1'});
  });

  testWidgets('a finger held on a message opens its menu', (tester) async {
    await show(tester, _message('See you'));
    await tester.longPress(find.text('See you'));
    await tester.pumpAndSettle();
    expect(find.text('Reply'), findsOneWidget);
    // Not ours, and we moderate nothing here.
    expect(find.text('Delete Message'), findsNothing);

    await tester.tap(find.text('Copy Text'));
    await tester.pumpAndSettle();
    expect(copied, 'See you');
    expect(toasts, ['Copied.']);
  });

  testWidgets('a moderator deletes what nobody here can read', (tester) async {
    await show(tester, _message(null), permissions: 'VIEW | MODERATE');
    await tester.tap(find.byTooltip('Options for the message from Ada'));
    await tester.pumpAndSettle();
    expect(find.text('Delete Message'), findsOneWidget);
    expect(find.text('Reply'), findsNothing);
    expect(find.text('Copy Text'), findsNothing);
  });

  testWidgets('the Tab key brings a message out of sight into view', (
    tester,
  ) async {
    final before = [
      for (var i = 0; i < 40; i++) _message('line $i', id: 'before$i'),
    ];
    await show(tester, _message('the last'), before: before);
    final list = tester.getRect(find.byType(ListView));
    for (var i = 0; i < 60; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final reached = FocusManager.instance.primaryFocus!;
      if (reached.context!.findAncestorWidgetOfExactType<ListView>() == null) {
        continue;
      }
      expect(
        list.expandToInclude(reached.rect),
        list,
        reason: 'stop $i at ${reached.rect}',
      );
    }
  });

  testWidgets('says whose chat it is', (tester) async {
    await show(tester, _message('See you'));
    expect(find.text('Chat of Lobby'), findsOneWidget);
  });

  testWidgets('without a right to anything there is no menu', (tester) async {
    await show(tester, _message(null));
    expect(findIcon(WiselessIcons.ellipsis), findsNothing);
  });

  for (final shifted in [true, false]) {
    final key = shifted ? 'Shift+F10' : 'the menu key';
    testWidgets('$key opens the menu, and a reply quotes', (tester) async {
      await show(tester, _message('See you\nat  five'));
      await tester.enterText(find.byType(TextField), 'fine');
      Focus.of(tester.element(findIcon(WiselessIcons.ellipsis))).requestFocus();
      await tester.pump();
      if (shifted) {
        await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
        await tester.sendKeyEvent(LogicalKeyboardKey.f10);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      } else {
        await tester.sendKeyEvent(LogicalKeyboardKey.contextMenu);
      }
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reply'));
      await tester.pumpAndSettle();
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.controller!.text, '> Ada: See you at five\nfine');
      expect(field.focusNode!.hasFocus, isTrue);
    });
  }

  testWidgets('the link under the pointer is the one copied', (tester) async {
    await show(tester, _message('https://a.example https://b.example'));
    final text = find.text('https://a.example https://b.example');
    await rightClick(tester, tester.getTopLeft(text) + const Offset(10, 8));
    expect(find.text('Open Link'), findsOneWidget);
    await tester.tap(find.text('Copy Link'));
    await tester.pumpAndSettle();
    expect(copied, 'https://a.example');
  });

  testWidgets('selected text keeps its own menu', (tester) async {
    await show(tester, _message('Hello'));
    final word = tester.getTopLeft(find.text('Hello')) + const Offset(10, 8);
    await tester.tapAt(word, kind: PointerDeviceKind.mouse);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(word, kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    await rightClick(tester, word);
    expect(find.text('Reply'), findsNothing);
  });

  for (final text in ['Hello there', 'Hello https://a.example']) {
    testWidgets('what is selected in "$text" stays selected', (tester) async {
      await show(tester, _message(text, id: 'old'));
      final word = tester.getTopLeft(find.text(text)) + const Offset(10, 8);
      await tester.tapAt(word, kind: PointerDeviceKind.mouse);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tapAt(word, kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      TextSelection selected() => tester
          .widget<EditableText>(
            find.descendant(
              of: find.byKey(const ValueKey('old')),
              matching: find.byType(EditableText),
            ),
          )
          .controller
          .selection;
      final before = selected();
      expect(before.textInside(text), startsWith('Hello'));

      tester.element(find.byType(ChatPanel)).markNeedsBuild();
      await tester.pump();
      expect(selected(), before);

      final room = chats.room('lobby');
      room.messages = [...room.messages, _message('And now this', id: 'new')];
      tester.element(find.byType(ChatPanel)).markNeedsBuild();
      await tester.pumpAndSettle();
      expect(find.text('And now this'), findsOneWidget);
      expect(selected(), before);
    });
  }

  testWidgets('a picture that did not load is asked for again with a tap', (
    tester,
  ) async {
    chats.failed.add('p1');
    const image = ChatImage({
      'id': 'p1',
      'type': 'image/png',
      'width': 200,
      'height': 100,
    });
    await show(tester, _message('', image: image));
    expect(chats.inView, ['p1']);
    await tester.tap(find.textContaining('Try Again'));
    await tester.pump();
    // The key is not here in this test: nothing is asked of the server.
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    expect(chats.inView, isEmpty);
  });

  testWidgets('a picture can be saved', (tester) async {
    chats.pictures['p1'] = _pixel;
    const image = ChatImage({
      'id': 'p1',
      'type': 'image/png',
      'width': 200,
      'height': 100,
    });
    await show(tester, _message('', image: image));
    await rightClick(tester, tester.getCenter(find.byType(Image)));
    expect(find.text('Save Picture'), findsOneWidget);
    expect(find.text('Reply'), findsOneWidget);
    expect(find.text('Copy Text'), findsNothing);
  });

  test('a saved picture is named after its time and type', () {
    final at = DateTime(2026, 12, 23, 18, 5, 47, 120);
    expect(pictureName(at, 'image/png'), 'wisetalk-2026-12-23T18-05-47.png');
    expect(pictureName(at, '../evil'), 'wisetalk-2026-12-23T18-05-47.jpg');
  });

  test('a quote is one line, cut short', () {
    expect(quote('Ada', 'See you\nat  five'), '> Ada: See you at five\n');
    final long = quote('Ada', '🦉' * 200);
    expect(long.runes.length, '> Ada: '.length + 140 + '…\n'.length);
  });
}
