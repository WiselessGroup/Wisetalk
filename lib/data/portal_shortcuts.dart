// Global shortcuts on Wayland (WLK-31), where no app may grab keys: the
// desktop does it through the GlobalShortcuts portal (GNOME 48, KDE Plasma
// 5.27 and newer). The person picks the keys in the desktop's own dialog,
// which comes up only when asked for in Settings; the desktop remembers them,
// so binding the same actions again later is silent.

import 'dart:async';
import 'dart:math';

import 'package:dbus/dbus.dart';
import 'package:flutter/foundation.dart';

import 'app_window.dart';
import 'desktop_entry.dart';
import 'language.dart';
import 'preferences.dart';
import 'shortcuts.dart';

const _name = 'org.freedesktop.portal.Desktop';
const _shortcuts = 'org.freedesktop.portal.GlobalShortcuts';
final _path = DBusObjectPath('/org/freedesktop/portal/desktop');

class PortalShortcuts extends ChangeNotifier {
  PortalShortcuts({DBusClient? client}) : _given = client;

  final DBusClient? _given;
  late final _client = _given ?? DBusClient.session();
  late final _portal = DBusRemoteObject(_client, name: _name, path: _path);
  final _random = Random();
  final _pressed = StreamController<CallAction>.broadcast();
  final _answers = <String, Completer<Map<String, DBusValue>?>>{};

  /// Who needs the keys now; the session closes with the last of them.
  final _holders = <Object>{};
  DBusObjectPath? _session;
  Future<void> _queue = Future.value();
  Future<bool>? _ready;

  /// The desktop has the portal; `false` until [prepare] found out.
  bool available = false;

  /// The desktop can open its own settings for these keys.
  bool canConfigure = false;

  /// The keys of each bound action, in the desktop's words.
  Map<CallAction, String> keys = const {};

  /// Actions as their keys go down, whatever app is in front.
  Stream<CallAction> get pressed => _pressed.stream;

  /// Looks for the portal, once. Not at start: by the time it is needed,
  /// [desktopEntryId] is settled.
  Future<bool> prepare() => _ready ??= _prepare();

  Future<bool> _prepare() async {
    try {
      // The portal keeps keys by app, and outside Flatpak it knows which app
      // this is only when told, before anything else is asked of it.
      try {
        await _portal.callMethod(
          'org.freedesktop.host.portal.Registry',
          'Register',
          [DBusString(desktopEntryId), DBusDict.stringVariant(const {})],
        );
      } on DBusMethodResponseException catch (e) {
        debugPrint('the portal takes no app id: $e');
      }
      DBusSignalStream(_client, sender: _name).listen(_signal);
      final version = await _portal.getProperty(_shortcuts, 'version');
      canConfigure = version.asUint32() >= 2;
      available = true;
      notifyListeners();
    } catch (e) {
      debugPrint('no global shortcuts portal: $e');
    }
    return available;
  }

  /// Keeps the keys chosen before ([Preferences.portalShortcuts]) working
  /// until [who] calls [release]. Never asks the person anything.
  Future<void> hold(Object who, Preferences preferences) {
    _holders.add(who);
    return _next(() async {
      if (_session != null || !_holders.contains(who)) return;
      final chosen = preferences.portalShortcuts;
      if (chosen.isEmpty || !await prepare()) return;
      await _bind(preferences, chosen);
    });
  }

  Future<void> release(Object who) {
    _holders.remove(who);
    return _next(() async {
      if (_holders.isEmpty) await _close();
    });
  }

  /// Opens the desktop's dialog with every action, for [who] to hold what
  /// came out of it.
  Future<void> choose(Object who, Preferences preferences) {
    _holders.add(who);
    return _next(() async {
      // A session takes shortcuts only once.
      await _close();
      if (!await prepare()) return;
      await _bind(preferences, CallAction.values.toSet());
      if (keys.isNotEmpty) {
        preferences.portalShortcuts = keys.keys.toSet();
        preferences.changed();
      }
      if (_holders.isEmpty) await _close();
    });
  }

  /// Opens the desktop's own settings for the keys bound now.
  Future<void> configure() => _next(() async {
    final session = _session;
    if (session == null) return;
    await _portal.callMethod(_shortcuts, 'ConfigureShortcuts', [
      session,
      const DBusString(''),
      DBusDict.stringVariant(const {}),
    ]);
  });

