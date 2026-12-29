// Party games in a call, as the gateway speaks of them: the JSON of
// wisetalk_core::games, which says what everything means. The server is the
// master of every game and sends each person the whole of what they may see
// on every change.

enum GameKind {
  spy('spy', players: (min: 3, max: 12), minutes: (min: 6, max: 12)),
  mafia('mafia', players: (min: 5, max: 16), minutes: (min: 15, max: 40)),
  whoAmI('who_am_i', players: (min: 2, max: 10), minutes: (min: 10, max: 25));

  const GameKind(this.name, {required this.players, required this.minutes});

  /// As the server calls it.
  final String name;
  final ({int min, int max}) players;

  /// How long a round takes.
  final ({int min, int max}) minutes;

  /// `null` for a game this app does not know.
  static GameKind? of(Object? name) =>
      values.where((kind) => kind.name == name).firstOrNull;

  static List<GameKind> listOf(Object? names) => [
    for (final name in names as List<dynamic>? ?? const []) ?of(name),
  ];
}

/// One text for every language, or one per language.
class GameText {
  const GameText(this._all) : _by = const {};
  const GameText.by(this._by) : _all = null;

  factory GameText.fromJson(Object json) => json is String
      ? GameText(json)
      : GameText.by((json as Map<String, dynamic>).cast<String, String>());

  final String? _all;
  final Map<String, String> _by;

  /// In [language], by the web client's tag; else in English, else in the
  /// first there is.
  String into(String language) =>
      _all ?? _by[language] ?? _by['en'] ?? _by.values.firstOrNull ?? '';

  /// In every language, to search in.
  Iterable<String> get all => _all == null ? _by.values : [_all];
}

GameText? _text(Object? json) => json == null ? null : GameText.fromJson(json);

List<T> _list<T>(Object? json, T Function(Map<String, dynamic>) read) => [
  for (final one in json as List<dynamic>? ?? const [])
    read(one as Map<String, dynamic>),
];

List<String> _ids(Object? json) =>
    (json as List<dynamic>? ?? const []).cast<String>();

// --- What can be played ------------------------------------------------------

class PresetInfo {
  const PresetInfo({
    required this.id,
    required this.game,
    required this.name,
    required this.items,
    this.description,
    this.languages = const [],
    this.enabled = true,
  });

  factory PresetInfo.fromJson(Map<String, dynamic> json) => PresetInfo(
    id: json['id'] as String,
    game: GameKind.of(json['game']),
    name: GameText.fromJson(json['name'] as Object),
    items: json['items'] as int,
    description: _text(json['description']),
    languages: _ids(json['languages']),
    enabled: json['enabled'] as bool? ?? true,
  );

  final String id;
  final GameKind? game;
  final GameText name;

  /// How many words or characters.
  final int items;
  final GameText? description;

  /// Those all of its names are in; empty when they are the same everywhere.
  final List<String> languages;
  final bool enabled;

  /// Whether every word of [search] is in the name or the description, in any
  /// language.
  bool matches(String search) {
    final text = [...name.all, ...?description?.all].join('\n').toLowerCase();
    return search.toLowerCase().split(RegExp(r'\s+')).every(text.contains);
  }
}

/// A character of a preset, for the one who picks.
class PresetCharacter extends Character {
  const PresetCharacter({
    required super.name,
    super.hint,
    super.emoji,
    this.aliases = const [],
  });

  factory PresetCharacter.fromJson(Map<String, dynamic> json) =>
      PresetCharacter(
        name: GameText.fromJson(json['name'] as Object),
        hint: _text(json['hint']),
        emoji: json['emoji'] as String?,
        aliases: _ids(json['aliases']),
      );

  final List<String> aliases;
}

// --- Settings ----------------------------------------------------------------

/// What a game is played with. The launcher changes a [copy] in place.
sealed class GameSetup {
  GameSetup();

  factory GameSetup.of(GameKind kind, [String preset = '']) => switch (kind) {
    GameKind.spy => SpySetup(preset: preset),
    GameKind.mafia => MafiaSetup(),
    GameKind.whoAmI => WhoAmISetup(preset: preset),
  };

