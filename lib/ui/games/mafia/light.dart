import 'package:flutter/material.dart';

import '../../../data/games.dart';

enum Light {
  dusk(Color(0xFFF6DACB), Color(0xFF372C47)),
  night(Color(0xFF161931), Color(0xFF161931)),
  dawn(Color(0xFFFDEADD), Color(0xFF3B3552)),
  day(Color(0xFFE2EEF8), Color(0xFF28344F));

  const Light(this._light, this._dark);

  final Color _light;
  final Color _dark;

  /// What everybody sits against.
  Color sky(Brightness brightness) =>
      brightness == Brightness.dark ? _dark : _light;
}

/// The time of day a phase is played at. At night the whole stage goes dark,
/// in both schemes. [risen]: the news of the morning is out, and the talk
/// goes on in broad daylight.
Light lightOf(MafiaView view, {bool risen = false}) => switch (view.phase) {
  MafiaNight() => Light.night,
  MafiaDay() => risen ? Light.day : Light.dawn,
  MafiaCards() || MafiaVote() || MafiaVerdict() => Light.dusk,
  // The sun rises over whoever is left to see it.
  MafiaFinished(:final winner) => switch (winner) {
    Winner.town => Light.day,
    Winner.hidden => Light.night,
    Winner.nobody => Light.dusk,
  },
};
