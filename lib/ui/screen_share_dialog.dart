// Before sharing: what it's for (text or motion), which screen or window,
// and on Windows and Android whether its sound goes too. On Wayland and Android the
// system asks what to share itself, so all that's left is two choices: on a
// phone they rise from the bottom (a short SettingsSheet, ADR-0029) instead
// of taking the whole screen.

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart' as rtc;
import 'package:wiseless_icons/wiseless_icons.dart';

import '../data/preferences.dart';
import '../data/voice.dart';
import '../l10n/app_localizations.dart';
import '../theme.dart';
import 'settings_sheet.dart';

typedef ScreenShareChoice = ({
  String? source,
  ScreenQuality quality,
  bool sound,
});

/// On Wayland apps can't list screens or windows: a system dialog picks.
bool get systemPicksScreen =>
    Platform.isLinux && Platform.environment['XDG_SESSION_TYPE'] == 'wayland';

/// Whether the app lists nothing and the system asks instead: Wayland's
/// portal, or Android's own "entire screen or one app" question.
bool get _systemAsks => systemPicksScreen || Platform.isAndroid;

class ScreenShareDialog extends StatefulWidget {
  const ScreenShareDialog({
    super.key,
    required this.preferences,
    this.sound = true,
  });

  /// Remembers the quality and the sound switch.
  final Preferences preferences;

  /// Off while a sound stream of ours runs: the screen goes without its own.
  final bool sound;

  @override
  State<ScreenShareDialog> createState() => _ScreenShareDialogState();
}

class _ScreenShareDialogState extends State<ScreenShareDialog> {
  late var _quality =
      ScreenQuality.values.asNameMap()[widget.preferences.screenQuality] ??
      ScreenQuality.text;
  late final Future<List<rtc.DesktopCapturerSource>> _sources = _systemAsks
      ? Future.value(const [])
      : rtc.desktopCapturer.getSources(
          types: [rtc.SourceType.Screen, rtc.SourceType.Window],
          thumbnailSize: rtc.ThumbnailSize(320, 180),
        );
  rtc.DesktopCapturerSource? _source;
  late bool _sound = widget.preferences.screenSound;

  bool get _offersSound => screenSoundAvailable && widget.sound;

  void _share() {
    final sound = _offersSound && _sound;
    final preferences = widget.preferences;
    if (preferences.screenQuality != _quality.name ||
        (screenSoundAvailable && preferences.screenSound != _sound)) {
      preferences.screenQuality = _quality.name;
      if (screenSoundAvailable) preferences.screenSound = _sound;
      preferences.changed();
    }
    Navigator.pop<ScreenShareChoice>(context, (
      source: _source?.id,
      quality: _quality,
      sound: sound,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final texts = AppLocalizations.of(context);
    final ready = _systemAsks || _source != null;
    Widget quality(
      ScreenQuality value,
      WiselessIconData icon,
      String label,
      String detail,
    ) => CheckRow(
      leading: WiselessIcon(icon, color: palette.muted),
      label: label,
      detail: detail,
      selected: _quality == value,
      onTap: () => setState(() => _quality = value),
    );
    return SettingsSheet(
      title: texts.screenShareTitle,
      action: texts.screenShareAction,
      wide: !_systemAsks,
      onAction: ready ? () async => _share() : null,
      children: [
        SettingsGroup(
          header: texts.screenShareBestFor,
          footer: Platform.isAndroid
              ? texts.screenShareAndroidHint
              : systemPicksScreen
              ? texts.screenShareWaylandHint
              : null,
          children: [
            quality(
              ScreenQuality.text,
              WiselessIcons.squareText,
              texts.screenShareText,
              texts.screenShareTextDetail,
            ),
            quality(
              ScreenQuality.motion,
              WiselessIcons.gamepad2,
              texts.screenShareMotion,
              texts.screenShareMotionDetail,
            ),
          ],
        ),
        if (!_systemAsks)
          SettingsGroup(
            header: texts.screenShareSource,
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: _SourcePicker(
                  sources: _sources,
                  selected: _source?.id,
                  onSelect: (source) => setState(() => _source = source),
                ),
              ),
            ],
          ),
        if (_offersSound)
          SettingsGroup(
            footer: Platform.isAndroid
                ? texts.screenShareSoundPhone
                : Platform.isLinux
                ? texts.screenShareSoundScreen
                : switch (_source?.type) {
                    rtc.SourceType.Window => texts.screenShareSoundWindow,
                    rtc.SourceType.Screen => texts.screenShareSoundScreen,
                    null => texts.screenShareSoundAny,
                  },
            children: [
              SwitchRow(
                label: texts.screenShareSound,
                value: _sound,
                onChanged: (on) => setState(() => _sound = on),
              ),
            ],
          ),
      ],
    );
  }
}