  static GameSetup? fromJson(Map<String, dynamic> json) =>
      switch (GameKind.of(json['game'])) {
        GameKind.spy => SpySetup(
          preset: json['preset'] as String,
          minutes: json['minutes'] as int?,
          spies: json['spies'] as int?,
          turnSecs: json['turn_secs'] as int?,
          wordsShown: json['words_shown'] as bool? ?? false,
        ),
        GameKind.mafia => MafiaSetup(
          mafia: json['mafia'] as int?,
          commissioner: json['commissioner'] as bool? ?? true,
          doctor: json['doctor'] as bool?,
          nightSecs: json['night_secs'] as int? ?? 30,
          daySecs: json['day_secs'] as int?,
          voteSecs: json['vote_secs'] as int? ?? 30,
          hush: json['hush'] as bool? ?? true,
        ),
        GameKind.whoAmI => WhoAmISetup(
          preset: json['preset'] as String,
          deal: json['deal'] == 'random' ? Deal.random : Deal.players,
          ownWords: json['own_words'] as bool? ?? false,
          turnSecs: json['turn_secs'] as int?,
        ),
        null => null,
      };

  GameKind get kind;
  Map<String, Object?> toJson();
  GameSetup copy() => fromJson(toJson())!;
}

/// A setup played with a preset.
abstract interface class PlayedWithPreset {
  abstract String preset;
}

class SpySetup extends GameSetup implements PlayedWithPreset {
  SpySetup({
    required this.preset,
    this.minutes,
    this.spies,
    this.turnSecs = 45,
    this.wordsShown = false,
  });

  @override
  String preset;

  /// `null` follows the number of players, here and below.
  int? minutes;
  int? spies;

  /// For one hint; `null` is as long as it takes.
  int? turnSecs;

  /// Everybody sees all the words of the theme.
  bool wordsShown;

  /// Fewer people than this would be left guessing against two.
  static const twoSpiesFit = 7;

  int spiesAmong(int players) =>
      players < twoSpiesFit ? 1 : spies ?? (players >= 9 ? 2 : 1);

  int minutesAmong(int players) =>
      minutes ?? (6 + (players - 3).clamp(0, 99) ~/ 2).clamp(6, 10);

  @override
  GameKind get kind => GameKind.spy;

  @override
  Map<String, Object?> toJson() => {
    'game': kind.name,
    'preset': preset,
    'minutes': minutes,
    'spies': spies,
    'turn_secs': turnSecs,
    'words_shown': wordsShown,
  };
}

class MafiaSetup extends GameSetup {
  MafiaSetup({
    this.mafia,
    this.commissioner = true,
    this.doctor,
    this.nightSecs = 30,
    this.daySecs,
    this.voteSecs = 30,
    this.hush = true,
  });

  int? mafia;
  bool commissioner;
  bool? doctor;
  int nightSecs;
  int? daySecs;
  int voteSecs;
  bool hush;

  int mafiaAmong(int players) {
    final most = ((players - 1) ~/ 2).clamp(1, 99);
    final usual = players <= 6
        ? 1
        : players <= 10
        ? 2
        : 3;
    return (mafia ?? usual).clamp(1, most);
  }

  bool doctorAmong(int players) => doctor ?? players >= 8;

  int daySecsFor(int alive) => daySecs ?? (alive * 30).clamp(120, 300);

  @override
  GameKind get kind => GameKind.mafia;

  @override
  Map<String, Object?> toJson() => {
    'game': kind.name,
    'mafia': mafia,
    'commissioner': commissioner,
    'doctor': doctor,
    'night_secs': nightSecs,
    'day_secs': daySecs,
    'vote_secs': voteSecs,
    'hush': hush,
  };
}

/// Who decides which character somebody gets.
enum Deal { players, random }

class WhoAmISetup extends GameSetup implements PlayedWithPreset {
  WhoAmISetup({
    required this.preset,
    this.deal = Deal.players,
    this.ownWords = false,
    this.turnSecs = 90,
  });

  @override
  String preset;
  Deal deal;
  bool ownWords;

  /// `null` is as long as it takes.
  int? turnSecs;

  @override
  GameKind get kind => GameKind.whoAmI;

  @override
  Map<String, Object?> toJson() => {
    'game': kind.name,
    'preset': preset,
    'deal': deal.name,
    'own_words': ownWords,
    'turn_secs': turnSecs,
  };
}

/// Longest character somebody writes themselves, and longest guess.
const ownWordsMaxChars = 60;

// --- The table ---------------------------------------------------------------

class Player {
  const Player({
    required this.id,
    required this.name,
    this.session,
    this.account,
    this.avatar,
    this.wins = 0,
    this.gone = false,
  });

