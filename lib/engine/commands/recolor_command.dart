import '../math/rng.dart';
import '../model/bus.dart';
import '../model/bus_color.dart';
import '../rules/board.dart';
import '../rules/board_event.dart';
import '../rules/board_status.dart';

/// Booster Recolor: swaps colors between buses in the lot, only between
/// buses of the same length so each color keeps its seats (roadmap 4.7).
/// Seeded by the level seed and the use count, so it stays deterministic.
abstract final class RecolorCommand {
  static bool canApply(Board board) =>
      board.status != BoardStatus.won && board.lot.buses.length >= 2;

  static List<BoardEvent> apply(Board board) {
    if (!canApply(board)) throw StateError('Recolor needs two buses');
    final rng = Rng(
      Rng.mul32(board.seed + 1, 0x9E3779B1) ^
          Rng.mul32(board.recolorCount + 1, 0x85EBCA6B),
    );
    board.recolorCount++;
    for (final length in const [2, 3]) {
      final group = [
        for (final bus in board.lot.buses)
          if (bus.length == length) bus,
      ];
      final colors = <BusColor>[for (final bus in group) bus.color];
      rng.shuffle(colors);
      for (var i = 0; i < group.length; i++) {
        board.lot.replace(group[i].withColor(colors[i]));
      }
    }
    return [BusesRecolored(List<Bus>.of(board.lot.buses))];
  }
}
