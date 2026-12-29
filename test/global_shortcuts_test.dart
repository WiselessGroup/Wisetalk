import 'package:flutter_test/flutter_test.dart';
import 'package:wisetalk/data/global_shortcuts.dart';
import 'package:wisetalk/data/preferences.dart';
import 'package:wisetalk/data/secrets.dart';
import 'package:wisetalk/data/shortcuts.dart';
import 'package:wisetalk/src/rust/api/hotkeys.dart';

void main() {
  test('bound actions are registered only while in a call', () {
    final preferences = Preferences(MemorySecrets())
      ..shortcutChanges = {CallAction.toggleAway: null};
    List<GlobalHotkey> wanted({bool inCall = true}) =>
        wantedHotkeys(inCall: inCall, preferences: preferences);
    const mute = GlobalHotkey(
      action: 'toggleMute',
      combo: 'control+shift+0x00070010',
    );
    expect(wanted(), [mute]);
    expect(wanted(inCall: false), isEmpty);

    preferences.pushToTalk = true;
    expect(wanted(), [
      const GlobalHotkey(action: 'talk', combo: 'control+shift+0x0007002c'),
      mute,
    ]);
  });
}
