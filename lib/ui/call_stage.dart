// The middle of the window while in a channel: who's there, their cameras
// and screens, and the call controls.

import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:livekit_client/livekit_client.dart' as lk;
import 'package:wiseless_icons/wiseless_icons.dart';

import '../data/app_window.dart';
import '../data/game_table.dart';
import '../data/gateway.dart';
import '../data/picture_in_picture.dart';
import '../data/preferences.dart';
import '../data/protocol.dart';
import '../data/shortcuts.dart';
import '../data/speakers.dart';
import '../data/voice.dart';
import '../l10n/app_localizations.dart';
import '../theme.dart';
import 'common.dart';
import 'connection_status.dart';
import 'games/game_stage.dart';
import 'games/look.dart';
import 'games/pins.dart';
import 'grid.dart';
import 'menus.dart';
import 'screen_share_dialog.dart';
import 'settings_sheet.dart';

/// Opens the menu of someone in the call, as the channel list does.
typedef PersonMenu = void Function(
  BuildContext context,
  Offset at,
  ChannelView view,
  Participant person,
);

const _gap = 8.0;
const _stagePadding = 16.0;

class CallArea extends StatefulWidget {
  const CallArea({
    super.key,
    required this.gateway,
    required this.voice,
    required this.pip,
    required this.table,
    required this.onPerson,
    this.showName = true,
    this.actions = const [],
  });

  final Gateway gateway;
  final Voice voice;
  final PictureInPicture pip;
  final GameTable table;
  final PersonMenu onPerson;

  /// Buttons at the end of the call's title row.
  final List<Widget> actions;

  /// Off on phones, where the row above the stage names the channel.
  final bool showName;

  @override
  State<CallArea> createState() => _CallAreaState();
}

class _CallAreaState extends State<CallArea> {
  /// The tile zoomed in to fill the stage, by track sid.
  String? _focused;

  Voice get _voice => widget.voice;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final texts = AppLocalizations.of(context);
    final id = _voice.channel;
    final view = id == null ? null : widget.gateway.channel(id);
    if (view == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            WiselessIcon(
              WiselessIcons.headphones,
              size: 40,
              color: palette.accent,
            ),
            const SizedBox(height: 12),
            Text(
              texts.workspaceWelcomeTitle,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: palette.text,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              texts.workspaceWelcomeHint,
              style: TextStyle(color: palette.muted),
            ),
          ],
        ),
      );
    }
    final status = switch (_voice.state) {
      VoiceState.joining => texts.callJoining,
      VoiceState.waitingForKey => texts.callWaitingForKey,
      _ => texts.callEncrypted,
    };
    if (_focused != null && !_voice.tiles.any((t) => t.id == _focused)) {
      _focused = null;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
          child: Row(
            children: [
              if (widget.showName) ...[
                if (view.channel.icon != null) ...[
                  PlaceIcon(
                    icon: view.channel.icon,
                    gateway: widget.gateway,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                ],
                Text(
                  view.channel.name,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: palette.text,
                  ),
                ),
                const SizedBox(width: 10),
              ],
              WiselessIcon(
                WiselessIcons.lockKeyhole,
                size: 13,
                color: palette.muted,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        status,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: palette.muted),
                      ),
                    ),
                    if (_voice.state == VoiceState.connected &&
                        _voice.gateway.sessionId != null) ...[
                      const SizedBox(width: 6),
                      ConnectionStatus(
                        quality: _voice.qualities.of(_voice.gateway.sessionId!),
                        link: _voice.link,
                        preferences: _voice.preferences,
                      ),
                    ],
                  ],
                ),
              ),
              ...widget.actions,
            ],
          ),
        ),
        for (final p in view.participants)
          if (p.sound != null)
            SoundStrip(key: ValueKey(p.session), voice: _voice, person: p),
        Expanded(
          child: GameStage(
            table: widget.table,
            video: _voice.tiles.isNotEmpty,
            enlarged: _focused != null,
            people: (seating) => _voice.tiles.isEmpty
                ? _People(
                    seating: seating,
                    view: view,
                    voice: _voice,
                    table: widget.table,
                    onPerson: widget.onPerson,
                  )
                : _VideoGrid(
                    view: view,
                    voice: _voice,
                    table: widget.table,
                    onPerson: widget.onPerson,
                    focused: _focused,
                    onTap: (tile) => setState(
                      () => _focused = _focused == tile.id ? null : tile.id,
                    ),
                    onFullScreen: (tile) =>
                        FullScreenVideo.open(context, _voice, tile),
                    onFloat: isDesktop ? widget.pip.float : null,
                  ),
            controls: CallControls(gateway: widget.gateway, voice: _voice),
          ),
        ),
      ],
    );
  }
}

/// Someone's sound stream: what plays, who streams it, and how loud it is for
/// me, or for my own stream its end.
class SoundStrip extends StatelessWidget {
  const SoundStrip({super.key, required this.voice, required this.person});

