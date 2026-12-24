import '../level/level_spec.dart';
import '../rules/board.dart';
import '../rules/board_status.dart';
import 'order_count.dart';

/// Plays every possible tap order of a small level (roadmap 8.4: level 1
/// must be won however the player taps).
final class EveryOrderCheck {
  const EveryOrderCheck();

  OrderCount run(LevelSpec level) {
    var orders = 0;
    var losses = 0;
    void visit(Board board) {
      if (board.status != BoardStatus.playing) {
        orders++;
        if (board.status != BoardStatus.won) losses++;
        return;
      }
      final free = board.lot.tappableBuses;
      if (free.isEmpty) {
        orders++;
        losses++;
        return;
      }
      for (final bus in free) {
        visit(board.copy()..tapBus(bus.id));
      }
    }

    visit(Board.fromLevel(level));
    return OrderCount(orders: orders, losses: losses);
  }
}
