import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wiseless_icons/wiseless_icons.dart';

import '../../../data/game_table.dart';
import '../../../data/games.dart';
import '../../../l10n/app_localizations.dart';
import '../../../theme.dart';
import '../../settings_sheet.dart';
import '../look.dart';
import '../pieces.dart';
import '../words.dart';
import 'desk.dart';
import 'paper.dart';

/// What anybody can do while the hints go on, whoever's turn it is. The spy
/// has no button that the others lack.
class Moves extends StatelessWidget {
  const Moves({
    super.key,
    required this.table,
    required this.view,
    required this.accuse,
  });

  final GameTable table;
  final SpyView view;

  /// Of the button to accuse: it has the focus back when I think better of it.
  final FocusNode accuse;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final desk = deskOf(table);
    final used = view.accused.contains(table.me!.id);
    final early = switch (view.phase) {
      SpyHints(circle: 1) => true,
      _ => false,
    };
    Widget move(
      WiselessIconData icon,
      String label,
      Color color,
      VoidCallback? onPressed, [
      FocusNode? focus,
    ]) => FilledButton.icon(
      focusNode: focus,
      style: FilledButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
      icon: WiselessIcon(icon, size: 18),
      label: Text(label, textAlign: TextAlign.center),
      onPressed: onPressed,
    );
    final buttons = [
      move(
        WiselessIcons.gavel,
        texts.gamesSpyAccuseOpen,
        stampRed,
        early || used || desk.accusing ? null : () => desk.accuse(on: true),
        accuse,
      ),
      move(
        WiselessIcons.messageSquareQuote,
        texts.gamesSpyGuessOpen,
        const Color(0xFF404477),
        () => unawaited(nameWord(context, table)),
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          if (constraints.maxWidth < 480)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [for (final b in buttons) Expanded(child: b)],
              ),
            )
          else
            Wrap(spacing: 8, runSpacing: 8, children: buttons),
          Text(
            early
                ? texts.gamesSpyAccuseEarly
                : used
                ? texts.gamesSpyAccuseUsed
                : texts.gamesSpyAccuseOnce,
            style: TextStyle(fontSize: 13, color: context.palette.muted),
          ),
        ],
      ),
    );
  }
}

/// Whom I may accuse, as paper tags. The tags on the people do the same; these
/// are there when their tiles are not.
class NameTags extends StatefulWidget {
  const NameTags({super.key, required this.table, required this.onCancel});

  final GameTable table;
  final VoidCallback onCancel;

  @override
  State<NameTags> createState() => _NameTagsState();
}

class _NameTagsState extends State<NameTags> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _focus.requestFocus();
      // The button to accuse may be far below.
      unawaited(
        Scrollable.of(context).position.animateTo(
          0,
          duration: holdsStill(context)
              ? const Duration(milliseconds: 1)
              : const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
        ),
      );
    });
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final table = widget.table;
    final suspects = suspectsOf(table.game!.players, table.me?.id);
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): widget.onCancel,
      },
      child: Focus(
        focusNode: _focus,
        skipTraversal: true,
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final (index, player) in suspects.indexed)
              Enter.stamp(
                key: ValueKey(player.id),
                delay: index * 35,
                child: _Tag(
                  child: PlayerChip(
                    table: table,
                    player: player,
                    size: 28,
                    row: true,
                    onPressed: () => pick(table, Errand.accuse, player.id),
                  ),
                ),
              ),
            OutlinedButton(
              onPressed: widget.onCancel,
              child: Text(AppLocalizations.of(context).cancel),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 208, minHeight: 44),
    child: IntrinsicWidth(
      child: Sheet(
        padding: EdgeInsets.zero,
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: const Color(0xFFC4556A), width: 2),
          ),
          child: child,
        ),
      ),
    ),
  );
}

/// Everybody can open this and type: only the words under the field tell the
/// spy from the rest.
Future<void> nameWord(BuildContext context, GameTable table) =>
    showSettingsSheet<void>(
      context,
      short: true,
      builder: (_) => _NameWord(table: table),
    );

class _NameWord extends StatefulWidget {
  const _NameWord({required this.table});

  final GameTable table;

  @override
  State<_NameWord> createState() => _NameWordState();
}

class _NameWordState extends State<_NameWord> {
  final _text = TextEditingController();
  late final int _round;

  SpyView? get _view => switch (widget.table.game) {
    GameView(:final round, stage: final SpyView view)
        when round == _round && view.phase is SpyHints =>
      view,
    _ => null,
  };

  @override
  void initState() {
    super.initState();
    _round = widget.table.game!.round;
    widget.table.addListener(_changed);
    _text.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    widget.table.removeListener(_changed);
    _text.dispose();
    super.dispose();
  }

  /// The hints were interrupted: there is nothing to name now.
  void _changed() {
    if (_view != null) return;
    // On its way out already: another pop would take the app's own page.
    if (ModalRoute.of(context)?.isCurrent != true) return;
    Navigator.pop(context);
  }

  Future<void> _name() async {
    if (_view?.card is TheSpy) {
      widget.table.send(GameAction.guess(_text.text.trim()));
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final view = _view;
    final typed = _text.text.trim();
    final fitting = typed.isEmpty
        ? const <String>[]
        : [
            for (final word in view?.words ?? const <Character>[])
              if (texts.say(word.name) case final name
                  when name.toLowerCase().contains(typed.toLowerCase()) &&
                      name != typed)
                name,
          ];
    return SettingsSheet(
      title: texts.gamesSpyGuessTitle,
      action: texts.gamesSpyGuessAction,
      onAction: typed.isEmpty ? null : _name,
      children: [
        SettingsGroup(
          footer: view?.card is TheSpy
              ? texts.gamesSpyGuessSpy
              : texts.gamesSpyGuessOthers,
          children: [
            TextFieldRow(
              label: texts.gamesSpyGuessLabel,
              controller: _text,
              maxLength: ownWordsMaxChars,
              autofocus: true,
            ),
            for (final name in fitting.take(4))
              SettingsRow(
                label: name,
                onTap: () => _text.value = TextEditingValue(
                  text: name,
                  selection: TextSelection.collapsed(offset: name.length),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
