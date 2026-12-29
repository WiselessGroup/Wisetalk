// A line of Howly in pieces to be read one after another, the web client's
// lib/games/howly/captions.ts.

/// What fits beside her on a phone without taking room from the game.
const _fits = 70;

/// Whole sentences, short ones together and long ones in two at a comma.
List<String> captionsOf(String text) {
  final parts = <String>[];
  final sentences = text
      .split(RegExp(r'(?<=[.!?])\s+|(?<=[。！？])'))
      .where((s) => s.isNotEmpty);
  for (final sentence in sentences.expand(_halves)) {
    final last = parts.lastOrNull;
    final joined = last == null
        ? null
        : '$last${_isWide(last.runes.last) ? '' : ' '}$sentence';
    if (joined != null && widthOf(joined) <= _fits) {
      parts.last = joined;
    } else {
      parts.add(sentence);
    }
  }
  return parts;
}

List<String> _halves(String sentence) {
  final cuts = [
    for (final match in RegExp(
      r'(?<=[,:;])\s+|(?<=[，、：；])',
    ).allMatches(sentence))
      if (match.end < sentence.length) match.end,
  ];
  if (widthOf(sentence) <= _fits || cuts.isEmpty) return [sentence];
  final middle = sentence.length / 2;
  final cut = cuts.reduce(
    (best, at) => (at - middle).abs() < (best - middle).abs() ? at : best,
  );
  return [sentence.substring(0, cut).trimRight(), sentence.substring(cut)];
}

bool _isWide(int letter) => letter > 0x2e80;

/// In letters of a Latin alphabet: a Chinese or a Japanese one takes the room
/// and the time of two.
int widthOf(String text) =>
    text.runes.fold(0, (sum, letter) => sum + (_isWide(letter) ? 2 : 1));

/// Long enough to read it without hurry, in milliseconds.
int readingTime(String text) => 1200 + widthOf(text) * 55;
