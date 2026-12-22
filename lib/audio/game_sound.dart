/// The game's sounds (files in `assets/sounds/`, made by
/// `tools/generate_sounds.py`).
enum GameSound {
  /// A bus leaves the depot.
  tap('tap', voices: 2),

  /// A tap was refused.
  refused('refused'),

  /// A passenger boards: one pitch per step of a combo, lowest first.
  board0('board_0', voices: 2),
  board1('board_1', voices: 2),
  board2('board_2', voices: 2),
  board3('board_3', voices: 2),
  board4('board_4', voices: 2),
  board5('board_5', voices: 2),
  board6('board_6', voices: 2),
  board7('board_7', voices: 2),

  /// A bus is full and heads for the exit.
  full('full', voices: 2),

  /// The level is jammed.
  jam('jam'),

  /// The level is won.
  win('win'),

  /// A booster is used.
  booster('booster'),

  /// Coins are added.
  coin('coin'),

  /// A pixel button, toggle or row is tapped: a soft tick.
  click('click', voices: 2);

  const GameSound(this.file, {this.voices = 1});

  final String file;

  /// How many of this sound may overlap.
  final int voices;

  String get assetPath => 'sounds/$file.wav';

  /// The boarding sounds, lowest pitch first.
  static const boardSteps = [
    board0,
    board1,
    board2,
    board3,
    board4,
    board5,
    board6,
    board7,
  ];
}
