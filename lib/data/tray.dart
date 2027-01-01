// Wisetalk without its window on the desktop (WLK-9): closing the window
// hides it while the call, the gateway and notifications go on, and an icon
// in the tray brings it back or quits. Only while signed in: at the sign-in
// screen there is nothing to keep running. GNOME shows no tray without an
// extension; there the app list opens the window again, and Settings quit.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tray_manager/tray_manager.dart' as native;

import 'app_window.dart';
import 'connection.dart';
import 'language.dart';
import 'preferences.dart';
import 'stay_connected.dart' show awayFrom;
import 'updates.dart';

class Tray {
  Tray(this._preferences, this._updates) {
    _preferences.addListener(_follow);
    _preferences.language.addListener(_follow);
    _updates.addListener(_follow);
    _sight = AppLifecycleListener(
      onStateChange: (state) => _connection?.voice.outOfSight = awayFrom(state),
    );
  }

  final Preferences _preferences;
  final Updates _updates;
  late final AppLifecycleListener _sight;
  Connection? _connection;
  bool _keeping = false;

  native.TrayIcon? _icon;
  native.Menu? _menu;

  /// Kept with the menu: a collected item stops telling of its clicks.
  List<native.MenuItem> _items = const [];

  /// What the menu was made for: its language, and whether an update waits.
  (String?, bool)? _shown;

  set connection(Connection? value) {
    _connection = value;
    value?.voice.outOfSight = awayFrom(WidgetsBinding.instance.lifecycleState);
    _follow();
  }

  void _follow() {
    final keep = _connection != null && _preferences.keepRunning;
    if (keep != _keeping) {
      _keeping = keep;
      unawaited(setKeepRunning(keep));
    }
    final wanted = keep
        ? (_preferences.language.value, _updates.ready != null)
        : null;
    if (wanted == _shown) return;
    _shown = wanted;
    try {
      if (wanted == null) {
        _remove();
      } else {
        _show();
      }
    } catch (e) {
      debugPrint('no tray icon: $e');
    }
  }

  void _show() {
    final icon = _icon ??= _create();
    final menu = native.Menu.create();
    if (icon == null || menu == null) return;
    final texts = textsFor(_preferences.language.value);
    final items = <native.MenuItem>[];
    void add(String label, Future<void> Function() action) {
      final item = native.MenuItem.createWithLabelAndType(
        label,
        native.MenuItemType.normal,
      );
      if (item == null) return;
      item.addListener((event) {
        if (event is native.MenuItemClickedEvent) unawaited(action());
      });
      menu.addItem(item);
      items.add(item);
    }

    add(texts.trayOpen, showWindow);
    if (_updates.ready != null) {
      add(texts.workspaceRestartToUpdate, _updates.restart);
    }
    menu.addSeparator();
    add(texts.trayQuit, () => quitApp(_preferences));
    icon.setContextMenu(menu);
    icon.setContextMenuTrigger(
      // Where a menu bar icon is clicked, its menu opens.
      defaultTargetPlatform == TargetPlatform.macOS
          ? native.ContextMenuTrigger.clicked
          : native.ContextMenuTrigger.rightClicked,
    );
    icon.setVisible(true);
    _replaceMenu(menu, items);
  }

  native.TrayIcon? _create() {
    final icon = native.TrayIcon.create();
    if (icon == null) return null;
    icon.icon = native.ImageAsset.fromAsset('assets/tray.png');
    icon.setTooltip('Wisetalk');
    // On macOS as well: the package opens the menu only for an icon somebody
    // listens to, and without this the release build crashes the compiler.
    icon.addListener((event) {
      if (defaultTargetPlatform == TargetPlatform.macOS) return;
      // GNOME's extension tells only of double clicks.
      if (event is native.TrayIconClickedEvent ||
          event is native.TrayIconDoubleClickedEvent) {
        unawaited(showWindow());
      }
    });
    return icon;
  }

  void _replaceMenu(native.Menu? menu, List<native.MenuItem> items) {
    final (oldMenu, oldItems) = (_menu, _items);
    _menu = menu;
    _items = items;
    // Not from inside a click on one of them.
    Timer.run(() {
      for (final item in oldItems) {
        item.dispose();
      }
      oldMenu?.dispose();
    });
  }

  void _remove() {
    _icon?.setVisible(false);
    _icon?.dispose();
    _icon = null;
    _replaceMenu(null, const []);
  }

  void dispose() {
    _sight.dispose();
    _updates.removeListener(_follow);
    _preferences.language.removeListener(_follow);
    _preferences.removeListener(_follow);
    if (_shown != null) _remove();
  }
}

final trayProvider = Provider<void>((ref) {
  if (!isDesktop) return;
  final tray = Tray(ref.read(preferencesProvider), ref.read(updatesProvider));
  ref.onDispose(tray.dispose);
  ref.listen(connectionProvider, (_, next) {
    if (next.isLoading) return;
    tray.connection = next.hasValue ? next.value : null;
  }, fireImmediately: true);
});