  factory Player.fromJson(Map<String, dynamic> json) => Player(
    id: json['id'] as String,
    name: json['name'] as String,
    session: json['session'] as String?,
    account: json['account'] as String?,
    avatar: json['avatar'] as int?,
    wins: json['wins'] as int? ?? 0,
    gone: json['gone'] as bool? ?? false,
  );

  final String id;
  final String name;

  /// Their seat in the call; `null` while they are out of it and may come
  /// back.
  final String? session;
  final String? account;
  final int? avatar;
  final int wins;

  /// Gave up their seat in the middle of a round.
  final bool gone;

  bool get dropped => session == null && !gone;
}

/// A game in a channel as one person sees it.
class GameView {
  const GameView({
    required this.id,
    required this.revision,
    required this.setup,
    required this.players,
    required this.now,
    required this.stage,
    this.openedBy = '',
    this.round = 0,
    this.preset,
    this.you,
    this.deadline,
  });

  /// `null` for a game this app does not know.
  static GameView? fromJson(Map<String, dynamic> json) {
    final setup = GameSetup.fromJson(json['setup'] as Map<String, dynamic>);
    if (setup == null) return null;
    return GameView(
      id: json['id'] as String,
      revision: json['revision'] as int,
      openedBy: json['opened_by'] as String? ?? '',
      round: json['round'] as int? ?? 0,
      setup: setup,
      preset: json['preset'] == null
          ? null
          : PresetInfo.fromJson(json['preset'] as Map<String, dynamic>),
      players: _list(json['players'], Player.fromJson),
      you: json['you'] as String?,
      now: json['now'] as int,
      deadline: json['deadline'] as int?,
      stage: Stage.fromJson(json['stage'] as Map<String, dynamic>),
    );
  }

  final String id;
  final int revision;
  final String openedBy;

  /// 0 before the first round.
  final int round;
  final GameSetup setup;
  final PresetInfo? preset;
  final List<Player> players;

  /// My seat; `null` when I watch.
  final String? you;

  /// The server's clock when it sent this, Unix milliseconds.
  final int now;
  final int? deadline;
  final Stage stage;

  /// Whether the cards of the round are still secret.
  bool get running => switch (stage) {
    Lobby() ||
    SpyView(phase: SpyFinished()) ||
    MafiaView(phase: MafiaFinished()) ||
    WhoAmIView(phase: WhoAmIFinished()) => false,
    _ => true,
  };
}

/// The game goes on in a way this app does not know.
class _Unknown implements Exception {}

T _enum<T extends Enum>(List<T> values, Object? name) => values.firstWhere(
  (value) => value.name == name,
  orElse: () => throw _Unknown(),
);

sealed class Stage {
  const Stage();

  factory Stage.fromJson(Map<String, dynamic> json) {
    try {
      return switch (json['stage']) {
        'lobby' => Lobby(themes: _list(json['themes'], SpyTheme.fromJson)),
        'spy' => SpyView.fromJson(json),
        'mafia' => MafiaView.fromJson(json),
        'who_am_i' => WhoAmIView.fromJson(json),
        _ => throw _Unknown(),
      };
    } on _Unknown {
      return UnknownStage(hush: json['hush'] == true);
    }
  }

  /// My microphone stays off for now.
  bool get hush => false;
}

Type phaseOf(Stage stage) => switch (stage) {
  SpyView(:final phase) => phase.runtimeType,
  MafiaView(:final phase) => phase.runtimeType,
  WhoAmIView(:final phase) => phase.runtimeType,
  Lobby() || UnknownStage() => stage.runtimeType,
};

class Lobby extends Stage {
  const Lobby({this.themes = const []});

  /// To vote for, before a round of Spy.
  final List<SpyTheme> themes;
}

/// Something to play Spy with, and the ids of those who want it.
class SpyTheme {
  const SpyTheme(this.preset, this.votes);

  factory SpyTheme.fromJson(Map<String, dynamic> json) => SpyTheme(
    PresetInfo.fromJson(json['preset'] as Map<String, dynamic>),
    _ids(json['votes']),
  );

  final PresetInfo preset;
  final List<String> votes;
}

/// From a newer server: another phase, role or ending.
class UnknownStage extends Stage {
  const UnknownStage({this.hush = false});

  @override
  final bool hush;
}

/// [hidden] are the spies or the mafia, [town] everybody else.
enum Winner { town, hidden, nobody }