class _SourcePicker extends StatelessWidget {
  const _SourcePicker({
    required this.sources,
    required this.selected,
    required this.onSelect,
  });

  final Future<List<rtc.DesktopCapturerSource>> sources;
  final String? selected;
  final void Function(rtc.DesktopCapturerSource) onSelect;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return FutureBuilder(
      future: sources,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Text(
            AppLocalizations.of(context).screenShareListFailed,
            style: TextStyle(color: palette.error),
          );
        }
        final list = snapshot.data;
        if (list == null) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: CircularProgressIndicator(),
            ),
          );
        }
        return ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 360),
          child: GridView.extent(
            shrinkWrap: true,
            maxCrossAxisExtent: 180,
            childAspectRatio: 16 / 12,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            children: [
              for (final source in list)
                _SourceTile(
                  source: source,
                  selected: source.id == selected,
                  onTap: () => onSelect(source),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _SourceTile extends StatelessWidget {
  const _SourceTile({
    required this.source,
    required this.selected,
    required this.onTap,
  });

  final rtc.DesktopCapturerSource source;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final thumbnail = source.thumbnail;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? palette.accent : palette.separator,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: thumbnail == null || thumbnail.isEmpty
                  ? WiselessIcon(
                      source.type == rtc.SourceType.Screen
                          ? WiselessIcons.monitor
                          : WiselessIcons.appWindow,
                      color: palette.muted,
                    )
                  : Image.memory(
                      thumbnail,
                      fit: BoxFit.contain,
                      gaplessPlayback: true,
                    ),
            ),
            const SizedBox(height: 4),
            Text(
              source.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: palette.text),
            ),
          ],
        ),
      ),
    );
  }
}

/// Where GStreamer can't read PipeWire ([Voice.startPortalScreen]): has the
/// system ask libwebrtc which screen to share, and waits for the answer: the
/// source to share, or `null` if the person backed out.
///
/// Sharing on Wayland goes through a portal session twice: once for the
/// source list, once for the capture. Asked at once, the system shows two
/// dialogs. The capture reuses the list's answer (WebRTC keeps a restore
/// token for it) only once that answer is in, so this waits for the list's
/// first frame before handing the source over.
///
/// libwebrtc keeps that list, and its answer, for the life of the app:
/// later shares return at once with the same screen, and its window capture
/// would crash there.
Future<String?> askSystemForScreen(BuildContext context) => showDialog<String>(
  context: context,
  barrierDismissible: false,
  builder: (context) => const _SystemPicker(),
);

class _SystemPicker extends StatefulWidget {
  const _SystemPicker();

  @override
  State<_SystemPicker> createState() => _SystemPickerState();
}

class _SystemPickerState extends State<_SystemPicker> {
  bool _done = false;

  @override
  void initState() {
    super.initState();
    unawaited(_wait());
  }

  @override
  void dispose() {
    _done = true;
    super.dispose();
  }

  Future<void> _wait() async {
    String? picked;
    try {
      final sources = await rtc.desktopCapturer.getSources(
        types: [rtc.SourceType.Screen],
        thumbnailSize: rtc.ThumbnailSize(16, 9),
      );
      final source = sources.firstOrNull;
      // Every half second until the person answers: the list's capturer
      // has a frame only once they have.
      for (var i = 0; source != null && !_done && i < 600; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 500));
        if (_done) break;
        try {
          final frame = await rtc.WebRTC.invokeMethod<Uint8List, dynamic>(
            'getDesktopSourceThumbnail',
            {
              'sourceId': source.id,
              'thumbnailSize': {'width': 16, 'height': 9},
            },
          );
          if (frame != null && frame.isNotEmpty) {
            picked = source.id;
            break;
          }
        } catch (_) {
          // No frame yet.
        }
      }
    } catch (e) {
      debugPrint('cannot ask the system for a screen: $e');
    }
    if (!_done && mounted) Navigator.pop(context, picked);
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(texts.screenShareChooseTitle),
      content: Text(
        texts.screenShareChooseHint,
        style: TextStyle(color: context.palette.muted),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(texts.cancel),
        ),
      ],
    );
  }
}
