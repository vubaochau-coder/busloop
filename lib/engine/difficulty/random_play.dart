import '../level/level_spec.dart';
import '../math/rng.dart';
import '../rules/board.dart';
import '../rules/board_status.dart';

/// Rates a level by playing it at random (roadmap 8.4): each tap picks one
/// of the buses that can drive out and are not locked, uniformly, until the level is won or
/// jammed.
final class RandomPlay {
  const RandomPlay({this.plays = 300});

  final int plays;

  /// Wins out of [plays], with random numbers from [seed].
  int wins(LevelSpec level, int seed) {
    final rng = Rng(Rng.mul32((seed + 1) & 0xFFFFFFFF, 0x27D4EB2F));
    var wins = 0;
    for (var i = 0; i < plays; i++) {
      if (_playOnce(Board.fromLevel(level), rng)) wins++;
    }
    return wins;
  }

  bool _playOnce(Board board, Rng rng) {
    while (board.status == BoardStatus.playing) {
      final free = board.lot.tappableBuses;
      if (free.isEmpty) return false;
      board.tapBus(free[rng.nextInt(free.length)].id);
    }
    return board.status == BoardStatus.won;
  }
}
