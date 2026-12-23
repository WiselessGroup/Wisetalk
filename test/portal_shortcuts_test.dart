import 'dart:io';

import 'package:dbus/dbus.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wisetalk/data/portal_shortcuts.dart';
import 'package:wisetalk/data/preferences.dart';
import 'package:wisetalk/data/secrets.dart';
import 'package:wisetalk/data/shortcuts.dart';

const _interface = 'org.freedesktop.portal.GlobalShortcuts';

class _Secrets extends Fake implements Secrets {
  @override
  Future<void> write(String key, String value) async {}
}

class _Session extends DBusObject {
  _Session(super.path, this.closed);

  final List<String> closed;

  @override
  Future<DBusMethodResponse> handleMethodCall(DBusMethodCall call) async {
    closed.add(path.value);
    return DBusMethodSuccessResponse();
  }
}

/// A portal like GNOME's: answers on a request object, to the asker alone.
class _Portal extends DBusObject {
  _Portal() : super(DBusObjectPath('/org/freedesktop/portal/desktop'));

  final calls = <String>[];
  final closed = <String>[];
  late List<DBusValue> bound;
  bool refuse = false;
  late String sender;
  late DBusObjectPath session;

  @override
  Future<DBusMethodResponse> getProperty(String interface, String name) async =>
      interface == _interface
      ? DBusGetPropertyResponse(const DBusUint32(2))
      : DBusMethodErrorResponse.unknownProperty();

  @override
  Future<DBusMethodResponse> handleMethodCall(DBusMethodCall call) async {
    calls.add(call.name);
    sender = call.sender ?? '';
    switch (call.name) {
      case 'Register' || 'ConfigureShortcuts':
        return DBusMethodSuccessResponse();
      case 'CreateSession':
        final options = call.values[0].asStringVariantDict();
        session = DBusObjectPath(
          '${path.value}/session/1/'
          '${options['session_handle_token']!.asString()}',
        );
        await client!.registerObject(_Session(session, closed));
        return _answer(options, {'session_handle': DBusString(session.value)});
      case 'BindShortcuts':
        bound = call.values[1].asArray();
        return _answer(call.values[3].asStringVariantDict(), {
          'shortcuts': DBusArray(DBusSignature('(sa{sv})'), [
            for (final shortcut in bound)
              DBusStruct([
                shortcut.asStruct().first,
                DBusDict.stringVariant({
                  'trigger_description': const DBusString('Press something'),
                }),
              ]),
          ]),
        });
    }
    return DBusMethodErrorResponse.unknownMethod();
  }

  Future<DBusMethodResponse> _answer(
    Map<String, DBusValue> options,
    Map<String, DBusValue> results,
  ) async {
    final request = DBusObjectPath(
      '${path.value}/request/1/${options['handle_token']!.asString()}',
    );
    await client!.emitSignal(
      destination: sender,
      path: request,
      interface: 'org.freedesktop.portal.Request',
      name: 'Response',
      values: [
        DBusUint32(refuse ? 1 : 0),
        DBusDict.stringVariant(refuse ? const {} : results),
      ],
    );
    return DBusMethodSuccessResponse([request]);
  }

  Future<void> press(String action, {DBusObjectPath? of}) => client!.emitSignal(
    destination: sender,
    path: path,
    interface: _interface,
    name: 'Activated',
    values: [
      of ?? session,
      DBusString(action),
      const DBusUint64(1),
      DBusDict.stringVariant(const {}),
    ],
  );
}

void main() {
  late Directory dir;
  late DBusServer bus;
  late DBusClient portalClient;
  late DBusClient client;
  late _Portal portal;
  late PortalShortcuts shortcuts;
  late Preferences preferences;

  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    dir = await Directory.systemTemp.createTemp('wisetalk-portal');
    bus = DBusServer();
    final address = await bus.listenAddress(DBusAddress.unix(dir: dir));
    portalClient = DBusClient(address);
    portal = _Portal();
    await portalClient.registerObject(portal);
    await portalClient.requestName('org.freedesktop.portal.Desktop');
    client = DBusClient(address);
    shortcuts = PortalShortcuts(client: client);
    preferences = Preferences(_Secrets());
  });

  tearDown(() async {
    await client.close();
    await portalClient.close();
    await bus.close();
    await dir.delete(recursive: true);
  });

  test('a call asks nothing until the keys were set up', () async {
    await shortcuts.hold('call', preferences);
    expect(portal.calls, isEmpty);
  });

  test('chosen once, then bound quietly for each call', () async {
    await shortcuts.choose('settings', preferences);
    expect(portal.calls, ['Register', 'CreateSession', 'BindShortcuts']);
    expect(portal.bound, hasLength(CallAction.values.length));
    final mute = portal.bound.first.asStruct();
    expect(mute[0].asString(), 'toggleMute');
    expect(
      mute[1].asStringVariantDict()['preferred_trigger']?.asString(),
      'CTRL+SHIFT+m',
    );
    expect(preferences.portalShortcuts, CallAction.values.toSet());
    expect(shortcuts.keys[CallAction.toggleMute], 'Press something');

    // The settings closed during a call: the keys stay with the call.
    await shortcuts.hold('call', preferences);
    await shortcuts.release('settings');
    expect(portal.closed, isEmpty);

    final pressed = shortcuts.pressed.first;
    await portal.press('toggleAway', of: DBusObjectPath('/another/session'));
    await portal.press('toggleMute');
    expect(await pressed, CallAction.toggleMute);

    await shortcuts.release('call');
    expect(portal.closed, [portal.session.value]);

    preferences.portalShortcuts = {CallAction.toggleAway};
    await shortcuts.hold('call', preferences);
    expect(portal.bound.single.asStruct().first.asString(), 'toggleAway');
  });

  test('backing out leaves everything as it was', () async {
    portal.refuse = true;
    await shortcuts.choose('settings', preferences);
    expect(preferences.portalShortcuts, isEmpty);
    expect(shortcuts.keys, isEmpty);
  });

  test('a desktop without the portal', () async {
    await portalClient.releaseName('org.freedesktop.portal.Desktop');
    expect(await shortcuts.prepare(), isFalse);
    await shortcuts.choose('settings', preferences);
    expect(shortcuts.keys, isEmpty);
  });

  test('keys by the names the portal knows', () {
    String? trigger(int usage) => KeyCombo(
      PhysicalKeyboardKey(usage),
      alt: true,
      meta: true,
    ).portalTrigger;
    expect(trigger(0x0007004b), 'ALT+LOGO+Prior');
    expect(trigger(0x00070062), 'ALT+LOGO+KP_0');
    expect(trigger(0x000c00e9), isNull);
  });

  test("GNOME's keys the way people read them", () {
    expect(readableTrigger('Press <Shift><Control>m'), 'Ctrl+Shift+M');
    expect(readableTrigger('Press <Alt><Super>Page_Up'), 'Alt+Super+Page_Up');
    expect(readableTrigger('Ctrl+Shift+M'), 'Ctrl+Shift+M');
    expect(readableTrigger(''), '');
  });
}
