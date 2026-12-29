// Which game, with what and how: before opening a table, and to change it in
// the lobby.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:wiseless_icons/wiseless_icons.dart';

import '../../data/api.dart';
import '../../data/game_table.dart';
import '../../data/games.dart';
import '../../l10n/app_localizations.dart';
import '../../theme.dart';
import '../settings_sheet.dart';
import 'art.dart';
import 'look.dart';
import 'words.dart';

/// Puts a game on the table, or changes the one in the lobby.
Future<void> launchGame(BuildContext context, GameTable table) async {
  final current = table.game;
  final setup = await showSettingsSheet<GameSetup>(
    context,
    builder: (_) => GameLauncher(
      games: table.gateway.games,
      current: current?.setup,
      presets: table.gateway.session.api.gamePresets,
    ),
  );
  if (setup == null) return;
  table.send(
    current == null ? GameAction.open(setup) : GameAction.change(setup),
  );
}

class GameLauncher extends StatefulWidget {
  const GameLauncher({
    super.key,
    required this.games,
    required this.presets,
    this.current,
  });

  /// The games that are switched on.
  final List<GameKind> games;

  /// The setup on the table, to change it.
  final GameSetup? current;
  final Future<List<PresetInfo>> Function() presets;

  @override
  State<GameLauncher> createState() => _GameLauncherState();
}

class _GameLauncherState extends State<GameLauncher> {
  /// With more presets than this there is a search.
  static const _searchFrom = 7;

  late final List<GameKind> _choices = [
    if (widget.current?.kind case final kind? when !widget.games.contains(kind))
      kind,
    ...widget.games,
  ];
  late GameKind _game = widget.current?.kind ?? _choices.first;
  late final Map<GameKind, GameSetup> _setups = {
    for (final kind in GameKind.values) kind: GameSetup.of(kind),
    if (widget.current case final current?) current.kind: current.copy(),
  };
  List<PresetInfo>? _presets;
  String? _error;
  bool _settings = false;
  final _search = TextEditingController();

  GameSetup get _setup => _setups[_game]!;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final presets = await widget.presets();
      if (!mounted) return;
      setState(() {
        _presets = presets;
        for (final setup in _setups.values) {
          if (setup is! PlayedWithPreset) continue;
          final own = presets.where((p) => p.game == setup.kind);
          final played = setup as PlayedWithPreset;
          if (!own.any((p) => p.id == played.preset)) {
            played.preset = own.firstOrNull?.id ?? '';
          }
        }
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (e) {
      debugPrint('cannot load the presets: $e');
      if (mounted) {
        setState(
          () => _error = AppLocalizations.of(context).gamesLaunchLoadFailed,
        );
      }
    }
  }

  Future<void> _pick() async => Navigator.pop(context, _setup);

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final setup = _setup;
    final changes = widget.current != null;
    final ready = switch (setup) {
      PlayedWithPreset(:final preset) =>
        _presets?.any((p) => p.game == _game && p.id == preset) ?? false,
      _ => true,
    };
    return SettingsSheet(
      title: changes ? texts.gamesLaunchChangeTitle : texts.gamesLaunchTitle,
      action: changes ? texts.gamesLaunchChange : texts.gamesLaunchOpen,
      onAction: ready ? _pick : null,
      wide: true,
      children: [
        _games(context),
        if (setup case final PlayedWithPreset played) _offers(context, played),
        _settingsOf(context, setup),
      ],
    );
  }