Map<String, dynamic> _phase(Map<String, dynamic> json) =>
    json['phase'] as Map<String, dynamic>;

// --- Spy ---------------------------------------------------------------------

sealed class SpyCard {
  const SpyCard();

  factory SpyCard.fromJson(Map<String, dynamic> json) => switch (json['card']) {
    'spy' => const TheSpy(),
    'word' => TheWord(Character.fromJson(json['word'] as Map<String, dynamic>)),
    _ => throw _Unknown(),
  };
}

class TheSpy extends SpyCard {
  const TheSpy();
}

class TheWord extends SpyCard {
  const TheWord(this.word);

  final Character word;
}

class SpyView extends Stage {
  const SpyView({
    required this.spies,
    required this.phase,
    this.card,
    this.words = const [],
    this.accused = const [],
  });

  factory SpyView.fromJson(Map<String, dynamic> json) => SpyView(
    spies: json['spies'] as int,
    card: json['card'] == null
        ? null
        : SpyCard.fromJson(json['card'] as Map<String, dynamic>),
    words: _list(json['words'], Character.fromJson),
    accused: _ids(json['accused']),
    phase: SpyPhase.fromJson(_phase(json)),
  );

  final int spies;

  /// `null` when I watch.
  final SpyCard? card;

  /// All the words of the theme, when the setup shows them.
  final List<Character> words;

  /// Who has used up their one accusation of the round.
  final List<String> accused;
  final SpyPhase phase;
}

sealed class SpyPhase {
  const SpyPhase();

  factory SpyPhase.fromJson(Map<String, dynamic> json) =>
      switch (json['phase']) {
        'hints' => SpyHints(
          turn: json['turn'] as String,
          circle: json['circle'] as int? ?? 1,
          turnEnds: json['turn_ends'] as int?,
        ),
        'accusation' => SpyAccusation(
          by: json['by'] as String,
          suspect: json['suspect'] as String,
          voted: _ids(json['voted']),
          yourVote: json['your_vote'] as bool?,
          clockLeft: json['clock_left'] as int,
        ),
        'judging' => SpyJudging(
          spy: json['spy'] as String,
          guess: json['guess'] as String,
          voted: _ids(json['voted']),
          yourVote: json['your_vote'] as bool?,
        ),
        'last_vote' => SpyLastVote(
          voted: _ids(json['voted']),
          yourVote: json['your_vote'] as String?,
        ),
        'finished' => SpyFinished(
          winner: _enum(Winner.values, json['winner']),
          why: SpyEnd.fromJson(json['why'] as Map<String, dynamic>),
          spies: _ids(json['spies']),
          word: Character.fromJson(json['word'] as Map<String, dynamic>),
        ),
        _ => throw _Unknown(),
      };
}

class SpyHints extends SpyPhase {
  const SpyHints({required this.turn, this.circle = 1, this.turnEnds});

  final String turn;

  /// 1 for the first time around the table.
  final int circle;

  /// When the turn goes on by itself, Unix milliseconds; the view's deadline
  /// ends all hints.
  final int? turnEnds;
}

class SpyAccusation extends SpyPhase {
  const SpyAccusation({
    required this.by,
    required this.suspect,
    required this.voted,
    required this.clockLeft,
    this.yourVote,
  });

  final String by;
  final String suspect;
  final List<String> voted;
  final bool? yourVote;

  /// What was left on the clock, in milliseconds.
  final int clockLeft;
}

/// The others decide whether [guess] is the word.
class SpyJudging extends SpyPhase {
  const SpyJudging({
    required this.spy,
    required this.guess,
    required this.voted,
    this.yourVote,
  });

  final String spy;
  final String guess;
  final List<String> voted;
  final bool? yourVote;
}

class SpyLastVote extends SpyPhase {
  const SpyLastVote({required this.voted, this.yourVote});

  final List<String> voted;

  /// A vote against nobody is only in [voted].
  final String? yourVote;
}

class SpyFinished extends SpyPhase {
  const SpyFinished({
    required this.winner,
    required this.why,
    required this.spies,
    required this.word,
  });

  final Winner winner;
  final SpyEnd why;
  final List<String> spies;
  final Character word;
}

sealed class SpyEnd {
  const SpyEnd();

