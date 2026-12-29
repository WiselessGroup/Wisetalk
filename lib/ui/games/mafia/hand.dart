import 'package:flutter/material.dart';
import 'package:wiseless_icons/wiseless_icons.dart';

import '../../../data/game_table.dart';
import '../../../data/games.dart';
import '../../../l10n/app_localizations.dart';
import '../cards.dart';
import '../look.dart';
import 'roles.dart';
import 'town.dart';

/// My card, and the notebook that goes with it: everything only I may know
/// lies under one cover.
class Hand extends StatelessWidget {
  const Hand({
    super.key,
    required this.table,
    required this.view,
    required this.role,
    required this.width,
    required this.open,
    required this.onTurned,
    this.task,
  });

  final GameTable table;
  final MafiaView view;
  final MafiaRole role;

  /// Of the card.
  final double width;
  final bool open;
  final ValueChanged<bool> onTurned;

  /// What I do tonight, when it cannot stand in the open.
  final String? task;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final about = switch (role) {
      MafiaRole.civilian => texts.gamesMafiaAboutCivilian,
      MafiaRole.mafia => texts.gamesMafiaAboutMafia,
      MafiaRole.commissioner => texts.gamesMafiaAboutCommissioner,
      MafiaRole.doctor => texts.gamesMafiaAboutDoctor,
    };
    final notAgain = view.notAgain;
    final note = role == MafiaRole.mafia
        ? view.team.isEmpty
              ? texts.gamesMafiaNotesAlone
              : texts.gamesMafiaNotesWith(
                  view.team.map(table.nameOf).join(', '),
                )
        : notAgain != null
        ? texts.gamesMafiaNotesLastNight(table.nameOf(notAgain))
        // The large card of the deal says it itself.
        : view.phase is MafiaCards
        ? null
        : about;
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        Enter.deal(
          child: SecretCard(
            table: table,
            width: width,
            onTurned: onTurned,
            said: [
              texts.role(role),
              about,
              if (note != about) ?note,
              ?task,
              for (final MapEntry(:key, :value) in view.checks.entries)
                '${table.nameOf(key)}: ${_found(texts, value)}',
            ].join('. '),
            front: RoleCard(role, about: about),
          ),
        ),
        if (open && (task != null || note != null))
          ExcludeSemantics(
            child: Enter.settle(
              delay: 120,
              child: _Page(
                children: [
                  if (task case final task?)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text(
                        task,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  if (role == MafiaRole.commissioner)
                    Notes(table: table, checks: view.checks)
                  else if (note != null)
                    Text(note),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

String _found(AppLocalizations texts, bool mafia) =>
    mafia ? texts.gamesMafiaRoleMafia : texts.gamesMafiaNotesNotMafia;

/// Torn from a notebook with its rings.
class _Page extends StatelessWidget {
  const _Page({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final look = GameLook.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 224),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: look.paper,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(5),
            bottom: Radius.circular(10),
          ),
          boxShadow: [
            BoxShadow(
              color: look.shadow,
              blurRadius: 11,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: CustomPaint(
          foregroundPainter: const _Rings(),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 20, 14, 11),
            child: DefaultTextStyle.merge(
              style: const TextStyle(
                fontSize: 13,
                height: 1.4,
                color: GameLook.ink,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Rings extends CustomPainter {
  const _Rings();

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 1; i < 10; i++) {
      canvas.placed(
        size.width * i / 10,
        -4,
        () => canvas
          ..disc(0, 12, 3, 0xFFC9B7A6)
          ..stroke('M0 12 V4 a2.6 2.6 0 0 0 -5.2 0', 0xFF7D83A3, 2),
      );
    }
  }

  @override
  bool shouldRepaint(_Rings old) => false;
}

/// What the commissioner has found out; the newest is stamped last.
class Notes extends StatelessWidget {
  const Notes({super.key, required this.table, required this.checks});

  final GameTable table;
  final Map<String, bool> checks;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    if (checks.isEmpty) return Text(texts.gamesMafiaNotesEmpty);
    return Column(
      children: [
        for (final (index, MapEntry(key: player, value: mafia))
            in checks.entries.indexed)
          MergeSemantics(
            child: Container(
              constraints: const BoxConstraints(minHeight: 30),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: Color(0xFFC3CFE2))),
              ),
              child: Row(
                spacing: 8,
                children: [
                  Expanded(
                    child: Text(
                      table.nameOf(player),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Enter.stamp(
                    key: ValueKey(player),
                    delay: 150 + index * 90,
                    child: _Finding(mafia: mafia, text: _found(texts, mafia)),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Finding extends StatelessWidget {
  const _Finding({required this.mafia, required this.text});

  final bool mafia;
  final String text;

  @override
  Widget build(BuildContext context) {
    final color = Color(mafia ? 0xFFB00D31 : 0xFF2C6A45);
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 3,
      children: [
        WiselessIcon(
          mafia ? WiselessIcons.x : WiselessIcons.check,
          size: 14,
          strokeWidth: 3,
          color: color,
        ),
        Text(
          text,
          style: TextStyle(fontWeight: FontWeight.w700, color: color),
        ),
      ],
    );
  }
}