  /// One thing at a time: a call may end while the session is being made.
  Future<void> _next(Future<void> Function() job) =>
      _queue = _queue.then((_) => job()).catchError((Object e) {
        debugPrint('global shortcuts portal: $e');
      });

  Future<void> _bind(Preferences preferences, Set<CallAction> actions) async {
    final created = await _request('CreateSession', const [], {
      'session_handle_token': DBusString(_token()),
    });
    final handle = created?['session_handle']?.asString();
    if (handle == null) return;
    final session = _session = DBusObjectPath(handle);
    final texts = textsFor(preferences.language.value);
    final bound = await _request('BindShortcuts', [
      session,
      DBusArray(DBusSignature('(sa{sv})'), [
        for (final action in actions)
          DBusStruct([
            DBusString(action.name),
            DBusDict.stringVariant({
              'description': DBusString(action.label(texts)),
              if (preferences.shortcut(action)?.portalTrigger
                  case final trigger?)
                'preferred_trigger': DBusString(trigger),
            }),
          ]),
      ]),
      const DBusString(''),
    ]);
    // Backed out: nothing holds the session then.
    if (bound == null) return _close();
    _read(bound['shortcuts']);
  }

  Future<void> _close() async {
    final session = _session;
    if (session == null) return;
    _session = null;
    await DBusRemoteObject(
      _client,
      name: _name,
      path: session,
    ).callMethod('org.freedesktop.portal.Session', 'Close', const []);
  }

  void _read(DBusValue? shortcuts) {
    if (shortcuts == null) return;
    final names = CallAction.values.asNameMap();
    keys = {
      for (final shortcut in shortcuts.asArray())
        if (shortcut.asStruct() case [final id, final about])
          ?names[id.asString()]: readableTrigger(
            about.asStringVariantDict()['trigger_description']?.asString() ??
                '',
          ),
    };
    notifyListeners();
  }

  String _token() => 'wisetalk${_random.nextInt(1 << 32)}';

  /// Calls a portal method that answers with a signal on a request object;
  /// `null` when the person or the portal refused.
  Future<Map<String, DBusValue>?> _request(
    String method,
    List<DBusValue> values, [
    Map<String, DBusValue> options = const {},
  ]) async {
    final token = _token();
    final answer = _answers[token] = Completer();
    try {
      await _portal.callMethod(_shortcuts, method, [
        ...values,
        DBusDict.stringVariant({...options, 'handle_token': DBusString(token)}),
      ]);
      // The person takes their time, but a portal that crashed never answers.
      return await answer.future.timeout(
        const Duration(minutes: 5),
        onTimeout: () => null,
      );
    } finally {
      _answers.remove(token);
    }
  }

  void _signal(DBusSignal signal) {
    final values = signal.values;
    switch ((signal.interface, signal.name)) {
      case ('org.freedesktop.portal.Request', 'Response'):
        _answers[signal.path.value.split('/').last]?.complete(
          values[0].asUint32() == 0 ? values[1].asStringVariantDict() : null,
        );
      case ('org.freedesktop.portal.Session', 'Closed')
          when signal.path == _session:
        _session = null;
      case (_shortcuts, 'Activated') when values[0] == _session:
        final action = CallAction.values.asNameMap()[values[1].asString()];
        if (action != null) _pressed.add(action);
      case (_shortcuts, 'ShortcutsChanged') when values[0] == _session:
        _read(values[1]);
    }
  }
}

/// GNOME describes keys as `Press <Shift><Control>m`: Ctrl+Shift+M instead,
/// and any other description as it is.
@visibleForTesting
String readableTrigger(String description) {
  final keys = RegExp(r'((?:<\w+>)+)(\w+)').firstMatch(description);
  if (keys == null) return description;
  final held = keys[1]!;
  final key = keys[2]!;
  return [
    if (held.contains('<Control>') || held.contains('<Primary>')) 'Ctrl',
    if (held.contains('<Alt>')) 'Alt',
    if (held.contains('<Shift>')) 'Shift',
    if (held.contains('<Super>')) 'Super',
    key.length == 1 ? key.toUpperCase() : key,
  ].join('+');
}

/// Wayland's, for the whole app; `null` where apps grab keys themselves.
final PortalShortcuts? portalShortcuts = isWayland ? PortalShortcuts() : null;