  factory SpyEnd.fromJson(Map<String, dynamic> json) => switch (json['why']) {
    'convicted' => Convicted(json['player'] as String),
    'guessed' => Guessed(json['player'] as String, json['guess'] as String),
    'no_verdict' => const NoVerdict(),
    'called_off' => const CalledOff(),
    _ => throw _Unknown(),
  };
}

class Convicted extends SpyEnd {
  const Convicted(this.player);

  final String player;
}

class Guessed extends SpyEnd {
  const Guessed(this.player, this.guess);

  final String player;
  final String guess;
}

class NoVerdict extends SpyEnd {
  const NoVerdict();
}

class CalledOff extends SpyEnd {
  const CalledOff();
}

// --- Mafia -------------------------------------------------------------------

enum MafiaRole { civilian, mafia, commissioner, doctor }

/// [against] is `null` for a vote against nobody.
typedef Vote = ({String by, String? against});

List<Vote> _votes(Object? json) => _list(
  json,
  (vote) => (by: vote['by'] as String, against: vote['against'] as String?),
);

Map<String, MafiaRole> _roles(Object? json) => {
  for (final one in json as List<dynamic>)
    one['player'] as String: _enum(MafiaRole.values, one['role']),
};

enum Fall { killed, votedOut, left }

class Fallen {
  const Fallen({
    required this.player,
    required this.how,
    required this.day,
    this.role,
  });

  factory Fallen.fromJson(Map<String, dynamic> json) => Fallen(
    player: json['player'] as String,
    how: switch (json['how']) {
      'killed' => Fall.killed,
      'voted_out' => Fall.votedOut,
      'left' => Fall.left,
      _ => throw _Unknown(),
    },
    day: json['day'] as int,
    role: json['role'] == null ? null : _enum(MafiaRole.values, json['role']),
  );

  final String player;
  final Fall how;

  /// The night or the day it happened on, from 1.
  final int day;

  /// Of who was voted out and showed it, and of everybody at the end.
  final MafiaRole? role;
}

class MafiaView extends Stage {
  const MafiaView({
    required this.mafia,
    required this.commissioner,
    required this.doctor,
    required this.fallen,
    required this.phase,
    this.role,
    this.team = const [],
    this.yourPick,
    this.teamPicks = const [],
    this.checks = const {},
    this.notAgain,
    this.hush = false,
  });

  factory MafiaView.fromJson(Map<String, dynamic> json) => MafiaView(
    role: json['role'] == null ? null : _enum(MafiaRole.values, json['role']),
    team: _ids(json['team']),
    mafia: json['mafia'] as int,
    commissioner: json['commissioner'] as bool,
    doctor: json['doctor'] as bool,
    yourPick: json['your_pick'] as String?,
    teamPicks: _votes(json['team_picks']),
    checks: {
      for (final one in json['checks'] as List<dynamic>? ?? const [])
        one['player'] as String: one['mafia'] as bool,
    },
    notAgain: json['not_again'] as String?,
    fallen: _list(json['fallen'], Fallen.fromJson),
    hush: json['hush'] as bool? ?? false,
    phase: MafiaPhase.fromJson(_phase(json)),
  );

  /// `null` when I watch.
  final MafiaRole? role;

  /// The other mafiosi, for a mafioso.
  final List<String> team;

  /// How many mafiosi the round started with.
  final int mafia;

  /// Whether they were dealt.
  final bool commissioner;
  final bool doctor;

  /// Whom I chose tonight.
  final String? yourPick;

  /// Whom the mafia chooses tonight, for a mafioso.
  final List<Vote> teamPicks;

  /// Whom the commissioner has checked so far, in that order, and whether
  /// they are mafia.
  final Map<String, bool> checks;

  /// Whom the doctor may not visit tonight.
  final String? notAgain;
  final List<Fallen> fallen;

  @override
  final bool hush;
  final MafiaPhase phase;

  Fallen? fallenOf(String player) =>
      fallen.where((f) => f.player == player).firstOrNull;
}

sealed class MafiaPhase {
  const MafiaPhase();

