// Settings: the account's picture and sign-in methods, the interface's
// language, which microphone, camera and speakers and a test of them, voice
// processing, summons, notifications (on Android with Stay Connected, for
// summons while Wisetalk is closed), on desktops keyboard shortcuts, and the
// licences of what the app is made of.
// The web client's Settings dialog, plus the app's own notification switches
// and shortcuts. Everything applies as it changes, so the sheet has Done
// only.

import 'dart:async';
import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:livekit_client/livekit_client.dart' as lk;
import 'package:url_launcher/url_launcher.dart';

import '../data/api.dart';
import '../data/app_window.dart';
import '../data/crash_reports.dart';
import '../data/gateway.dart';
import '../data/global_shortcuts.dart';
import '../data/howly/howly.dart' show tongues;
import '../data/input_filters.dart';
import '../data/language.dart';
import '../data/portal_shortcuts.dart';
import '../data/preferences.dart';
import '../data/shortcuts.dart';
import '../data/stay_connected.dart';
import '../data/updates.dart';
import '../data/voice.dart';
import '../data/voice_cleaner.dart';
import '../l10n/app_localizations.dart';
import '../src/rust/api/picture.dart';
import '../src/rust/api/voice.dart';
import '../theme.dart';
import 'common.dart';
import 'device_tests.dart';
import 'settings_sheet.dart';

class SettingsDialog extends StatefulWidget {
  const SettingsDialog({
    super.key,
    required this.gateway,
    required this.voice,
    required this.preferences,
    this.stayConnected,
  });

  final Gateway gateway;
  final Voice voice;
  final Preferences preferences;

  /// Android only.
  final StayConnected? stayConnected;

  @override
  State<SettingsDialog> createState() => _SettingsDialogState();
}

class _SettingsDialogState extends State<SettingsDialog> {
  List<lk.MediaDevice> _devices = [];
  StreamSubscription<List<lk.MediaDevice>>? _changes;
  bool? _allowSummons;
  List<Identity> _identities = const [];
  bool _busy = false;
  String? _profileError;
  String? _summonsError;
  String? _nicknamesError;

  Preferences get _prefs => widget.preferences;
  Gateway get _gateway => widget.gateway;
  Api get _api => _gateway.session.api;
  bool get _account => !_gateway.session.me.isGuest;

  @override
  void initState() {
    super.initState();
    unawaited(_refresh());
    _changes = lk.Hardware.instance.onDeviceChange.stream.listen(
      (devices) => setState(() => _devices = devices),
    );
    if (_account) {
      _api
          .settings()
          .then((s) {
            if (mounted) setState(() => _allowSummons = s.allowSummons);
          })
          .catchError((Object _) {});
      // Older servers have no such list; then the group stays away.
      _api
          .identities()
          .then((list) {
            if (mounted) setState(() => _identities = list);
          })
          .catchError((Object _) {});
    }
  }

  @override
  void dispose() {
    unawaited(_changes?.cancel());
    super.dispose();
  }

  /// Stay Connected on or off; on, the phone may put Wisetalk to sleep
  /// unless it lets it stay, so Android asks right away.
  Future<void> _setStayConnected(bool on) async {
    _change(() => _prefs.stayConnected = on);
    final stay = widget.stayConnected;
    if (on && stay != null && !await stay.batteryExempt()) {
      await stay.askBattery();
    }
  }

