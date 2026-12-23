/// Words the scene draws over the game, in the player's language (the
/// screen fills them from the app texts; the game has no translations).
final class LotTexts {
  const LotTexts({
    required this.full,
    required this.stationFull,
    required this.roadFull,
    required this.combo,
  });

  /// English, until the screen passes its own.
  static String _comboEnglish(int count) => 'COMBO x$count!';
  static const english = LotTexts(
    full: 'FULL!',
    stationFull: 'Station full!',
    roadFull: 'Road full!',
    combo: _comboEnglish,
  );

  /// Over a bus that just filled up.
  final String full;

  /// When a tapped bus finds every bay taken.
  final String stationFull;

  /// When a tapped bus finds as many buses waiting on the road as there
  /// are bays.
  final String roadFull;

  /// When [count] buses fill up from one tap.
  final String Function(int count) combo;
}