  factory MafiaPhase.fromJson(Map<String, dynamic> json) =>
      switch (json['phase']) {
        'cards' => MafiaCards(_ids(json['ready'])),
        'night' => MafiaNight(
          json['day'] as int,
          meeting: json['meeting'] as bool? ?? false,
        ),
        'day' => MafiaDay(
          json['day'] as int,
          killed: json['killed'] as String?,
          ready: _ids(json['ready']),
        ),
        'vote' => MafiaVote(
          json['day'] as int,
          among: _ids(json['among']),
          voted: _ids(json['voted']),
          yourVote: json['your_vote'] as String?,
        ),
        'verdict' => MafiaVerdict(
          json['day'] as int,
          out: json['out'] as String?,
          votes: _votes(json['votes']),
          choosing: json['choosing'] as bool? ?? false,
          role: json['role'] == null
              ? null
              : _enum(MafiaRole.values, json['role']),
        ),
        'finished' => MafiaFinished(
          winner: _enum(Winner.values, json['winner']),
          roles: _roles(json['roles']),
        ),
        _ => throw _Unknown(),
      };
}

class MafiaCards extends MafiaPhase {
  const MafiaCards(this.ready);

  final List<String> ready;
}

class MafiaNight extends MafiaPhase {
  const MafiaNight(this.day, {this.meeting = false});

  final int day;

  /// The first night: the mafia meet and nobody dies.
  final bool meeting;
}

class MafiaDay extends MafiaPhase {
  const MafiaDay(this.day, {this.killed, this.ready = const []});

  final int day;

  /// Who did not wake up.
  final String? killed;

  /// Those done talking.
  final List<String> ready;
}

class MafiaVote extends MafiaPhase {
  const MafiaVote(
    this.day, {
    this.among = const [],
    this.voted = const [],
    this.yourVote,
  });

  final int day;

  /// After a tie the vote is held once more, among these alone.
  final List<String> among;
  final List<String> voted;

  /// A vote against nobody is only in [voted].
  final String? yourVote;
}

class MafiaVerdict extends MafiaPhase {
  const MafiaVerdict(
    this.day, {
    this.out,
    required this.votes,
    this.choosing = false,
    this.role,
  });

  final int day;
  final String? out;
  final List<Vote> votes;

  /// [out] has not decided yet whether to show their role.
  final bool choosing;

  /// What [out] was, once they have shown it.
  final MafiaRole? role;
}

class MafiaFinished extends MafiaPhase {
  const MafiaFinished({required this.winner, required this.roles});

  final Winner winner;

  /// By player.
  final Map<String, MafiaRole> roles;
}

// --- Who am I ----------------------------------------------------------------

/// A character or a word of a preset.
class Character {
  const Character({required this.name, this.hint, this.emoji});

  factory Character.fromJson(Map<String, dynamic> json) => Character(
    name: GameText.fromJson(json['name'] as Object),
    hint: _text(json['hint']),
    emoji: json['emoji'] as String?,
  );

  final GameText name;

  /// A line for those who don't know them.
  final GameText? hint;
  final String? emoji;
}

class Standing {
  const Standing({
    required this.player,
    required this.questions,
    this.place,
    this.gaveUp = false,
  });

  factory Standing.fromJson(Map<String, dynamic> json) => Standing(
    player: json['player'] as String,
    questions: json['questions'] as int,
    place: json['place'] as int?,
    gaveUp: json['gave_up'] as bool? ?? false,
  );

  final String player;

  /// Questions they have asked.
  final int questions;

  /// 1 for the first who guessed; `null` for who still asks or gave up.
  final int? place;
  final bool gaveUp;
}

enum Answer { yes, no, unsure }

class WhoAmIView extends Stage {
  const WhoAmIView({
    required this.characters,
    required this.standings,
    required this.phase,
  });

  factory WhoAmIView.fromJson(Map<String, dynamic> json) => WhoAmIView(
    characters: {
      for (final one in json['characters'] as List<dynamic>? ?? const [])
        one['player'] as String: Character.fromJson(
          one['character'] as Map<String, dynamic>,
        ),
    },
    standings: _list(json['standings'], Standing.fromJson),
    phase: WhoAmIPhase.fromJson(_phase(json)),
  );

  /// Those I may see, by player: never my own before I guess it.
  final Map<String, Character> characters;
  final List<Standing> standings;
  final WhoAmIPhase phase;
}

sealed class WhoAmIPhase {
  const WhoAmIPhase();