  Future<void> _openSteps() async {
    final steps = await widget.stayConnected?.steps();
    if (steps != null) {
      await launchUrl(steps, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _refresh() async {
    final devices = await lk.Hardware.instance.enumerateDevices();
    if (mounted) setState(() => _devices = devices);
  }

  List<lk.MediaDevice> _of(String kind) =>
      _devices.where((d) => d.kind == kind && d.deviceId.isNotEmpty).toList();

  Future<void> _pickPicture() async {
    final texts = AppLocalizations.of(context);
    final file = await openFile(
      acceptedTypeGroups: [
        XTypeGroup(
          label: texts.settingsPictures,
          extensions: const ['png', 'jpg', 'jpeg', 'webp', 'gif'],
          mimeTypes: const [
            'image/png',
            'image/jpeg',
            'image/webp',
            'image/gif',
          ],
          uniformTypeIdentifiers: const ['public.image'],
        ),
      ],
    );
    if (file == null) return;
    setState(() {
      _busy = true;
      _profileError = null;
    });
    try {
      final (bytes, kind) = await prepareAvatar(
        bytes: await file.readAsBytes(),
      );
      final version = await _api.setAvatar(bytes, kind);
      _gateway.avatarChanged(version);
    } catch (e) {
      _profileError = e is ApiException ? e.message : texts.profileUploadFailed;
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _removePicture() async {
    final texts = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _profileError = null;
    });
    try {
      await _api.removeAvatar();
      _gateway.avatarChanged(null);
    } catch (e) {
      _profileError = texts.profileRemoveFailed;
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _setAllowSummons(bool allow) async {
    final texts = AppLocalizations.of(context);
    setState(() {
      _allowSummons = allow;
      _summonsError = null;
    });
    try {
      await _api.setAllowSummons(allow);
    } catch (_) {
      if (mounted) {
        setState(() {
          _allowSummons = !allow;
          _summonsError = texts.saveFailed;
        });
      }
    }
  }

  Future<void> _showNicknames(bool on) async {
    final texts = AppLocalizations.of(context);
    setState(() => _nicknamesError = null);
    try {
      await _gateway.chooseNicknames(on: on);
      if (mounted) setState(() {});
    } catch (_) {
      if (mounted) setState(() => _nicknamesError = texts.saveFailed);
    }
  }

  void _change(void Function() edit, {bool sliding = false}) {
    setState(edit);
    _prefs.changed(sliding: sliding);
  }

  /// Which microphone, camera or speakers: the system's own, or one of
  /// those plugged in. One chosen earlier and unplugged since reads as the
  /// default.
  Widget _device(
    String label,
    String kind,
    String? value,
    void Function(String?) set,
  ) {
    final devices = _of(kind);
    return PickerRow<String?>(
      label: label,
      value: devices.any((d) => d.deviceId == value) ? value : null,
      options: [
        (null, AppLocalizations.of(context).settingsSystemDefault),
        for (final d in devices)
          (d.deviceId, d.label.isEmpty ? label : d.label),
      ],
      onChanged: (id) => _change(() => set(id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final me = _gateway.session.me;
    final picture = _gateway.myAvatar;
    final texts = AppLocalizations.of(context);
    final language = _prefs.language.value;
    return SettingsSheet(
      title: texts.settingsTitle,
      children: [
        if (_account)
          SettingsGroup(
            error: _profileError,
            children: [
              SettingsRow(
                leading: Avatar(
                  name: me.displayName,
                  size: 56,
                  image: _gateway.avatar(me.id, picture),
                ),
                label: me.displayName,
                detail: me.username == null ? null : '@${me.username}',
              ),
              ButtonRow(
                label: picture == null
                    ? texts.profileAddPicture
                    : texts.profileChangePicture,
                onTap: _busy ? null : _pickPicture,
              ),
              if (picture != null)
                ButtonRow(
                  label: texts.profileRemovePicture,
                  destructive: true,
                  onTap: _busy ? null : _removePicture,
                ),
            ],
          ),
        if (_identities.isNotEmpty)
          SettingsGroup(
            header: texts.settingsSignInMethods,
            footer: texts.settingsSignInMethodsHint,
            children: [
              for (final identity in _identities)
                SettingsRow(
                  label: identity.provider.label,
                  detail: identity.username == null
                      ? null
                      : '@${identity.username}',
                ),
            ],
          ),
        // Each language's name is written in that language, to be found by
        // whoever reads it. Picking one turns the whole app at once.
        SettingsGroup(
          error: _nicknamesError,
          children: [
            PickerRow<String?>(
              label: texts.settingsLanguage,
              value: languages.containsKey(language) ? language : null,
              options: [
                (null, texts.settingsSystemDefault),
                for (final MapEntry(:key, :value) in languages.entries)
                  (key, value),
              ],
              optionLocale: (tag) => tag == null ? null : localeOf(tag),
              onChanged: (tag) => _change(() => _prefs.language.value = tag),
            ),
            if (_gateway.byNickname case final byNickname?)
              SwitchRow(
                label: texts.settingsNicknames,
                detail: texts.settingsNicknamesDetail,
                value: byNickname,
                onChanged: _showNicknames,
              ),
          ],
        ),
        SettingsGroup(
          header: texts.settingsAudioVideo,
          children: [
            _device(
              texts.settingsMicrophone,
              'audioinput',
              _prefs.microphone,
              (id) => _prefs.microphone = id,
            ),
            _device(
              texts.settingsCamera,
              'videoinput',
              _prefs.camera,
              (id) => _prefs.camera = id,
            ),
            if (Platform.isAndroid)
              SwitchRow(
                label: texts.settingsSpeakerphone,
                detail: texts.settingsSpeakerphoneDetail,
                value: _prefs.speakerphone,
                onChanged: (on) => _change(() => _prefs.speakerphone = on),
              )
            else
              _device(
                texts.settingsOutput,
                'audiooutput',
                _prefs.speaker,
                (id) => _prefs.speaker = id,
              ),
          ],
        ),
        DeviceTests(
          voice: widget.voice,
          microphone: _prefs.microphone,
          processing: _prefs.processing,
          speaker: _prefs.speaker,
          camera: _prefs.camera,
          onAllowed: () => unawaited(_refresh()),
        ),
        SettingsGroup(
          footer: _prefs.pushToTalk
              ? hasShortcuts
                    ? texts.microphonePushHint
                    : texts.microphonePushHintTouch
              : null,
          children: [
            PickerRow<bool>(
              label: texts.microphoneMode,
              value: _prefs.pushToTalk,
              options: [
                (false, texts.microphoneOpen),
                (true, texts.microphonePush),
              ],
              onChanged: (on) => _change(() => _prefs.pushToTalk = on),
            ),
          ],
        ),
        // Where the device filters the microphone itself there is
        // nothing to choose (WLK-2).
        if (!inputFilters.byDevice)
          SettingsGroup(
            footer: switch (_prefs.processing) {
              VoiceProcessing.off => texts.settingsVoiceProcessingOffHint,
              VoiceProcessing.standard =>
                texts.settingsVoiceProcessingStandardHint,
              VoiceProcessing.isolation =>
                texts.settingsVoiceProcessingIsolationHint,
            },
            children: [
              PickerRow<VoiceProcessing>(
                label: texts.settingsVoiceProcessing,
                value: _prefs.processing,
                options: [
                  (VoiceProcessing.off, texts.settingsVoiceProcessingOff),
                  (
                    VoiceProcessing.standard,
                    texts.settingsVoiceProcessingStandard,
                  ),
                  if (VoiceCleaner.available)
                    (
                      VoiceProcessing.isolation,
                      texts.settingsVoiceProcessingIsolation,
                    ),
                ],
                onChanged: (how) => _change(() => _prefs.processing = how),
              ),
            ],
          ),
        SettingsGroup(
          children: [
            SwitchRow(
              label: texts.settingsCues,
              detail: texts.settingsCuesDetail,
              value: _prefs.cues,
              onChanged: (on) => _change(() => _prefs.cues = on),
            ),
            SwitchRow(
              label: texts.settingsPingAndLoss,
              detail: texts.settingsPingAndLossDetail,
              value: _prefs.showPingAndLoss,
              onChanged: (on) => _change(() => _prefs.showPingAndLoss = on),
            ),
          ],
        ),
        SettingsGroup(
          children: [
            SwitchRow(
              label: texts.settingsHowly,
              detail: texts.settingsHowlyDetail,
              value: _prefs.howly,
              onChanged: (on) => _change(() => _prefs.howly = on),
            ),
            if (_prefs.howly) ...[
              SettingsRow(
                label: texts.settingsHowlyVolume,
                trailing: SizedBox(
                  width: 180,
                  child: Slider(
                    value: _prefs.howlyVolume,
                    divisions: 20,
                    semanticFormatterCallback: (value) =>
                        texts.personVolume((value * 100).round()),
                    onChanged: (value) => _change(
                      () => _prefs.howlyVolume = value,
                      sliding: true,
                    ),
                  ),
                ),
              ),
              PickerRow<String?>(
                label: texts.settingsHowlyLanguage,
                value: _prefs.howlyLanguage,
                options: [
                  (null, texts.settingsHowlyFollows),
                  for (final tongue in tongues) (tongue, languages[tongue]!),
                ],
                optionLocale: (tongue) =>
                    tongue == null ? null : localeOf(tongue),
                onChanged: (tongue) =>
                    _change(() => _prefs.howlyLanguage = tongue),
              ),
            ],
          ],
        ),
        if (hasShortcuts) _ShortcutsGroup(preferences: _prefs),
        if (portalShortcuts case final portal?)
          _PortalShortcutsGroup(portal: portal, preferences: _prefs),
        if (_account && _allowSummons != null)
          SettingsGroup(
            header: texts.summonsHeader,
            error: _summonsError,
            children: [
              SwitchRow(
                label: texts.summonsAllow,
                value: _allowSummons!,
                onChanged: _setAllowSummons,
              ),
            ],
          ),
        SettingsGroup(
          header: texts.settingsNotificationsHere,
          footer: texts.settingsNotificationsHint,
          children: [
            SwitchRow(
              label: texts.settingsNotifyMessages,
              detail: texts.settingsNotifyMessagesDetail,
              value: _prefs.notifyMessages,
              onChanged: (on) => _change(() => _prefs.notifyMessages = on),
            ),
            SwitchRow(
              label: texts.settingsNotifySummons,
              detail: texts.settingsNotifySummonsDetail,
              value: _prefs.notifySummons,
              onChanged: (on) => _change(() => _prefs.notifySummons = on),
            ),
          ],
        ),
        if (widget.stayConnected != null && _account && _prefs.notifySummons)
          SettingsGroup(
            footer: texts.settingsStayConnectedHint,
            children: [
              SwitchRow(
                label: texts.settingsStayConnected,
                detail: texts.settingsStayConnectedDetail,
                value: _prefs.stayConnected,
                onChanged: (on) => unawaited(_setStayConnected(on)),
              ),
              ButtonRow(
                label: texts.settingsStayConnectedSteps,
                onTap: () => unawaited(_openSteps()),
              ),
            ],
          ),
        if (isDesktop)
          SettingsGroup(
            footer: texts.settingsKeepRunningHint,
            children: [
              SwitchRow(
                label: texts.settingsKeepRunning,
                value: _prefs.keepRunning,
                onChanged: (on) => _change(() => _prefs.keepRunning = on),
              ),
              ButtonRow(label: texts.trayQuit, onTap: () => quitApp(_prefs)),
            ],
          ),
        if (crashReports.available)
          SettingsGroup(
            header: texts.settingsPrivacy,
            footer: texts.settingsCrashReportsHint,
            children: [
              SwitchRow(
                label: texts.settingsCrashReports,
                value: _prefs.crashReports,
                onChanged: (on) => _change(() => _prefs.crashReports = on),
              ),
            ],
          ),
        SettingsGroup(
          header: texts.settingsAbout,
          footer: texts.aboutHowly,
          children: [
            ButtonRow(
              label: MaterialLocalizations.of(context).licensesPageTitle,
              onTap: () => showLicensePage(
                context: context,
                applicationName: 'Wisetalk',
                applicationVersion: versionName,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// One row per call action with its keys. Clicking a row records the next
/// combination pressed; Backspace removes the shortcut, Esc keeps it.
class _ShortcutsGroup extends StatefulWidget {
  const _ShortcutsGroup({required this.preferences});

  final Preferences preferences;

  @override
  State<_ShortcutsGroup> createState() => _ShortcutsGroupState();
}

class _ShortcutsGroupState extends State<_ShortcutsGroup> {
  /// Takes the keys while recording, before the sheet sees Esc.
  final _focus = FocusNode(debugLabel: 'shortcut recorder');
  CallAction? _recording;
  String? _refusal;

  Preferences get _prefs => widget.preferences;

  @override
  void initState() {
    super.initState();
    // Clicking elsewhere stops recording.
    _focus.addListener(() {
      if (!_focus.hasFocus && _recording != null) {
        setState(() => _recording = null);
      }
    });
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  void _record(CallAction action) {
    setState(() {
      _recording = _recording == action ? null : action;
      _refusal = null;
    });
    if (_recording != null) _focus.requestFocus();
  }

  void _done([KeyCombo? combo, bool clear = false]) {
    final action = _recording;
    if (action != null && (combo != null || clear)) {
      _prefs.setShortcut(action, combo);
    }
    setState(() {
      _recording = null;
      _refusal = null;
    });
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    final action = _recording;
    if (action == null) return KeyEventResult.ignored;
    if (event is! KeyDownEvent) return KeyEventResult.handled;
    final combo = KeyCombo.fromEvent(event, HardwareKeyboard.instance);
    // Only modifiers so far: wait for the key.
    if (combo == null) return KeyEventResult.handled;
    if (combo == const KeyCombo(PhysicalKeyboardKey.escape)) {
      _done();
    } else if (combo == const KeyCombo(PhysicalKeyboardKey.backspace)) {
      _done(null, true);
    } else if (_refused(combo, action) case final refusal?) {
      setState(() => _refusal = refusal);
    } else {
      _done(combo);
    }
    return KeyEventResult.handled;
  }

  String? _refused(KeyCombo combo, CallAction action) {
    final texts = AppLocalizations.of(context);
    if (combo.refusalText(texts) case final refusal?) return refusal;
    for (final other in CallAction.values) {
      if (other != action && _prefs.shortcut(other) == combo) {
        return texts.settingsShortcutTaken(combo.label, other.label(texts));
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return Focus(
      focusNode: _focus,
      onKeyEvent: _key,
      child: SettingsGroup(
        header: texts.settingsShortcuts,
        error: _refusal,
        footer: _recording != null
            ? texts.settingsShortcutsRecording
            : globalShortcutsAvailable
            ? texts.settingsShortcutsGlobal
            : texts.settingsShortcutsWayland,
        children: [
          for (final action in _prefs.callActions)
            SettingsRow(
              label: action.label(texts),
              trailing: _Keys(
                recording: _recording == action,
                combo: _prefs.shortcut(action),
              ),
              onTap: () => _record(action),
            ),
        ],
      ),
    );
  }
}

/// Wayland: the shortcuts that work from any app, with the keys the desktop
/// gave them. Its own dialog picks them, not a row here.
class _PortalShortcutsGroup extends StatefulWidget {
  const _PortalShortcutsGroup({
    required this.portal,
    required this.preferences,
  });

  final PortalShortcuts portal;
  final Preferences preferences;

  @override
  State<_PortalShortcutsGroup> createState() => _PortalShortcutsGroupState();
}

class _PortalShortcutsGroupState extends State<_PortalShortcutsGroup> {
  @override
  void initState() {
    super.initState();
    unawaited(widget.portal.prepare());
    // Bound while Settings show: the desktop tells keys only then.
    unawaited(widget.portal.hold(this, widget.preferences));
  }

  @override
  void dispose() {
    unawaited(widget.portal.release(this));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final portal = widget.portal;
    return ListenableBuilder(
      listenable: portal,
      builder: (context, _) {
        if (!portal.available) return const SizedBox.shrink();
        return SettingsGroup(
          header: texts.settingsSystemShortcuts,
          footer: [
            texts.settingsSystemShortcutsHint,
            if (portal.repeats && widget.preferences.pushToTalk)
              texts.settingsSystemShortcutsTalk,
          ].join(' '),
          children: [
            for (final MapEntry(:key, :value) in portal.keys.entries)
              SettingsRow(
                label: key.label(texts),
                value: value.isEmpty ? texts.settingsShortcutNone : value,
              ),
            // Push to Talk may have come after the rest was set up.
            if (!widget.preferences.callActions.any(portal.keys.containsKey) ||
                (widget.preferences.pushToTalk &&
                    !portal.keys.containsKey(CallAction.talk)))
              ButtonRow(
                label: texts.settingsSystemShortcutsSetUp,
                onTap: () => portal.choose(this, widget.preferences),
              )
            else if (portal.canConfigure)
              ButtonRow(
                label: texts.settingsSystemShortcutsChange,
                onTap: portal.configure,
              ),
          ],
        );
      },
    );
  }
}

/// The keys of one shortcut, or what recording is waiting for.
class _Keys extends StatelessWidget {
  const _Keys({required this.recording, required this.combo});

  final bool recording;
  final KeyCombo? combo;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final texts = AppLocalizations.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: recording ? palette.accent.withValues(alpha: 0.2) : palette.fill,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: Text(
          recording
              ? texts.settingsShortcutPressKeys
              : combo?.label ?? texts.settingsShortcutNone,
          style: TextStyle(
            color: recording || combo != null ? palette.text : palette.muted,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}
