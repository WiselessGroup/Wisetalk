// The middle of the window while in a channel: who's there, their cameras
// and screens, and the call controls.

import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:livekit_client/livekit_client.dart' as lk;

import '../data/app_window.dart';
import '../data/gateway.dart';
import '../data/picture_in_picture.dart';
import '../data/protocol.dart';
import '../data/voice.dart';
import '../l10n/app_localizations.dart';
import '../theme.dart';
import 'common.dart';
import 'connection_status.dart';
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
    required this.onPerson,
    this.showName = true,
    this.actions = const [],
  });

  final Gateway gateway;
  final Voice voice;
  final PictureInPicture pip;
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
            Icon(Icons.headphones, size: 40, color: palette.accent),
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
              Icon(Icons.lock_outline, size: 13, color: palette.muted),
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
        Expanded(
          child: _voice.tiles.isEmpty
              ? _People(view: view, voice: _voice, onPerson: widget.onPerson)
              : _VideoGrid(
                  view: view,
                  voice: _voice,
                  onPerson: widget.onPerson,
                  focused: _focused,
                  onTap: (tile) => setState(
                    () => _focused = _focused == tile.id ? null : tile.id,
                  ),
                  onFullScreen: (tile) =>
                      FullScreenVideo.open(context, _voice, tile),
                  onFloat: isDesktop ? widget.pip.float : null,
                ),
        ),
        CallControls(gateway: widget.gateway, voice: _voice),
      ],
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
      builder: (context) => ScreenShareDialog(preferences: voice.preferences),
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
    final canSpeak = voice.canSpeak;
    final silent = voice.muted || !canSpeak;
    // iOS needs a broadcast extension to share its screen; not yet.
    final canShareScreen = canStream && !Platform.isIOS;
    final count =
        3 +
        (voice.hands ? 1 : 0) +
        (canStream ? 1 : 0) +
        (canShareScreen ? 1 : 0);
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 20),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Five buttons on a 360 pt phone: the gaps give way, the 56 pt
          // buttons don't. Six are a little smaller there.
          final size = ((constraints.maxWidth - 8 * count) / count).clamp(
            44.0,
            _RoundButton.fullSize,
          );
          final gap = ((constraints.maxWidth - 32 - count * size) / (count - 1))
              .clamp(8.0, 16.0);
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: gap,
            children: [
              _RoundButton(
                size: size,
                icon: silent ? Icons.mic_off : Icons.mic,
                label: !canSpeak
                    ? texts.voiceListenOnly
                    : voice.muted
                    ? texts.callUnmute
                    : texts.callMute,
                background: silent
                    ? palette.error.withValues(alpha: 0.25)
                    : palette.fill,
                foreground: silent ? palette.error : palette.text,
                onPressed: connected && canSpeak ? voice.toggleMute : null,
              ),
              _RoundButton(
                size: size,
                icon: Icons.headset_off,
                label: texts.awayTitle,
                semanticLabel: texts.awayDescription,
                toggled: voice.away,
                background: voice.away
                    ? palette.error.withValues(alpha: 0.25)
                    : palette.fill,
                foreground: voice.away ? palette.error : palette.text,
                onPressed: connected ? voice.toggleAway : null,
              ),
              if (voice.hands)
                _RoundButton(
                  size: size,
                  icon: Icons.back_hand,
                  label: voice.handRaised ? texts.handLower : texts.handRaise,
                  semanticLabel: texts.handRaise,
                  toggled: voice.handRaised,
                  background: voice.handRaised
                      ? palette.accent.withValues(alpha: 0.25)
                      : palette.fill,
                  foreground: voice.handRaised ? palette.accent : palette.text,
                  onPressed: connected ? voice.toggleHand : null,
                ),
              if (canStream)
                _RoundButton(
                  size: size,
                  icon: voice.camera ? Icons.videocam : Icons.videocam_off,
                  label: voice.camera
                      ? texts.callCameraOff
                      : texts.callCameraOn,
                  background: voice.camera
                      ? palette.accent.withValues(alpha: 0.25)
                      : palette.fill,
                  foreground: voice.camera ? palette.accent : palette.text,
                  onPressed: voice.toggleCamera,
                ),
              if (canShareScreen)
                _RoundButton(
                  size: size,
                  icon: voice.screen
                      ? Icons.stop_screen_share
                      : Icons.screen_share,
                  label: voice.screen
                      ? texts.callStopSharing
                      : texts.callShareScreen,
                  background: voice.screen
                      ? palette.accent.withValues(alpha: 0.25)
                      : palette.fill,
                  foreground: voice.screen ? palette.accent : palette.text,
                  onPressed: () => _toggleScreen(context),
                ),
              _RoundButton(
                size: size,
                icon: Icons.call_end,
                label: texts.callLeave,
                background: palette.error,
                foreground: palette.onAccent,
                onPressed: voice.leave,
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Everyone in the call as avatars, while nobody shows video.
class _People extends StatelessWidget {
  const _People({
    required this.view,
    required this.voice,
    required this.onPerson,
  });

  final ChannelView view;
  final Voice voice;
  final PersonMenu onPerson;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final texts = AppLocalizations.of(context);
    return Center(
      child: Wrap(
        spacing: 28,
        runSpacing: 24,
        alignment: WrapAlignment.center,
        children: [
          for (final p in handsFirst(view.participants))
            MenuArea(
              key: ValueKey(p.session),
              focusable: true,
              onMenu: (at) => onPerson(context, at, view, p),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Avatar(
                    name: p.displayName,
                    size: 84,
                    image: voice.gateway.avatar(p.account, p.avatar),
                    speaking: voice.speaking.contains(p.session),
                    dimmed: voice.isAway(p),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (p.handRaisedAt != null) ...[
                        Icon(
                          Icons.back_hand,
                          size: 14,
                          color: palette.accent,
                          semanticLabel: texts.handRaised,
                        ),
                        const SizedBox(width: 4),
                      ],
                      if (voice.isAway(p)) ...[
                        Icon(
                          Icons.headset_off,
                          size: 14,
                          color: palette.tertiary,
                        ),
                        const SizedBox(width: 4),
                      ] else if (p.serverMuted ||
                          voice.micOff.contains(p.session)) ...[
                        Icon(Icons.mic_off, size: 14, color: palette.tertiary),
                        const SizedBox(width: 4),
                      ],
                      Text(
                        p.displayName,
                        style: TextStyle(color: palette.text),
                      ),
                      if (p.session != voice.gateway.sessionId)
                        QualityMark(quality: voice.qualities.of(p.session)),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Cameras and screens in equal tiles, as large as the stage allows. People
/// without a camera get a tile with their avatar, unless one video is
/// zoomed in.
class _VideoGrid extends StatelessWidget {
  const _VideoGrid({
    required this.view,
    required this.voice,
    required this.onPerson,
    required this.focused,
    required this.onTap,
    required this.onFullScreen,
    required this.onFloat,
  });

  final ChannelView view;
  final Voice voice;
  final PersonMenu onPerson;
  final String? focused;
  final void Function(VideoTile) onTap;
  final void Function(VideoTile) onFullScreen;

  /// Puts someone's screen into the small window, where there is one to ask
  /// for.
  final void Function(VideoTile)? onFloat;

  void _tileMenu(BuildContext context, Offset at, VideoTile tile) {
    for (final p in view.participants) {
      if (p.session == tile.session) return onPerson(context, at, view, p);
    }
  }

  @override
  Widget build(BuildContext context) {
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
    return LayoutBuilder(
      builder: (context, constraints) {
        final grid = bestGrid(
          tiles.length + cameraless.length,
          constraints.maxWidth - _stagePadding * 2,
          constraints.maxHeight - _stagePadding * 2,
          gap: _gap,
        );
        final size = Size(grid.tileWidth, grid.tileWidth * 9 / 16);
        return Padding(
          padding: const EdgeInsets.all(_stagePadding),
          child: Center(
            child: Wrap(
              spacing: _gap,
              runSpacing: _gap,
              alignment: WrapAlignment.center,
              children: [
                for (final tile in tiles)
                  SizedBox.fromSize(
                    key: ValueKey(tile.id),
                    size: size,
                    child: MenuArea(
                      focusable: true,
                      onMenu: (at) => _tileMenu(context, at, tile),
                      child: _VideoTileView(
                        tile: tile,
                        away: view.participants.any(
                          (p) => p.session == tile.session && voice.isAway(p),
                        ),
                        hand: view.participants.any(
                          (p) =>
                              p.session == tile.session &&
                              p.handRaisedAt != null,
                        ),
                        quality: tile.local
                            ? null
                            : voice.qualities.of(tile.session),
                        focused: tile.id == focused,
                        onTap: () => onTap(tile),
                        onFullScreen: () => onFullScreen(tile),
                        onFloat: tile.screen && !tile.local && onFloat != null
                            ? () => onFloat!(tile)
                            : null,
                      ),
                    ),
                  ),
                for (final p in cameraless)
                  SizedBox.fromSize(
                    key: ValueKey('person:${p.session}'),
                    size: size,
                    child: MenuArea(
                      focusable: true,
                      onMenu: (at) => onPerson(context, at, view, p),
                      child: _PersonTile(
                        participant: p,
                        quality: p.session == voice.gateway.sessionId
                            ? null
                            : voice.qualities.of(p.session),
                        image: voice.gateway.avatar(p.account, p.avatar),
                        speaking: voice.speaking.contains(p.session),
                        away: voice.isAway(p),
                        size: size,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _VideoTileView extends StatelessWidget {
  const _VideoTileView({
    required this.tile,
    required this.away,
    required this.hand,
    required this.quality,
    required this.focused,
    required this.onTap,
    required this.onFullScreen,
    required this.onFloat,
  });

  final VideoTile tile;
  final bool away;
  final bool hand;

  /// Someone else's connection, for bars when it's poor.
  final ValueListenable<lk.ConnectionQuality>? quality;
  final bool focused;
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
                  _Video(tile: tile, away: away, hand: hand, quality: quality),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Row(
                      spacing: 6,
                      children: [
                        if (onFloat case final onFloat?)
                          _VideoButton(
                            icon: Icons.picture_in_picture_alt,
                            label: texts.videoFloat,
                            onPressed: onFloat,
                          ),
                        _VideoButton(
                          icon: Icons.fullscreen,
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
    this.away = false,
    this.hand = false,
    this.quality,
  });

  final VideoTile tile;
  final bool away;
  final bool hand;
  final ValueListenable<lk.ConnectionQuality>? quality;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    // Our own tiles read You, in the interface's language.
    final name = tile.local ? texts.videoYou : tile.name;
    return Stack(
      fit: StackFit.expand,
      children: [
        // Behind a full-screen video or the small window tickers are off, and
        // nobody sees this. LiveKit takes any view in the tree for a visible
        // one and would go on receiving it.
        if (TickerMode.valuesOf(context).enabled)
          lk.VideoTrackRenderer(
            tile.track,
            fit: lk.VideoViewFit.contain,
            mirrorMode: tile.local && !tile.screen
                ? lk.VideoViewMirrorMode.mirror
                : lk.VideoViewMirrorMode.off,
          ),
        Positioned(
          left: 8,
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

  final IconData icon;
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
          child: Icon(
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
    if (!widget.voice.tiles.any((t) => t.id == widget.tile.id)) _close();
  }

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
                    quality: tile.local
                        ? null
                        : widget.voice.qualities.of(tile.session),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: _VideoButton(
                      icon: Icons.fullscreen_exit,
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
                      : _Video(key: ValueKey(tile.id), tile: tile),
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
          _Video(key: ValueKey(widget.tile.id), tile: widget.tile),
          Positioned(
            top: 6,
            right: 6,
            child: _VideoButton(
              icon: Icons.open_in_full,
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
    required this.quality,
    required this.image,
    required this.speaking,
    required this.away,
    required this.size,
  });

  final Participant participant;
  final ValueListenable<lk.ConnectionQuality>? quality;
  final Uri? image;
  final bool speaking;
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
          Center(
            child: Avatar(
              name: participant.displayName,
              size: (size.width / 4).clamp(40, 112),
              image: image,
              speaking: speaking,
              dimmed: away,
            ),
          ),
          Positioned(
            left: 8,
            bottom: 6,
            child: _Label(
              participant.displayName,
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
  Widget build(BuildContext context) => DecoratedBox(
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
            Icon(
              Icons.back_hand,
              size: 13,
              color: Colors.white,
              semanticLabel: AppLocalizations.of(context).handRaised,
            ),
            const SizedBox(width: 4),
          ],
          if (away) ...[
            const Icon(Icons.headset_off, size: 13, color: Colors.white),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (quality case final quality?) QualityMark(quality: quality),
        ],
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

  final IconData icon;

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
            child: Icon(icon, color: foreground),
          ),
        ),
      ),
    ),
  );
}