  factory WhoAmIPhase.fromJson(Map<String, dynamic> json) =>
      switch (json['phase']) {
        'choosing' => WhoAmIChoosing(
          ready: _ids(json['ready']),
          yourTarget: json['your_target'] as String?,
          yourChoice: json['your_choice'] == null
              ? null
              : Character.fromJson(json['your_choice'] as Map<String, dynamic>),
        ),
        'questions' => WhoAmIQuestions(
          turn: json['turn'] as String,
          answers: {
            for (final one in json['answers'] as List<dynamic>)
              one['by'] as String: _enum(Answer.values, one['answer']),
          },
          last: json['last'] == null
              ? null
              : LastAnswer.fromJson(json['last'] as Map<String, dynamic>),
          left: json['left'] as int?,
        ),
        'judging' => WhoAmIJudging(
          turn: json['turn'] as String,
          guess: json['guess'] as String,
          voted: _ids(json['voted']),
          yourVote: json['your_vote'] as bool?,
        ),
        'finished' => const WhoAmIFinished(),
        _ => throw _Unknown(),
      };
}

/// Everybody picks for one other player.
class WhoAmIChoosing extends WhoAmIPhase {
  const WhoAmIChoosing({required this.ready, this.yourTarget, this.yourChoice});

  final List<String> ready;
  final String? yourTarget;
  final Character? yourChoice;
}

class WhoAmIQuestions extends WhoAmIPhase {
  const WhoAmIQuestions({
    required this.turn,
    required this.answers,
    this.last,
    this.left,
  });

  final String turn;

  /// By player, in the order they came.
  final Map<String, Answer> answers;

  /// How the question before this one was answered.
  final LastAnswer? last;

  /// Everybody else has guessed: this many questions are left.
  final int? left;
}

/// The others decide whether [guess] counts.
class WhoAmIJudging extends WhoAmIPhase {
  const WhoAmIJudging({
    required this.turn,
    required this.guess,
    required this.voted,
    this.yourVote,
  });

  final String turn;
  final String guess;
  final List<String> voted;
  final bool? yourVote;
}

class WhoAmIFinished extends WhoAmIPhase {
  const WhoAmIFinished();
}

class LastAnswer {
  const LastAnswer({required this.player, required this.answer, this.guess});

  factory LastAnswer.fromJson(Map<String, dynamic> json) => LastAnswer(
    player: json['player'] as String,
    answer: _enum(Answer.values, json['answer']),
    guess: json['guess'] as String?,
  );

  final String player;
  final Answer answer;

  /// It was a guess, and [answer] says whether it was right.
  final String? guess;
}

// --- What a person does ------------------------------------------------------

/// Refused by the server when it is not theirs to do now.
class GameAction {
  const GameAction._(this.json);

  final Map<String, Object?> json;

  // For who may manage the channel.
  GameAction.open(GameSetup setup)
    : this._({'do': 'open', 'setup': setup.toJson()});
  GameAction.change(GameSetup setup)
    : this._({'do': 'change', 'setup': setup.toJson()});
  static const start = GameAction._({'do': 'start'});

  /// Ends the phase now instead of at its deadline.
  static const next = GameAction._({'do': 'next'});
  static const again = GameAction._({'do': 'again'});
  GameAction.remove(String player) : this._({'do': 'remove', 'player': player});
  static const close = GameAction._({'do': 'close'});

  static const join = GameAction._({'do': 'join'});
  static const leave = GameAction._({'do': 'leave'});

  // For players.
  static const ready = GameAction._({'do': 'ready'});

  /// `null` takes the vote back.
  GameAction.voteTheme(String? preset)
    : this._({'do': 'vote_theme', 'preset': preset});
  GameAction.accuse(String player) : this._({'do': 'accuse', 'player': player});
  GameAction.agree({required bool yes}) : this._({'do': 'agree', 'yes': yes});

  /// `null` is a vote for nobody.
  GameAction.voteOut(String? player)
    : this._({'do': 'vote_out', 'player': player});
  GameAction.pick(String player) : this._({'do': 'pick', 'player': player});
  GameAction.reveal({required bool yes}) : this._({'do': 'reveal', 'yes': yes});

  /// By its index in the preset, see `GameTable.characters`.
  GameAction.choose(int character)
    : this._({'do': 'choose', 'character': character});
  GameAction.chooseWords(String words)
    : this._({'do': 'choose', 'words': words});
  GameAction.answer(Answer answer)
    : this._({'do': 'answer', 'answer': answer.name});
  GameAction.guess(String text) : this._({'do': 'guess', 'text': text});

  /// [turn] is whose it is as I see it: the next one must not lose theirs.
  GameAction.pass(String turn) : this._({'do': 'pass', 'player': turn});
  static const giveUp = GameAction._({'do': 'give_up'});
}