  Widget _games(BuildContext context) => Semantics(
    label: AppLocalizations.of(context).gamesLaunchWhich,
    explicitChildNodes: true,
    child: LayoutBuilder(
      builder: (context, constraints) {
        final across = constraints.maxWidth >= 160 * _choices.length;
        final cards = [
          for (final kind in _choices)
            _GameCard(
              kind: kind,
              upright: across,
              chosen: kind == _game,
              onPressed: () => setState(() {
                _game = kind;
                _search.clear();
              }),
            ),
        ];
        return across
            ? IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [for (final card in cards) Expanded(child: card)],
                ),
              )
            : Column(spacing: 8, children: cards);
      },
    ),
  );

  Widget _offers(BuildContext context, PlayedWithPreset setup) {
    final texts = AppLocalizations.of(context);
    final palette = context.palette;
    if (_error case final error?) {
      return SettingsGroup(
        header: texts.gamesLaunchPreset,
        error: error,
        children: [
          ButtonRow(
            label: texts.tryAgain,
            onTap: () {
              setState(() => _error = null);
              unawaited(_load());
            },
          ),
        ],
      );
    }
    final presets = _presets;
    if (presets == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final offered = presets.where((p) => p.game == _game).toList();
    if (offered.isEmpty) {
      return SettingsGroup(
        header: texts.gamesLaunchPreset,
        footer: texts.gamesLaunchNoPresets,
        children: const [],
      );
    }
    // A theme of Spy is what the players vote for at the table.
    if (setup is SpySetup) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Text(
          offered.length > 1
              ? texts.gamesLaunchThemeVote
              : texts.gamesSpyTheme(texts.say(offered.single.name)),
          style: TextStyle(fontSize: 13, color: palette.muted),
        ),
      );
    }
    final shown = [
      for (final preset in offered)
        if (preset.matches(_search.text.trim())) preset,
    ];
    return SettingsGroup(
      header: texts.gamesLaunchPreset,
      children: [
        if (offered.length >= _searchFrom)
          TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: texts.gamesLaunchSearch,
              prefixIcon: WiselessIcon(
                WiselessIcons.search,
                color: palette.muted,
              ),
              filled: false,
            ),
          ),
        if (shown.isEmpty)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              texts.gamesLaunchNoMatch,
              style: TextStyle(color: palette.muted),
            ),
          ),
        // Many of them scroll by themselves, or the settings are far below.
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 288),
          child: ListView.separated(
            shrinkWrap: true,
            primary: false,
            itemCount: shown.length,
            separatorBuilder: (_, _) =>
                Divider(height: 1, indent: 16, color: palette.separator),
            itemBuilder: (_, index) {
              final preset = shown[index];
              final about = preset.description;
              return CheckRow(
                label: texts.say(preset.name),
                detail: [
                  if (about != null) texts.say(about),
                  texts.presetFacts(preset),
                ].join('\n'),
                selected: preset.id == setup.preset,
                onTap: () => setState(() => setup.preset = preset.id),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _settingsOf(BuildContext context, GameSetup setup) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          expanded: _settings,
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => setState(() => _settings = !_settings),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: Row(
                spacing: 4,
                children: [
                  AnimatedRotation(
                    turns: _settings ? 0.25 : 0,
                    duration: motion(
                      context,
                      const Duration(milliseconds: 150),
                    ),
                    child: WiselessIcon(
                      WiselessIcons.chevronRight,
                      size: 20,
                      color: palette.accentText,
                    ),
                  ),
                  Text(
                    AppLocalizations.of(context).gamesLaunchSettings,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: palette.accentText,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: motion(context, const Duration(milliseconds: 200)),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: _settings
              ? SetupFields(
                  key: ValueKey(_game),
                  setup: setup,
                  themes: [
                    for (final preset in _presets ?? const <PresetInfo>[])
                      if (preset.game == GameKind.spy) preset,
                  ],
                  onChanged: () => setState(() {}),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}

/// One of the games, as its picture and what it is.
class _GameCard extends StatefulWidget {
  const _GameCard({
    required this.kind,
    required this.upright,
    required this.chosen,
    required this.onPressed,
  });

  final GameKind kind;

  /// The picture above the words instead of before them.
  final bool upright;
  final bool chosen;
  final VoidCallback onPressed;

  @override
  State<_GameCard> createState() => _GameCardState();
}

class _GameCardState extends State<_GameCard> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final texts = AppLocalizations.of(context);
    final kind = widget.kind;
    final small = TextStyle(fontSize: 12, height: 1.4, color: palette.muted);
    final words = Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            texts.gameName(kind),
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: palette.text,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            texts.gameAbout(kind),
            style: TextStyle(fontSize: 13, height: 1.35, color: palette.text),
          ),
          const SizedBox(height: 8),
          if (widget.upright) const Spacer(),
          Text(
            texts.gamesLaunchPlayers(kind.players.min, kind.players.max),
            style: small,
          ),
          Text(
            texts.gamesLaunchMinutes(kind.minutes.min, kind.minutes.max),
            style: small,
          ),
        ],
      ),
    );
    final radius = BorderRadius.circular(14);
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: widget.chosen,
        inMutuallyExclusiveGroup: true,
        child: AnimatedContainer(
          duration: motion(context, const Duration(milliseconds: 140)),
          foregroundDecoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              width: 3,
              color: _focused
                  ? palette.text
                  : widget.chosen
                  ? palette.accent
                  : Colors.transparent,
            ),
          ),
          child: Material(
            color: palette.cell,
            borderRadius: radius,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: widget.onPressed,
              onFocusChange: (on) => setState(
                () => _focused =
                    on &&
                    FocusManager.instance.highlightMode ==
                        FocusHighlightMode.traditional,
              ),
              child: widget.upright
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(height: 104, child: GameArt(kind)),
                        Expanded(child: words),
                      ],
                    )
                  : IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(width: 112, child: GameArt(kind)),
                          Expanded(child: words),
                        ],
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The settings of a game, changed in place. `null` lets the number of
/// players decide.
class SetupFields extends StatelessWidget {
  const SetupFields({
    super.key,
    required this.setup,
    required this.themes,
    required this.onChanged,
  });

  final GameSetup setup;

