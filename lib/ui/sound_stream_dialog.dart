// Before streaming sound: which program, out of those that play now (on macOS
// those that are open), or everything but Wisetalk, and what the others see it
// called.

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';

import '../data/protocol.dart';
import '../data/voice.dart';
import '../l10n/app_localizations.dart';
import '../src/rust/api/screen_sound.dart';
import 'settings_sheet.dart';

class SoundStreamDialog extends StatefulWidget {
  const SoundStreamDialog({super.key, required this.apps});

  final Future<List<SoundApp>> Function() apps;

  @override
  State<SoundStreamDialog> createState() => _SoundStreamDialogState();
}

class _SoundStreamDialogState extends State<SoundStreamDialog> {
  List<SoundApp> _apps = const [];
  SoundApp? _app;
  bool _everything = false;
  final _title = TextEditingController();
  Timer? _next;

  @override
  void initState() {
    super.initState();
    unawaited(_list());
  }

  @override
  void dispose() {
    _next?.cancel();
    _title.dispose();
    super.dispose();
  }

  Future<void> _list() async {
    try {
      final apps = await widget.apps();
      if (!mounted) return;
      // The chosen one stays through the pause between two songs.
      final chosen = _app;
      setState(
        () => _apps = [
          ...apps,
          if (chosen != null && !apps.any((a) => a.id == chosen.id)) chosen,
        ],
      );
    } on Exception catch (e) {
      debugPrint('cannot list what plays: $e');
    }
    if (mounted) _next = Timer(const Duration(seconds: 2), _list);
  }

  /// As the server takes it, for a program may call itself anything.
  String? _titleOf(String name) {
    final clean = name.replaceAll(RegExp(r'[\x00-\x1f\x7f-\x9f]'), ' ').trim();
    return clean.isEmpty
        ? null
        : String.fromCharCodes(clean.runes.take(SoundStream.titleMaxChars));
  }

  Future<void> _start() async => Navigator.pop<SoundChoice>(context, (
    app: _app?.id,
    title: _titleOf(_title.text) ?? _titleOf(_app?.name ?? ''),
  ));

  void _choose(SoundApp? app) => setState(() {
    _app = app;
    _everything = app == null;
  });

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return SettingsSheet(
      title: texts.soundTitle,
      action: texts.soundStart,
      onAction: _app != null || _everything ? _start : null,
      children: [
        SettingsGroup(
          header: Platform.isMacOS
              ? texts.soundOpenPrograms
              : texts.soundPrograms,
          footer: _apps.isEmpty ? texts.soundNothing : null,
          children: [
            for (final app in _apps)
              CheckRow(
                label: app.name,
                selected: app.id == _app?.id,
                onTap: () => _choose(app),
              ),
            CheckRow(
              label: texts.soundEverything,
              selected: _everything,
              onTap: () => _choose(null),
            ),
          ],
        ),
        SettingsGroup(
          footer: Platform.isMacOS
              ? '${texts.soundHint}\n${texts.soundHintMac}'
              : texts.soundHint,
          children: [
            TextFieldRow(
              label: texts.soundName,
              controller: _title,
              hint: _app?.name ?? texts.soundOptional,
              maxLength: SoundStream.titleMaxChars,
            ),
          ],
        ),
      ],
    );
  }
}