  final Voice voice;
  final Participant person;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final texts = AppLocalizations.of(context);
    final preferences = voice.preferences;
    final key = personKey(person);
    final mine = person.session == voice.gateway.sessionId;
    final apart = !mine && voice.streamsApart(person.session);
    final volume = apart ? preferences.streamVolumeOf(person) : 1.0;
    final who = mine
        ? texts.soundYours
        : texts.soundStreams(
            voice.gateway.nameOf(person.account, person.displayName),
          );
    final title = person.sound?.title;
    return Center(
      heightFactor: 1,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 480, minHeight: 48),
        margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
        padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
        decoration: BoxDecoration(
          color: palette.fill,
          borderRadius: BorderRadius.circular(28),
        ),
        child: Row(
          children: [
            WiselessIcon(
              WiselessIcons.appWindowAudio,
              size: 20,
              color: volume == 0 ? palette.tertiary : palette.accentText,
              semanticLabel: texts.soundStrip,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (title != null)
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: palette.text,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  Text(
                    who,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: title == null
                        ? TextStyle(color: palette.text)
                        : TextStyle(color: palette.muted, fontSize: 12),
                  ),
                ],
              ),
            ),
            if (mine)
              TextButton(
                onPressed: voice.stopSound,
                child: Text(texts.soundEnd, semanticsLabel: texts.soundStop),
              )
            else if (apart) ...[
              IconButton(
                tooltip: volume == 0 ? texts.soundUnmute : texts.soundMute,
                icon: WiselessIcon(
                  volume == 0 ? WiselessIcons.volumeX : WiselessIcons.volume2,
                  color: palette.muted,
                ),
                onPressed: () {
                  if (volume > 0) {
                    preferences.silencedStreams.add(key);
                  } else {
                    preferences.silencedStreams.remove(key);
                    if (preferences.streamVolumes[key] == 0) {
                      preferences.streamVolumes.remove(key);
                    }
                  }
                  preferences.changed();
                },
              ),
              SizedBox(
                width: 112,
                child: Slider(
                  value: volume,
                  semanticFormatterCallback: (value) =>
                      '${texts.soundVolume}: ${(value * 100).round()}%',
                  onChanged: (value) {
                    preferences.silencedStreams.remove(key);
                    preferences.streamVolumes[key] = value;
                    preferences.changed(sliding: true);
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Mute, away, hand, camera, screen and leave, under the stage.
class CallControls extends StatelessWidget {
  const CallControls({super.key, required this.gateway, required this.voice});

  final Gateway gateway;
  final Voice voice;

  Future<void> _toggleScreen(BuildContext context) async {
    if (voice.screen) return voice.stopScreen();
    final choice = await showSettingsSheet<ScreenShareChoice>(
      context,
      short: true,
      builder: (context) => ScreenShareDialog(
        preferences: voice.preferences,
        sound: !voice.streamingSound,
      ),
    );
    if (choice == null || !context.mounted) return;
    if (!systemPicksScreen) {
      return voice.startScreen(
        source: choice.source,
        quality: choice.quality,
        sound: choice.sound,
      );
    }
    final done = await voice.startPortalScreen(
      quality: choice.quality,
      sound: choice.sound,
    );
    if (done || !context.mounted) return;
    final source = await askSystemForScreen(context);
    if (source != null) {
      await voice.startScreen(
        source: source,
        quality: choice.quality,
        sound: choice.sound,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final texts = AppLocalizations.of(context);
    final id = voice.channel;
    final view = id == null ? null : gateway.channel(id);
    final connected = voice.state == VoiceState.connected;
    final canStream = connected && (view?.can('VIDEO') ?? false);
    // iOS needs a broadcast extension to share its screen; not yet.
    final canShareScreen = canStream && !Platform.isIOS;
    final all =
        3 +
        (voice.hands ? 1 : 0) +
        (canStream ? 1 : 0) +
        (canShareScreen ? 1 : 0);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        const least = 44.0;
        // Beside a game on a phone that lies on its side: two rows.
        final folded = width < all * (least + 8) - 8;
        final count = folded ? (all / 2).ceil() : all;
        // Five buttons on a 360 pt phone: the gaps give way, the 56 pt
        // buttons don't. Six are a little smaller there.
        final size = folded
            ? least
            : ((width - 8 * count) / count).clamp(least, _RoundButton.fullSize);
        final gap = ((width - 32 - count * size) / (count - 1)).clamp(
          8.0,
          16.0,
        );
        return Padding(
          padding: folded
              ? const EdgeInsets.only(top: 6, bottom: 10)
              : const EdgeInsets.only(top: 12, bottom: 20),
          child: Center(
            heightFactor: 1,
            // The same wrap in one row and in two: a finger on the microphone
            // stays on it when the phone turns.
            child: SizedBox(
              width: count * size + (count - 1) * gap + 1,
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: gap,
                runSpacing: 8,
                children: [
                  _MicrophoneButton(voice: voice, size: size),
                  _RoundButton(
                    size: size,
                    icon: WiselessIcons.headphoneOff,
                    label: texts.awayTitle,
                    semanticLabel: texts.awayDescription,
                    toggled: voice.away,
                    background: voice.away
                        ? palette.error.withValues(alpha: 0.12)
                        : palette.fill,
                    foreground: voice.away ? palette.error : palette.text,
                    onPressed: connected ? voice.toggleAway : null,
                  ),
                  if (voice.hands)
                    _RoundButton(
                      size: size,
                      icon: WiselessIcons.hand,
                      label: voice.handRaised
                          ? texts.handLower
                          : texts.handRaise,
                      semanticLabel: texts.handRaise,
                      toggled: voice.handRaised,
                      background: voice.handRaised
                          ? palette.text
                          : palette.fill,
                      foreground: voice.handRaised ? palette.bg : palette.text,
                      onPressed: connected ? voice.toggleHand : null,
                    ),
                  if (canStream)
                    _RoundButton(
                      size: size,
                      icon: voice.camera
                          ? WiselessIcons.video
                          : WiselessIcons.videoOff,
                      label: voice.camera
                          ? texts.callCameraOff
                          : texts.callCameraOn,
                      background: voice.camera ? palette.text : palette.fill,
                      foreground: voice.camera ? palette.bg : palette.text,
                      onPressed: voice.toggleCamera,
                    ),
                  if (canShareScreen)
                    _RoundButton(
                      size: size,
                      icon: voice.screen
                          ? WiselessIcons.monitorX
                          : WiselessIcons.monitorUp,
                      label: voice.screen
                          ? texts.callStopSharing
                          : texts.callShareScreen,
                      background: voice.screen ? palette.text : palette.fill,
                      foreground: voice.screen ? palette.bg : palette.text,
                      onPressed: () => _toggleScreen(context),
                    ),
                  _RoundButton(
                    size: size,
                    icon: WiselessIcons.phoneOff,
                    label: texts.callLeave,
                    background: palette.error,
                    foreground: palette.onError,
                    onPressed: voice.leave,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Mutes and unmutes. With Push to Talk a finger held on it talks, and a tap
/// still mutes.
class _MicrophoneButton extends StatefulWidget {
  const _MicrophoneButton({required this.voice, required this.size});

  final Voice voice;
  final double size;

  @override
  State<_MicrophoneButton> createState() => _MicrophoneButtonState();
}

class _MicrophoneButtonState extends State<_MicrophoneButton> {
  static const _tap = Duration(milliseconds: 300);

  /// The finger that talks, and since when.
  (int, Duration)? _finger;

  /// A long hold has just ended: the tap that comes with it is none.
  bool _talked = false;

  Voice get _voice => widget.voice;
  KeyCombo? get _key =>
      hasShortcuts ? _voice.preferences.shortcut(CallAction.talk) : null;
  bool get _pushToTalk =>
      _voice.preferences.pushToTalk &&
      !_voice.muted &&
      !_voice.hushed &&
      _voice.canSpeak;

  @override
  void dispose() {
    if (_finger != null) {
      // Not while the widgets that listen to the call are being taken down.
      final voice = _voice;
      scheduleMicrotask(() => voice.talk(false, atOnce: true));
    }
    super.dispose();
  }

  void _down(PointerDownEvent event) {
    if (_finger != null || !_pushToTalk) return;
    // A mouse has the key to talk with, unless there is none.
    if (event.kind == PointerDeviceKind.mouse && _key != null) return;
    _finger = (event.pointer, event.timeStamp);
    _voice.talk(true);
  }

  void _up(PointerEvent event) {
    final (pointer, since) = _finger ?? (null, Duration.zero);
    if (event.pointer != pointer) return;
    _finger = null;
    _talked = event.timeStamp - since >= _tap;
    _voice.talk(false, atOnce: !_talked);
    Timer.run(() => _talked = false);
  }

  void _press() {
    if (!_talked) unawaited(_voice.toggleMute());
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final texts = AppLocalizations.of(context);
    final canSpeak = _voice.canSpeak;
    final silent = _voice.muted || _voice.hushed || !canSpeak;
    final talking = _pushToTalk && _voice.talking;
    final hold = switch (_key) {
      null => texts.talkHoldHere,
      final key => texts.talkHold(key.label),
    };
    return Listener(
      onPointerDown: _down,
      onPointerUp: _up,
      onPointerCancel: _up,
      child: _RoundButton(
        size: widget.size,
        icon: silent ? WiselessIcons.micOff : WiselessIcons.mic,
        label: !canSpeak
            ? texts.voiceListenOnly
            : _voice.hushed
            ? texts.gamesHushed
            : silent
            ? texts.callUnmute
            : !_pushToTalk
            ? texts.callMute
            : talking
            ? texts.talkTalking
            : hold,
        semanticLabel: _pushToTalk && !_voice.hushed ? hold : null,
        background: silent
            ? palette.error.withValues(alpha: 0.12)
            : talking
            ? palette.speaking
            : palette.fill,
        foreground: silent
            ? palette.error
            : talking
            ? palette.onAccent
            : _pushToTalk
            ? palette.muted
            : palette.text,
        onPressed:
            _voice.state == VoiceState.connected && canSpeak && !_voice.hushed
            ? _press
            : null,
      ),
    );
  }
}

/// Everyone in the call as avatars, while nobody shows video.
class _People extends StatelessWidget {
  const _People({
    required this.seating,
    required this.view,
    required this.voice,
    required this.table,
    required this.onPerson,
  });

  final Seating seating;
  final ChannelView view;
  final Voice voice;
  final GameTable table;
  final PersonMenu onPerson;

  @override
  Widget build(BuildContext context) {
    // Around the table they are smaller, and scroll where they don't fit.
    final playing = seating != Seating.open;
    final row = seating == Seating.row;
    final size = switch (seating) {
      Seating.open => 84.0,
      Seating.behind => view.participants.length > 6 ? 56.0 : 68.0,
      Seating.beside => 44.0,
      Seating.row => 36.0,
    };
    final people = handsFirst(view.participants);
    bool ringed(Participant p) =>
        playing &&
        pinOf(context, table, p.session, PinPlace.avatar)?.ring != null;
    final seats = [
      for (final p in people)
        MenuArea(
          key: ValueKey(p.session),
          focusable: true,
          onMenu: (at) => onPerson(context, at, view, p),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SeatPin(
                table: table,
                session: p.session,
                place: PinPlace.avatar,
                small: row,
                child: ExcludeSemantics(
                  child: Avatar(
                    name: voice.gateway.nameOf(p.account, p.displayName),
                    size: size,
                    image: voice.gateway.avatar(p.account, p.avatar),
                    speaking: voice.speakers.of(p.session),
                    dimmed: voice.isAway(p),
                  ),
                ),
              ),
              SizedBox(height: playing ? 5 : 8),
              // Whose name matters now; the table has them all.
              if (!row || ringed(p))
                _name(context, p, shown: true)
              else
                ValueListenableBuilder(
                  valueListenable: voice.speakers.of(p.session),
                  builder: (context, speaks, _) =>
                      _name(context, p, shown: speaks),
                ),
            ],
          ),
        ),
    ];
    if (row) {
      final turn = people.indexWhere(ringed);
      return _SeatRow(
        speakers: voice.speakers,
        watched: () => turn >= 0
            ? turn
            : people.indexWhere((p) => voice.speakers.now.contains(p.session)),
        children: seats,
      );
    }
    final wrap = Center(
      heightFactor: playing ? 1 : null,
      child: Wrap(
        spacing: playing ? 8 : 28,
        runSpacing: playing ? 10 : 24,
        alignment: WrapAlignment.center,
        children: seats,
      ),
    );
    return playing
        ? SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
            child: wrap,
          )
        : wrap;
  }

  Widget _name(BuildContext context, Participant p, {required bool shown}) {
    final palette = context.palette;
    final name = voice.gateway.nameOf(p.account, p.displayName);
    final row = seating == Seating.row;
    final icon = row ? 12.0 : 14.0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (p.handRaisedAt != null) ...[
          WiselessIcon(
            WiselessIcons.hand,
            size: icon,
            color: palette.accent,
            semanticLabel: AppLocalizations.of(context).handRaised,
          ),
          if (shown) const SizedBox(width: 4),
        ],
        if (voice.isAway(p)) ...[
          WiselessIcon(
            WiselessIcons.headphoneOff,
            size: icon,
            color: palette.tertiary,
          ),
          if (shown) const SizedBox(width: 4),
        ] else if (p.serverMuted || voice.micOff.contains(p.session)) ...[
          WiselessIcon(
            WiselessIcons.micOff,
            size: icon,
            color: palette.tertiary,
          ),
          if (shown) const SizedBox(width: 4),
        ],
        Flexible(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: switch (seating) {
                Seating.open => double.infinity,
                Seating.behind => 84,
                Seating.beside || Seating.row => 60,
              },
            ),
            child: Text(
              // Keeps its line, so that nobody moves when a name shows.
              shown ? name : '',
              semanticsLabel: name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: switch (seating) {
                  Seating.open => null,
                  Seating.behind || Seating.beside => 13,
                  Seating.row => 11,
                },
                color: palette.text,
              ),
            ),
          ),
        ),
        if (p.session != voice.gateway.sessionId)
          QualityMark(quality: voice.qualities.of(p.session)),
      ],
    );
  }
}

/// Everybody in one row, in the middle while it fits. Whoever is watched, by
/// their place in it, comes into sight.
class _SeatRow extends StatefulWidget {
  const _SeatRow({
    required this.speakers,
    required this.watched,
    required this.children,
  });

  final Speakers speakers;

  /// Below zero for nobody.
  final int Function() watched;
  final List<Widget> children;

  @override
  State<_SeatRow> createState() => _SeatRowState();
}

class _SeatRowState extends State<_SeatRow> {
  static const _seat = 56.0;
  static const _side = 12.0;

  final _scroll = ScrollController();
  int _watched = -1;

  @override
  void initState() {
    super.initState();
    widget.speakers.addListener(_follow);
    _follow();
  }

  @override
  void didUpdateWidget(_SeatRow old) {
    super.didUpdateWidget(old);
    if (old.speakers != widget.speakers) {
      old.speakers.removeListener(_follow);
      widget.speakers.addListener(_follow);
    }
    _follow();
  }

  @override
  void dispose() {
    widget.speakers.removeListener(_follow);
    _scroll.dispose();
    super.dispose();
  }

  void _follow() {
    final watched = widget.watched();
    if (watched == _watched) return;
    _watched = watched;
    if (watched >= 0) _show();
  }

  void _show() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _watched < 0) return;
      final position = _scroll.position;
      final double left = _watched * _seat;
      final right = left + _seat + 2 * _side;
      final to = clampDouble(
        clampDouble(
          position.pixels,
          math.min(right - position.viewportDimension, left),
          left,
        ),
        0,
        position.maxScrollExtent,
      );
      if (to == position.pixels) return;
      if (holdsStill(context)) {
        position.jumpTo(to);
      } else {
        unawaited(
          position.animateTo(
            to,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => ScrollConfiguration(
      // A mouse without a second wheel has to reach the last one too.
      behavior: ScrollConfiguration.of(context).copyWith(
        scrollbars: false,
        dragDevices: PointerDeviceKind.values.toSet(),
      ),
      child: SingleChildScrollView(
        controller: _scroll,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(_side, 10, _side, 4),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: math.max(0, constraints.maxWidth - 2 * _side),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final seat in widget.children)
                SizedBox(key: seat.key, width: _seat, child: seat),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Cameras and screens in equal tiles, as large as the stage allows. People
/// without a camera get a tile with their avatar, unless one video is
/// zoomed in. Where the tiles would be too small to tell faces, the rest wait
/// on other pages, and LiveKit does not receive their videos.
class _VideoGrid extends StatefulWidget {
  const _VideoGrid({
    required this.view,
    required this.voice,
    required this.table,
    required this.onPerson,
    required this.focused,
    required this.onTap,
    required this.onFullScreen,
    required this.onFloat,
  });

  final ChannelView view;
  final Voice voice;
  final GameTable table;
  final PersonMenu onPerson;
  final String? focused;
  final void Function(VideoTile) onTap;
  final void Function(VideoTile) onFullScreen;

  /// Puts someone's screen into the small window, where there is one to ask
  /// for.
  final void Function(VideoTile)? onFloat;

  @override
  State<_VideoGrid> createState() => _VideoGridState();
}

class _VideoGridState extends State<_VideoGrid> {
  static const _barHeight = 44.0;

  final _order = StageOrder();

  /// Tiles on a page; `null` while all of them are in sight.
  int? _onPage;
  int _page = 0;

  @override
  void initState() {
    super.initState();
    widget.voice.speakers.addListener(_spoken);
  }

  @override
  void didUpdateWidget(_VideoGrid old) {
    super.didUpdateWidget(old);
    if (old.voice != widget.voice) {
      old.voice.speakers.removeListener(_spoken);
      widget.voice.speakers.addListener(_spoken);
    }
  }

  @override
  void dispose() {
    widget.voice.speakers.removeListener(_spoken);
    super.dispose();
  }

  void _spoken() {
    final onPage = _onPage;
    if (onPage == null) return;
    if (_order.hear(widget.voice.speakers.now, onPage)) setState(() {});
  }

  void _tileMenu(BuildContext context, Offset at, VideoTile tile) {
    for (final p in widget.view.participants) {
      if (p.session == tile.session) {
        return widget.onPerson(context, at, widget.view, p);
      }
    }
  }

  /// The game sticks to people, not to what they show.
  Widget _tilePin(VideoTile tile, Widget child) =>
      tile.screen ? child : _pinned(tile.session, child);

  Widget _pinned(String session, Widget child) => SeatPin(
    table: widget.table,
    session: session,
    place: PinPlace.tile,
    child: child,
  );

  /// What the order of the pages goes by: people keep their place when they
  /// turn the camera on or off.
  static String _id(VideoTile tile) =>
      tile.screen ? 'screen:${tile.id}' : tile.session;

  Widget _video(BuildContext context, VideoTile tile, Size size) {
    final _VideoGrid(:view, :voice, :focused, :onFloat) = widget;
    return SizedBox.fromSize(
      key: ValueKey(tile.id),
      size: size,
      child: MenuArea(
        focusable: true,
        onMenu: (at) => _tileMenu(context, at, tile),
        child: _tilePin(
          tile,
          _VideoTileView(
            tile: tile,
            name: voice.nameOf(tile),
            // No room for them and for the game: a tap makes the picture
            // large, and they are there.
            tools:
                widget.table.game == null ||
                size.width >= 200 ||
                tile.id == focused,
            away: view.participants.any(
              (p) => p.session == tile.session && voice.isAway(p),
            ),
            hand: view.participants.any(
              (p) => p.session == tile.session && p.handRaisedAt != null,
            ),
            quality: tile.local ? null : voice.qualities.of(tile.session),
            focused: tile.id == focused,
            drawn: !(tile.local && voice.outOfSight),
            onTap: () => widget.onTap(tile),
            onFullScreen: () => widget.onFullScreen(tile),
            onFloat: tile.screen && !tile.local && onFloat != null
                ? () => onFloat(tile)
                : null,
          ),
        ),
      ),
    );
  }

  Widget _person(BuildContext context, Participant p, Size size) {
    final _VideoGrid(:view, :voice) = widget;
    return SizedBox.fromSize(
      key: ValueKey('person:${p.session}'),
      size: size,
      child: MenuArea(
        focusable: true,
        onMenu: (at) => widget.onPerson(context, at, view, p),
        child: _pinned(
          p.session,
          _PersonTile(
            participant: p,
            name: voice.gateway.nameOf(p.account, p.displayName),
            quality: p.session == voice.gateway.sessionId
                ? null
                : voice.qualities.of(p.session),
            image: voice.gateway.avatar(p.account, p.avatar),
            speaking: voice.speakers.of(p.session),
            away: voice.isAway(p),
            size: size,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final _VideoGrid(:view, :voice, :focused) = widget;
    final tiles = focused == null
        ? voice.tiles
        : [
            for (final t in voice.tiles)
              if (t.id == focused) t,
          ];
    final cameraless = focused != null
        ? const <Participant>[]
        : [
            for (final p in handsFirst(view.participants))
              if (!tiles.any((t) => t.session == p.session && !t.screen)) p,
          ];
    final shown = <String, Widget Function(Size)>{
      for (final tile in tiles)
        _id(tile): (size) => _video(context, tile, size),
      for (final p in cameraless)
        p.session: (size) => _person(context, p, size),
    };
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth - _stagePadding * 2;
        var height = constraints.maxHeight - _stagePadding * 2;
        // Narrower, and there is no telling whose face it is. A small stage
        // still has a handful of people on a page.
        final least = width < 600 || height < 500 ? 160.0 : 280.0;
        int fit() =>
            math.max(6, tilesThatFit(width, height, least: least, gap: _gap));
        var ids = shown.keys.toList();
        var count = ids.length;
        var pages = 1;
        // A game needs everybody in sight.
        if (widget.table.game == null && count > fit()) {
          height -= _barHeight;
          final onPage = fit();
          ids = _order.arrange(ids, {
            for (final tile in tiles)
              if (tile.screen) _id(tile),
            for (final p in view.participants)
              if (p.handRaisedAt != null) p.session,
            ...voice.speakers.now.where(shown.containsKey),
          }, onPage);
          pages = (count / onPage).ceil();
          _page = _page.clamp(0, pages - 1);
          ids = ids.skip(_page * onPage).take(onPage).toList();
          // The last page has tiles of the same size as the others.
          count = onPage;
          _onPage = onPage;
        } else {
          _onPage = null;
          if (focused == null) _page = 0;
        }
        final grid = bestGrid(count, width, height, gap: _gap);
        final size = Size(grid.tileWidth, grid.tileWidth * 9 / 16);
        return Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(_stagePadding),
                child: Center(
                  child: Wrap(
                    spacing: _gap,
                    runSpacing: _gap,
                    alignment: WrapAlignment.center,
                    children: [for (final id in ids) shown[id]!(size)],
                  ),
                ),
              ),
            ),
            if (pages > 1)
              SizedBox(
                height: _barHeight,
                child: _Pages(
                  page: _page,
                  pages: pages,
                  onTurn: (page) => setState(() => _page = page),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Turns the pages of a crowded stage.
class _Pages extends StatelessWidget {
  const _Pages({required this.page, required this.pages, required this.onTurn});

  final int page;
  final int pages;
  final ValueChanged<int> onTurn;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          tooltip: texts.videoPagePrevious,
          icon: const WiselessIcon(WiselessIcons.chevronLeft),
          onPressed: page > 0 ? () => onTurn(page - 1) : null,
        ),
        Semantics(
          liveRegion: true,
          child: Text(
            texts.videoPage(page + 1, pages),
            style: TextStyle(fontSize: 13, color: context.palette.muted),
          ),
        ),
        IconButton(
          tooltip: texts.videoPageNext,
          icon: const WiselessIcon(WiselessIcons.chevronRight),
          onPressed: page < pages - 1 ? () => onTurn(page + 1) : null,
        ),
      ],
    );
  }
}

class _VideoTileView extends StatelessWidget {
  const _VideoTileView({
    required this.tile,
    required this.name,
    required this.away,
    required this.hand,
    required this.quality,
    required this.focused,
    required this.drawn,
    required this.tools,
    required this.onTap,
    required this.onFullScreen,
    required this.onFloat,
  });

  final VideoTile tile;
  final String name;

  /// Its buttons show.
  final bool tools;
  final bool away;
  final bool hand;

  /// Someone else's connection, for bars when it's poor.
  final ValueListenable<lk.ConnectionQuality>? quality;
  final bool focused;

  /// Somebody may see it.
  final bool drawn;
  final VoidCallback onTap;
  final VoidCallback onFullScreen;
  final VoidCallback? onFloat;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    // Video repaints on its own every frame; keep that from the rest.
    return RepaintBoundary(
      child: MouseRegion(
        cursor: focused
            ? SystemMouseCursors.zoomOut
            : SystemMouseCursors.zoomIn,
        child: GestureDetector(
          onTap: onTap,
          onDoubleTap: onFullScreen,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: ColoredBox(
              color: Colors.black,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _Video(
                    tile: tile,
                    name: name,
                    away: away,
                    hand: hand,
                    quality: quality,
                    drawn: drawn,
                    // Every frame of it is as large as the monitor, and drawn
                    // by the computer that encodes it: only when asked for.
                    card: tile.local && tile.screen && !focused,
                  ),
                  if (tools)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Row(
                        spacing: 6,
                        children: [
                          if (onFloat case final onFloat?)
                            _VideoButton(
                              icon: WiselessIcons.pictureInPicture2,
                              label: texts.videoFloat,
                              onPressed: onFloat,
                            ),
                          _VideoButton(
                            icon: WiselessIcons.maximize,
                            label: texts.videoFullScreen,
                            onPressed: onFullScreen,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A camera or a screen with its name on it, filling what it's given.
class _Video extends StatelessWidget {
  const _Video({
    super.key,
    required this.tile,
    required this.name,
    this.away = false,
    this.hand = false,
    this.quality,
    this.drawn = true,
    this.card = false,
  });

  final VideoTile tile;

  /// Of the person, unless it is me.
  final String name;
  final bool away;
  final bool hand;
  final ValueListenable<lk.ConnectionQuality>? quality;
  final bool drawn;

  /// Words instead of the picture.
  final bool card;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    // Our own tiles read You, in the interface's language.
    final name = tile.local ? texts.videoYou : this.name;
    return Stack(
      fit: StackFit.expand,
      children: [
        // Behind a full-screen video or the small window tickers are off, and
        // nobody sees this. LiveKit takes any view in the tree for a visible
        // one and would go on receiving it.
        if (card)
          Center(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 8,
                children: [
                  const Flexible(
                    child: WiselessIcon(
                      WiselessIcons.monitorUp,
                      size: 28,
                      color: Colors.white70,
                    ),
                  ),
                  Flexible(
                    child: Text(
                      texts.videoSharing,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),
          )
        else if (drawn && TickerMode.valuesOf(context).enabled)
          lk.VideoTrackRenderer(
            tile.track,
            fit: lk.VideoViewFit.contain,
            mirrorMode: tile.local && !tile.screen
                ? lk.VideoViewMirrorMode.mirror
                : lk.VideoViewMirrorMode.off,
          ),
        Positioned(
          left: 8,
          right: 0,
          bottom: 6,
          child: _Label(
            tile.screen ? texts.videoScreen(name) : name,
            away: away,
            hand: hand,
            quality: quality,
          ),
        ),
      ],
    );
  }
}

/// A small dark button over a video, readable on any picture.
class _VideoButton extends StatelessWidget {
  const _VideoButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final WiselessIconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: label,
    child: Material(
      color: Colors.black.withValues(alpha: 0.55),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        focusColor: Colors.white38,
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: WiselessIcon(
            icon,
            size: 20,
            color: Colors.white,
            semanticLabel: label,
          ),
        ),
      ),
    ),
  );
}

/// One video over the whole screen (WLK-63): the window goes full screen
/// on the desktop, a phone hides its bars and turns a screen share
/// sideways. Esc, a double click or the button come back; so does the
/// video going away. The tiles left behind aren't drawn meanwhile, and
/// LiveKit stops receiving what nobody sees (adaptive stream).
class FullScreenVideo extends StatefulWidget {
  const FullScreenVideo({super.key, required this.voice, required this.tile});

  final Voice voice;
  final VideoTile tile;

  static Future<void> open(BuildContext context, Voice voice, VideoTile tile) =>
      Navigator.of(context, rootNavigator: true).push(
        PageRouteBuilder<void>(
          pageBuilder: (_, _, _) => FullScreenVideo(voice: voice, tile: tile),
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
        ),
      );

  @override
  State<FullScreenVideo> createState() => _FullScreenVideoState();
}

class _FullScreenVideoState extends State<FullScreenVideo> {
  bool _closed = false;

  @override
  void initState() {
    super.initState();
    widget.voice.addListener(_changed);
    unawaited(setFullScreen(true, landscape: widget.tile.screen));
  }

  @override
  void dispose() {
    widget.voice.removeListener(_changed);
    unawaited(setFullScreen(false));
    super.dispose();
  }

  void _changed() {
    if (!widget.voice.tiles.any((t) => t.id == widget.tile.id)) {
      _close();
    } else if (_drawn != _drawnNow) {
      setState(() => _drawn = _drawnNow);
    }
  }

  late bool _drawn = _drawnNow;
  bool get _drawnNow => !(widget.tile.local && widget.voice.outOfSight);

  void _close() {
    if (_closed) return;
    _closed = true;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final tile = widget.tile;
    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): _close},
      child: Focus(
        autofocus: true,
        child: GestureDetector(
          onDoubleTap: _close,
          child: ColoredBox(
            color: Colors.black,
            child: SafeArea(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _Video(
                    tile: tile,
                    name: widget.voice.nameOf(tile),
                    quality: tile.local
                        ? null
                        : widget.voice.qualities.of(tile.session),
                    drawn: _drawn,
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: _VideoButton(
                      icon: WiselessIcons.minimize,
                      label: texts.videoExitFullScreen,
                      onPressed: _close,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The whole app, or in the small window over other apps only the screen
/// share it shows (Android WLK-63, desktop WLK-65). The app stays underneath,
/// kept at the size it had but not drawn.
class PictureInPictureFrame extends StatefulWidget {
  const PictureInPictureFrame({
    super.key,
    required this.pip,
    required this.child,
  });

  final PictureInPicture? pip;
  final Widget child;

  @override
  State<PictureInPictureFrame> createState() => _PictureInPictureFrameState();
}

class _PictureInPictureFrameState extends State<PictureInPictureFrame> {
  Size? _size;

  @override
  Widget build(BuildContext context) {
    final pip = widget.pip;
    return LayoutBuilder(
      builder: (context, constraints) => ListenableBuilder(
        listenable: Listenable.merge([pip]),
        builder: (context, child) {
          final active = pip != null && pip.active;
          final tile = active ? pip.tile : null;
          // On the desktop the window grows back before the app is drawn.
          final small = tile != null || (isDesktop && active);
          if (!small) _size = constraints.biggest;
          final size = small ? _size : null;
          return Stack(
            fit: StackFit.expand,
            children: [
              TickerMode(
                enabled: !small,
                child: Offstage(
                  offstage: small,
                  child: OverflowBox(
                    alignment: Alignment.topLeft,
                    minWidth: size?.width,
                    maxWidth: size?.width,
                    minHeight: size?.height,
                    maxHeight: size?.height,
                    child: child,
                  ),
                ),
              ),
              if (small)
                // Above the navigator there is neither a text style nor, for
                // tooltips, an overlay.
                Material(
                  color: Colors.black,
                  child: tile == null
                      ? null
                      : isDesktop
                      ? Overlay.wrap(
                          child: _FloatingVideo(pip: pip!, tile: tile),
                        )
                      : _Video(
                          key: ValueKey(tile.id),
                          tile: tile,
                          name: pip!.nameOf(tile),
                        ),
                ),
            ],
          );
        },
        child: widget.child,
      ),
    );
  }
}

/// The desktop's small window: the share, and the way back by the button, a
/// double click or Esc.
class _FloatingVideo extends StatefulWidget {
  const _FloatingVideo({required this.pip, required this.tile});

  final PictureInPicture pip;
  final VideoTile tile;

  @override
  State<_FloatingVideo> createState() => _FloatingVideoState();
}

class _FloatingVideoState extends State<_FloatingVideo> {
  bool _hint = isWayland;
  Timer? _hintTimer;

  @override
  void initState() {
    super.initState();
    // Not into a chat nobody sees.
    FocusManager.instance.primaryFocus?.unfocus();
    HardwareKeyboard.instance.addHandler(_key);
    if (_hint) {
      _hintTimer = Timer(
        const Duration(seconds: 10),
        () => setState(() => _hint = false),
      );
    }
  }

  @override
  void dispose() {
    _hintTimer?.cancel();
    HardwareKeyboard.instance.removeHandler(_key);
    super.dispose();
  }

  bool _key(KeyEvent event) {
    if (event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape) {
      return false;
    }
    _back();
    return true;
  }

  void _back() => unawaited(widget.pip.dock());

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return GestureDetector(
      onDoubleTap: _back,
      child: Stack(
        fit: StackFit.expand,
        children: [
          _Video(
            key: ValueKey(widget.tile.id),
            tile: widget.tile,
            name: widget.pip.nameOf(widget.tile),
          ),
          Positioned(
            top: 6,
            right: 6,
            child: _VideoButton(
              icon: WiselessIcons.maximize2,
              label: texts.videoDock,
              onPressed: _back,
            ),
          ),
          if (_hint)
            Positioned(
              left: 8,
              right: 44,
              top: 8,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 4,
                  ),
                  child: Text(
                    texts.videoFloatByHand,
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PersonTile extends StatelessWidget {
  const _PersonTile({
    required this.participant,
    required this.name,
    required this.quality,
    required this.image,
    required this.speaking,
    required this.away,
    required this.size,
  });

  final Participant participant;
  final String name;
  final ValueListenable<lk.ConnectionQuality>? quality;
  final Uri? image;
  final ValueListenable<bool> speaking;
  final bool away;
  final Size size;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.cell,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Align(
            // Above the name where the tile is hardly higher than both.
            alignment: Alignment(0, size.height < 90 ? -0.6 : 0),
            child: Avatar(
              name: name,
              size: (size.width / 4).clamp(size.height < 90 ? 32 : 40, 112),
              image: image,
              speaking: speaking,
              dimmed: away,
            ),
          ),
          Positioned(
            left: 8,
            right: 0,
            bottom: 6,
            child: _Label(
              name,
              away: away,
              hand: participant.handRaisedAt != null,
              quality: quality,
            ),
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text, {this.away = false, this.hand = false, this.quality});

  final String text;

  /// Stepped away: the headset icon before the name.
  final bool away;

  /// Their hand is up: a hand before the name.
  final bool hand;

  /// Bars after the name while this connection is poor or lost.
  final ValueListenable<lk.ConnectionQuality>? quality;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.bottomLeft,
    heightFactor: 1,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (hand) ...[
              WiselessIcon(
                WiselessIcons.hand,
                size: 13,
                color: Colors.white,
                semanticLabel: AppLocalizations.of(context).handRaised,
              ),
              const SizedBox(width: 4),
            ],
            if (away) ...[
              const WiselessIcon(
                WiselessIcons.headphoneOff,
                size: 13,
                color: Colors.white,
              ),
              const SizedBox(width: 4),
            ],
            Flexible(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (quality case final quality?) QualityMark(quality: quality),
          ],
        ),
      ),
    ),
  );
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.label,
    required this.background,
    required this.foreground,
    required this.onPressed,
    this.size = fullSize,
    this.semanticLabel,
    this.toggled,
  });

  /// Wide enough for a finger, well above Apple's 44 pt.
  static const fullSize = 56.0;
  final double size;

  final WiselessIconData icon;

  /// The tooltip, and what a screen reader says unless [semanticLabel].
  final String label;
  final String? semanticLabel;

  /// On or off, for a switch; `null` for a plain button.
  final bool? toggled;
  final Color background;
  final Color foreground;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: label,
    // A screen reader says the longer label alone.
    excludeFromSemantics: semanticLabel != null,
    child: Semantics(
      button: true,
      toggled: toggled,
      label: semanticLabel ?? label,
      child: Material(
        color: background,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox(
            width: size,
            height: size,
            child: WiselessIcon(icon, color: foreground),
          ),
        ),
      ),
    ),
  );
}
