// Words of the games that take more than one message to make.

import '../../data/games.dart';
import '../../data/language.dart';
import '../../l10n/app_localizations.dart';

extension GameWords on AppLocalizations {
  /// The language of these texts by the web client's tag, as presets have it.
  String get _tag => switch (localeName) {
    'zh_Hant' || 'zh' => 'zh-Hant',
    'pt' => 'pt-BR',
    _ => localeName,
  };

  /// A preset's text in the person's language.
  String say(GameText text) => text.into(_tag);

  String gameName(GameKind game) => switch (game) {
    GameKind.spy => gamesSpy,
    GameKind.mafia => gamesMafia,
    GameKind.whoAmI => gamesWhoAmI,
  };

  String gameAbout(GameKind game) => switch (game) {
    GameKind.spy => gamesSpyAbout,
    GameKind.mafia => gamesMafiaAbout,
    GameKind.whoAmI => gamesWhoAmIAbout,
  };

  /// The rules of a game, a paragraph each.
  List<String> gameRules(GameKind game) => switch (game) {
    GameKind.spy => [
      gamesRulesSpy1,
      gamesRulesSpy2,
      gamesRulesSpy3,
      gamesRulesSpy4,
    ],
    GameKind.mafia => [
      gamesRulesMafia1,
      gamesRulesMafia2,
      gamesRulesMafia3,
      gamesRulesMafia4,
    ],
    GameKind.whoAmI => [
      gamesRulesWhoAmI1,
      gamesRulesWhoAmI2,
      gamesRulesWhoAmI3,
      gamesRulesWhoAmI4,
    ],
  };

  /// "2 minutes", "90 seconds".
  String duration(int seconds) => seconds >= 60 && seconds % 60 == 0
      ? gamesMinutes(seconds ~/ 60)
      : gamesSeconds(seconds);

  String presetItems(PresetInfo preset) => preset.game == GameKind.spy
      ? gamesWords(preset.items)
      : gamesCharacters(preset.items);

  /// How many words or characters there are, and in which languages.
  String presetFacts(PresetInfo preset) => [
    presetItems(preset),
    if (preset.languages.length == languages.length)
      gamesPresetEverywhere
    else if (preset.languages.isNotEmpty)
      [for (final tag in preset.languages) languages[tag] ?? tag].join(', '),
  ].join(' · ');

  /// What whoever runs the game can go on to before the time; `null` where the
  /// server refuses: a manager who plays could cut the others off.
  String? skipOf(Stage stage) => switch (stage) {
    SpyView(phase: SpyHints()) || MafiaView(phase: MafiaDay()) => gamesSkipVote,
    MafiaView(phase: MafiaVerdict(out: _?)) => gamesSkipWord,
    MafiaView(phase: MafiaCards() || MafiaVerdict()) => gamesSkipNight,
    WhoAmIView(phase: WhoAmIChoosing()) => gamesSkipQuestions,
    WhoAmIView(phase: WhoAmIQuestions()) => gamesSkipQuestion,
    _ => null,
  };

  /// What a setup comes to with this many players, a line each.
  List<String> setupFacts(GameSetup setup, int players) => switch (setup) {
    SpySetup() => [
      gamesFactsSpies(setup.spiesAmong(players)),
      gamesFactsHints(duration(setup.minutesAmong(players) * 60)),
      if (setup.turnSecs case final secs?) gamesFactsHint(duration(secs)),
      if (setup.wordsShown) gamesFactsWords,
    ],
    MafiaSetup() => [
      gamesFactsMafia(setup.mafiaAmong(players)),
      if (setup.commissioner) gamesFactsCommissioner,
      if (setup.doctorAmong(players)) gamesFactsDoctor,
      gamesFactsNight(duration(setup.nightSecs)),
      if (setup.hush) gamesFactsHush,
    ],
    WhoAmISetup() => [
      switch (setup.deal) {
        Deal.players => gamesFactsDealPlayers,
        Deal.random => gamesFactsDealRandom,
      },
      switch (setup.turnSecs) {
        final secs? => gamesFactsTurn(duration(secs)),
        null => gamesFactsNoLimit,
      },
    ],
  };
}

/// `1:05`.
String clock(int seconds) =>
    '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
