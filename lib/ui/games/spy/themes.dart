import 'package:flutter/material.dart';
import 'package:wiseless_icons/wiseless_icons.dart';

import '../../../data/game_table.dart';
import '../../../data/games.dart';
import '../../../l10n/app_localizations.dart';
import '../../../theme.dart';
import '../keys.dart';
import '../look.dart';
import '../pieces.dart';
import '../words.dart';
import 'desk.dart';
import 'paper.dart';

/// The closed folders of the lobby, one for each theme: a tap is a vote, and
/// the faces of those who want it gather on it.
class Themes extends StatefulWidget {
  const Themes({
    super.key,
    required this.table,
    required this.themes,
    required this.byDefault,
    required this.row,
  });

  final GameTable table;
  final List<SpyTheme> themes;

  /// Id of the preset in the setup: played when nobody votes.
  final String? byDefault;

  /// One row to swipe through instead of all of them at once.
  final bool row;

  @override
  State<Themes> createState() => _ThemesState();
}

class _ThemesState extends State<Themes> {
  /// With more themes than this there is a search.
  static const _searchFrom = 7;

  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _mine(SpyTheme theme) => theme.votes.contains(widget.table.me?.id);

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final palette = context.palette;
    final look = GameLook.of(context);
    final themes = widget.themes;
    final leaders = leadersOf(themes);
    final note = widget.table.me == null
        ? texts.gamesSpyThemesSit
        : !themes.any(_mine)
        ? texts.gamesSpyThemesHint
        : leaders.length > 1
        ? texts.gamesSpyThemesTie
        : texts.gamesSpyThemesLeader(texts.say(leaders.single.preset.name));
    final small = TextStyle(fontSize: 15, color: palette.muted);
    final shown = [
      for (final theme in themes)
        if (theme.preset.matches(_search.text.trim())) theme,
    ];
    Widget folder(SpyTheme theme, double width) => _Folder(
      key: ValueKey(theme.preset.id),
      table: widget.table,
      theme: theme,
      mine: _mine(theme),
      leads: leaders.contains(theme),
      byDefault: theme.preset.id == widget.byDefault,
      width: width,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.end,
          spacing: 16,
          runSpacing: 8,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    texts.gamesSpyThemesTitle,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: palette.text,
                    ),
                  ),
                ),
                Text(note, style: small),
              ],
            ),
            if (themes.length >= _searchFrom)
              SizedBox(
                width: 224,
                child: TextField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: texts.gamesLaunchSearch,
                    hintStyle: TextStyle(color: palette.muted),
                    prefixIcon: WiselessIcon(
                      WiselessIcons.search,
                      size: 18,
                      color: palette.muted,
                    ),
                    isDense: true,
                    fillColor: look.woodLight,
                  ),
                ),
              ),
          ],
        ),
        if (shown.isEmpty)
          Text(texts.gamesLaunchNoMatch, style: small)
        else if (widget.row)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            padding: const EdgeInsets.fromLTRB(0, 8, 0, 14),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [for (final theme in shown) folder(theme, 168)],
              ),
            ),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = (constraints.maxWidth / 188).floor();
              final width =
                  (constraints.maxWidth - 12 * (columns - 1)) / columns;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 22,
                children: [
                  for (var at = 0; at < shown.length; at += columns)
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 12,
                        children: [
                          for (final theme in shown.skip(at).take(columns))
                            folder(theme, width),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
      ],
    );
  }
}

class _Folder extends StatelessWidget {
  const _Folder({
    super.key,
    required this.table,
    required this.theme,
    required this.mine,
    required this.leads,
    required this.byDefault,
    required this.width,
  });

  final GameTable table;
  final SpyTheme theme;
  final bool mine;

  /// Played, or drawn from with the others that lead.
  final bool leads;
  final bool byDefault;
  final double width;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final look = GameLook.of(context);
    final manila = manilaOf(context);
    final preset = theme.preset;
    final name = texts.say(preset.name);
    final folder = Container(
      width: width,
      constraints: const BoxConstraints(minHeight: 104),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 11),
      decoration: BoxDecoration(
        color: leads ? const Color(0xFFFDF5EC) : manila.face,
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(10),
          bottomLeft: Radius.circular(10),
          bottomRight: Radius.circular(10),
        ),
        boxShadow: [
          BoxShadow(
            color: look.shadow,
            blurRadius: mine ? 22 : 16,
            offset: Offset(0, mine ? 14 : 8),
          ),
          BoxShadow(color: manila.edge, offset: const Offset(0, 3)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            name,
            style: GameLook.print.copyWith(
              fontSize: fitted(name, width - 28, 17),
              color: manilaInk,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            [
              texts.presetItems(preset),
              if (byDefault) texts.gamesSpyThemesDefault,
            ].join(' · '),
            style: const TextStyle(fontSize: 13, color: manilaInk2),
          ),
          const Spacer(),
          const SizedBox(height: 6),
          _Voters(table: table, by: theme.votes, width: width - 28),
        ],
      ),
    );
    return Pressable(
      chosen: mine,
      onPressed: table.me == null
          ? null
          : () => table.send(GameAction.voteTheme(mine ? null : preset.id)),
      child: Stack(
        fit: StackFit.passthrough,
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            top: -7,
            child: Container(
              width: width * 0.42,
              height: 9,
              decoration: BoxDecoration(
                color: manila.edge,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(6),
                ),
              ),
            ),
          ),
          folder,
          if (mine)
            Positioned(
              top: -9,
              right: -5,
              child: Enter.stamp(
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: stampRed,
                    boxShadow: [
                      BoxShadow(
                        color: look.shadow,
                        blurRadius: 5,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const WiselessIcon(
                    WiselessIcons.check,
                    size: 17,
                    strokeWidth: 3,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Faces in one line, the closer the more of them there are.
class _Voters extends StatelessWidget {
  const _Voters({required this.table, required this.by, required this.width});

  static const _face = 28.0;

  final GameTable table;
  final List<String> by;
  final double width;

  @override
  Widget build(BuildContext context) {
    final step = by.length < 2
        ? 0.0
        : ((width - _face) / (by.length - 1)).clamp(0.0, _face * 0.8);
    final names = by.map(table.nameOf).join(', ');
    return SizedBox(
      height: _face,
      child: by.isEmpty
          ? null
          : Semantics(
              label: AppLocalizations.of(context).gamesVotedBy(names),
              excludeSemantics: true,
              child: Tooltip(
                message: names,
                child: Stack(
                  children: [
                    for (final (index, id) in by.indexed)
                      if (table.player(id) case final voter?)
                        AnimatedPositioned(
                          key: ValueKey(id),
                          duration: motion(
                            context,
                            const Duration(milliseconds: 200),
                          ),
                          left: index * step,
                          child: Enter.stamp(
                            child: PlayerFace(
                              table: table,
                              player: voter,
                              size: _face,
                              rings: false,
                            ),
                          ),
                        ),
                  ],
                ),
              ),
            ),
    );
  }
}
