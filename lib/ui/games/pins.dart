// Things of the game on somebody of the call: on their tile, or on their
// avatar while nobody shows video.

import 'package:flutter/material.dart';
import 'package:wiseless_icons/wiseless_icons.dart';

import '../../data/game_table.dart';
import '../../data/games.dart';
import '../../l10n/app_localizations.dart';
import '../../theme.dart';
import 'look.dart';
import 'mafia/mafia_pin.dart';
import 'spy/spy_pin.dart';
import 'whoami/whoami_pin.dart';

enum PinPlace { tile, avatar }

/// Apart from the green one of who speaks.
enum PinRing { turn, danger, calm }

/// What a game puts on somebody. Nothing of it takes the pointer from the
/// tile under it, but for buttons.
class Pin {
  const Pin({this.ring, this.dim = false, this.badge, this.note});

  final PinRing? ring;

  /// Out of the round: still there to see, only quieter.
  final bool dim;

  /// A small round thing in the corner: a [PinIcon], mostly.
  final Widget? badge;

  /// Something stuck on them: a paper note, votes, a role.
  final Widget? note;
}

/// The icon of a [Pin.badge], and what it says.
class PinIcon extends StatelessWidget {
  const PinIcon(this.icon, this.label, {super.key});

  final WiselessIconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: label,
    child: WiselessIcon(icon, size: 15, color: context.palette.text),
  );
}

/// What the game puts on who has this [session] in the call.
Pin? pinOf(
  BuildContext context,
  GameTable table,
  String session,
  PinPlace place,
) {
  final stage = table.game?.stage;
  if (stage == null || stage is UnknownStage) return null;
  final texts = AppLocalizations.of(context);
  final player = table.seatOf(session);
  if (stage is Lobby) {
    if (player == null) return null;
    return Pin(badge: PinIcon(WiselessIcons.armchair, texts.gamesSeatSeated));
  }
  if (player == null || player.gone) {
    return Pin(badge: PinIcon(WiselessIcons.eye, texts.gamesSeatWatching));
  }
  return switch (stage) {
    SpyView() => spyPin(context, table, stage, player, place),
    MafiaView() => mafiaPin(context, table, stage, player, place),
    WhoAmIView() => whoAmIPin(context, table, stage, player, place),
    Lobby() || UnknownStage() => null,
  };
}

/// The avatar or the tile ([child]) of [session] with what the game puts on
/// it.
class SeatPin extends StatefulWidget {
  const SeatPin({
    super.key,
    required this.table,
    required this.session,
    required this.place,
    required this.child,
    this.small = false,
  });

  final GameTable table;
  final String session;
  final PinPlace place;
  final Widget child;

  /// An avatar with no room for a note, which the table has as well.
  final bool small;

  /// Where on the screen [session] is, if they are in sight.
  static Offset? placeOf(String session) {
    final state = _SeatPinState._shown
        .where((pin) => pin.widget.session == session)
        .firstOrNull;
    final box = state?.context.findRenderObject() as RenderBox?;
    return box == null || !box.hasSize
        ? null
        : box.localToGlobal(box.size.center(Offset.zero));
  }

  @override
  State<SeatPin> createState() => _SeatPinState();
}

class _SeatPinState extends State<SeatPin> {
  static final _shown = <_SeatPinState>{};

  final _child = GlobalKey();

  @override
  void initState() {
    super.initState();
    _shown.add(this);
  }

  @override
  void dispose() {
    _shown.remove(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final child = KeyedSubtree(key: _child, child: widget.child);
    final pin = pinOf(context, widget.table, widget.session, widget.place);
    if (pin == null) return child;
    return widget.place == PinPlace.tile
        ? _onTile(context, pin, child)
        : _onAvatar(context, pin, child);
  }

  Color _ring(BuildContext context, PinRing ring) => switch (ring) {
    PinRing.turn => context.palette.accent,
    PinRing.danger => context.palette.error,
    PinRing.calm => const Color(0xFFA2B7F9),
  };

  Widget _badge(BuildContext context, Widget badge) => Container(
    constraints: const BoxConstraints(minWidth: 26),
    height: 26,
    padding: const EdgeInsets.symmetric(horizontal: 5),
    decoration: BoxDecoration(
      color: context.palette.sidebar,
      borderRadius: BorderRadius.circular(13),
      boxShadow: const [
        BoxShadow(
          color: Color(0x4D000000),
          blurRadius: 6,
          offset: Offset(0, 2),
        ),
      ],
    ),
    child: Row(mainAxisSize: MainAxisSize.min, children: [badge]),
  );

  Widget _onTile(BuildContext context, Pin pin, Widget child) => LayoutBuilder(
    builder: (context, constraints) => Stack(
      fit: StackFit.expand,
      children: [
        child,
        if (pin.dim)
          IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: const Color(0x8011111B),
              ),
            ),
          ),
        if (pin.ring case final ring?)
          IgnorePointer(
            // Inside the green ring, so that both show.
            child: Container(
              margin: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(7),
                border: Border.all(color: _ring(context, ring), width: 3),
              ),
            ),
          ),
        if (pin.badge case final badge?)
          // On a picture the size of a stamp the note and the name need the
          // left side.
          constraints.maxWidth < 112
              ? Positioned(right: 3, bottom: 3, child: _badge(context, badge))
              : Positioned(
                  top: constraints.maxHeight < 90 ? 4 : 8,
                  left: constraints.maxHeight < 90 ? 4 : 8,
                  child: _badge(context, badge),
                ),
        if (pin.note case final note?)
          // On the forehead.
          Align(
            alignment: const Alignment(0, -0.85),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth:
                    constraints.maxWidth *
                    (constraints.maxWidth < 128 ? 0.92 : 0.62),
              ),
              child: note,
            ),
          ),
      ],
    ),
  );

  Widget _onAvatar(BuildContext context, Pin pin, Widget child) {
    final avatar = Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        if (pin.dim)
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: GameLook.of(context).stage.withValues(alpha: 0.55),
                ),
              ),
            ),
          ),
        if (pin.ring case final ring?)
          Positioned.fill(
            left: -5,
            top: -5,
            right: -5,
            bottom: -5,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: _ring(context, ring), width: 3),
                ),
              ),
            ),
          ),
        if (pin.badge case final badge?)
          Positioned(
            right: -6,
            bottom: -4,
            child: Transform.scale(
              scale: widget.small ? 0.75 : 1,
              alignment: Alignment.bottomRight,
              child: _badge(context, badge),
            ),
          ),
      ],
    );
    final note = widget.small ? null : pin.note;
    if (note == null) return avatar;
    // Hangs over the lower edge of the avatar, so that the face stays.
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Align(
          alignment: Alignment.topCenter,
          widthFactor: 1,
          heightFactor: 0.8,
          child: avatar,
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 112),
          child: note,
        ),
      ],
    );
  }
}
