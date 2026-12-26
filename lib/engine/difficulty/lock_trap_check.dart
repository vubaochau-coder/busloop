import '../level/level_spec.dart';
import '../math/rng.dart';
import '../model/bus.dart';
import '../model/station.dart';
import '../rules/board.dart';
import '../rules/board_status.dart';
import '../rules/jam_cause.dart';

/// Whether some lock or barrier of a board is still closed.
typedef _Closed = bool Function(Board board);

/// Looks for lock traps (roadmap 8.4): tap orders that leave the level
/// stuck with a bay still empty, because the holder of a key or card can
/// only board a bus kept in by that same lock or barrier.
final class LockTrapCheck {
  const LockTrapCheck({this.plays = 60, this.stubbornPlays = 24});

  /// Plays that tap at random.
  final int plays;

  /// Plays for each lock and barrier that tap at random but leave it
  /// closed as long as they can: they find the traps random taps miss.
  final int stubbornPlays;

  /// Whether one of the plays of [level] ends in a lock trap. Every bay is
  /// open: a tap order that is stuck behind a lock with fewer bays is
  /// stuck in the same way with all of them.
  bool traps(LevelSpec level) {
    final start = Board.fromLevel(_withAllBays(level));
    final rng = Rng(Rng.mul32((level.seed + 1) & 0xFFFFFFFF, 0x165667B1));
    for (var i = 0; i < plays; i++) {
      if (_trapped(start.copy(), null, rng)) return true;
    }
    final targets = <_Closed>[
      for (final key in level.keys)
        (board) => board.lot.lockedWith(key.lock) != null,
      for (final card in level.cards)
        (board) => board.lot.barriers.any((other) => other.lock == card.lock),
    ];
    for (var i = 0; i < stubbornPlays; i++) {
      for (final target in targets) {
        if (_trapped(start.copy(), target, rng)) return true;
      }
    }
    return false;
  }

  /// Plays [board] to its end, keeping [target] closed while it can.
  bool _trapped(Board board, _Closed? target, Rng rng) {
    while (board.status == BoardStatus.playing) {
      board.tapBus(_pick(board, target, rng).id);
    }
    final cause = board.jamCause;
    return cause == JamCause.locked || cause == JamCause.barred;
  }

  /// A random bus that can go, one that leaves [target] closed if any.
  Bus _pick(Board board, _Closed? target, Rng rng) {
    final free = board.lot.tappableBuses;
    if (target == null || !target(board)) return free[rng.nextInt(free.length)];
    rng.shuffle(free);
    for (final bus in free) {
      if (target(board.copy()..tapBus(bus.id))) return bus;
    }
    return free.first;
  }

  static LevelSpec _withAllBays(LevelSpec level) => LevelSpec(
    width: level.width,
    height: level.height,
    buses: level.buses,
    columns: level.columns,
    bayCount: Station.maxBays,
    seed: level.seed,
    keys: level.keys,
    barriers: level.barriers,
    cards: level.cards,
  );
}