  /// What Spy can be played with.
  final List<PresetInfo> themes;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final byPlayers = (null, texts.gamesSetupByPlayers);

    /// Somebody may have set another number through the API.
    List<(int?, String)> times(List<int> list, int? own, [int unit = 1]) => [
      for (final n in {...list, ?own}.toList()..sort())
        (n, texts.duration(n * unit)),
    ];

    Widget number(
      String label,
      int? value,
      List<(int?, String)> options,
      ValueChanged<int?> change, {
      String? detail,
    }) => PickerRow<int?>(
      label: label,
      detail: detail,
      value: value,
      options: options,
      onChanged: (value) {
        change(value);
        onChanged();
      },
    );

    Widget toggle(
      String label,
      String detail,
      bool value,
      ValueChanged<bool> change,
    ) => SwitchRow(
      label: label,
      detail: detail,
      value: value,
      onChanged: (value) {
        change(value);
        onChanged();
      },
    );

    return SettingsGroup(
      children: switch (setup) {
        final SpySetup spy => [
          if (themes.length > 1)
            PickerRow<String>(
              label: texts.gamesSetupTheme,
              value: spy.preset,
              options: [for (final t in themes) (t.id, texts.say(t.name))],
              onChanged: (id) {
                spy.preset = id;
                onChanged();
              },
            ),
          number(texts.gamesSetupHint, spy.turnSecs, [
            (null, texts.gamesSetupNoLimit),
            ...times(const [15, 20, 30, 45, 60, 90, 120, 180], spy.turnSecs),
          ], (n) => spy.turnSecs = n),
          number(texts.gamesSetupMinutes, spy.minutes, [
            byPlayers,
            ...times(
              const [3, 4, 5, 6, 7, 8, 9, 10, 12, 15, 20],
              spy.minutes,
              60,
            ),
          ], (n) => spy.minutes = n),
          number(
            texts.gamesSetupSpies,
            spy.spies,
            [byPlayers, (1, '1'), (2, '2')],
            (n) => spy.spies = n,
            detail: texts.gamesSetupSpiesDetail,
          ),
          toggle(
            texts.gamesSetupWords,
            texts.gamesSetupWordsDetail,
            spy.wordsShown,
            (on) => spy.wordsShown = on,
          ),
        ],
        final MafiaSetup mafia => [
          number(texts.gamesSetupMafia, mafia.mafia, [
            byPlayers,
            for (var n = 1; n <= 5; n++) (n, '$n'),
          ], (n) => mafia.mafia = n),
          toggle(
            texts.gamesSetupCommissioner,
            texts.gamesSetupCommissionerDetail,
            mafia.commissioner,
            (on) => mafia.commissioner = on,
          ),
          PickerRow<bool?>(
            label: texts.gamesSetupDoctor,
            detail: texts.gamesSetupDoctorDetail,
            value: mafia.doctor,
            options: [
              byPlayers,
              (true, texts.gamesSetupWith),
              (false, texts.gamesSetupWithout),
            ],
            onChanged: (value) {
              mafia.doctor = value;
              onChanged();
            },
          ),
          number(
            texts.gamesSetupNight,
            mafia.nightSecs,
            times(const [15, 20, 30, 45, 60, 90, 120], mafia.nightSecs),
            (n) => mafia.nightSecs = n!,
          ),
          number(texts.gamesSetupDay, mafia.daySecs, [
            byPlayers,
            ...times(const [
              30,
              60,
              90,
              120,
              180,
              240,
              300,
              420,
              600,
              900,
            ], mafia.daySecs),
          ], (n) => mafia.daySecs = n),
          number(
            texts.gamesSetupVote,
            mafia.voteSecs,
            times(const [15, 20, 30, 45, 60, 90, 120, 180], mafia.voteSecs),
            (n) => mafia.voteSecs = n!,
          ),
          toggle(
            texts.gamesSetupHush,
            texts.gamesSetupHushDetail,
            mafia.hush,
            (on) => mafia.hush = on,
          ),
        ],
        final WhoAmISetup who => [
          PickerRow<Deal>(
            label: texts.gamesSetupDeal,
            value: who.deal,
            options: [
              (Deal.players, texts.gamesSetupDealPlayers),
              (Deal.random, texts.gamesSetupDealRandom),
            ],
            onChanged: (deal) {
              who.deal = deal;
              onChanged();
            },
          ),
          if (who.deal == Deal.players)
            toggle(
              texts.gamesSetupOwnWords,
              texts.gamesSetupOwnWordsDetail,
              who.ownWords,
              (on) => who.ownWords = on,
            ),
          number(texts.gamesSetupTurn, who.turnSecs, [
            (null, texts.gamesSetupNoLimit),
            ...times(const [30, 45, 60, 90, 120, 180, 300, 600], who.turnSecs),
          ], (n) => who.turnSecs = n),
        ],
      },
    );
  }
}
