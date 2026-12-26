import '../difficulty/lock_trap_check.dart';
import '../difficulty/solution_check.dart';
import '../level/level_spec.dart';
import '../math/rng.dart';
import '../model/key_spot.dart';
import '../model/lock_kind.dart';
import '../rules/board.dart';
import '../rules/board_event.dart';
import '../rules/tap_result.dart';
import 'generated_level.dart';

/// Locks buses of a built level (roadmap 4.12). Each key goes to a
/// passenger who boards, in the reference solution, before the solution
/// taps the bus it opens, so the solution still wins and the level keeps
/// its lot, columns and seed. A lock that can trap the player is not
/// placed (roadmap 8.4).
final class LockPlacer {
  const LockPlacer({this.trapCheck = const LockTrapCheck()});

  /// Key holders tried for each bus.
  static const int holderTries = 4;

  final LockTrapCheck trapCheck;

  /// [generated] with up to [count] locked buses, chosen with [rng]; as it
  /// was when no bus fits.
  GeneratedLevel place(GeneratedLevel generated, int count, Rng rng) {
    if (count == 0) return generated;
    final taps = generated.solution;
    final before = _boardedBefore(generated.level, taps);
    if (before == null) return generated;
    // Skip the first quarter of the solution: a lock there would open
    // almost at once.
    final candidates = [
      for (var t = taps.length ~/ 4; t < taps.length; t++)
        if (before[t].isNotEmpty && !_isHidden(generated.level, taps[t])) t,
    ];
    rng.shuffle(candidates);
    var level = generated.level;
    for (final t in candidates) {
      if (level.keys.length == count) break;
      level = _lock(level, taps, t, before[t], rng) ?? level;
    }
    return GeneratedLevel(level: level, solution: taps);
  }

  /// [level] with the bus of tap [t] locked and its key given to one of
  /// [boarded]; null when every holder tried makes a trap.
  LevelSpec? _lock(
    LevelSpec level,
    List<int> taps,
    int t,
    List<(int, int)> boarded,
    Rng rng,
  ) {
    for (final spot in _holders(boarded, level.keys, rng)) {
      final locked = _withLock(level, taps[t], spot);
      if (!const SolutionCheck().wins(locked, taps)) continue;
      if (!trapCheck.traps(locked)) return locked;
    }
    return null;
  }

  LevelSpec _withLock(LevelSpec level, int busId, (int, int) spot) {
    final lock = LockKind.values[level.keys.length];
    return LevelSpec(
      width: level.width,
      height: level.height,
      buses: [
        for (final bus in level.buses)
          bus.id == busId ? bus.withLock(lock) : bus,
      ],
      columns: level.columns,
      bayCount: level.bayCount,
      seed: level.seed,
      keys: [
        ...level.keys,
        KeySpot(column: spot.$1, row: spot.$2, lock: lock),
      ],
    );
  }

  /// Up to [holderTries] passengers of [boarded] holding no key yet,
  /// those who do not start at the curb first, so the key is not used at
  /// once.
  Iterable<(int, int)> _holders(
    List<(int, int)> boarded,
    List<KeySpot> keys,
    Rng rng,
  ) {
    final free = [
      for (final spot in boarded)
        if (!keys.any((key) => key.column == spot.$1 && key.row == spot.$2))
          spot,
    ];
    rng.shuffle(free);
    return [
      ...free.where((spot) => spot.$2 > 0),
      ...free.where((spot) => spot.$2 == 0),
    ].take(holderTries);
  }

  bool _isHidden(LevelSpec level, int busId) =>
      level.buses.any((bus) => bus.id == busId && bus.hidden);

  /// For each tap of [taps], the passengers (column, row from the curb at
  /// the start) who got on before it; null when the taps do not play out.
  List<List<(int, int)>>? _boardedBefore(LevelSpec level, List<int> taps) {
    final board = Board.fromLevel(level);
    final gone = List.filled(level.columns.length, 0);
    final boarded = <(int, int)>[];
    final result = <List<(int, int)>>[];
    for (final busId in taps) {
      result.add(List.of(boarded));
      final tap = board.tapBus(busId);
      if (tap is! TapAccepted) return null;
      for (final event in tap.events) {
        if (event is PassengerBoarded) {
          boarded.add((event.column, gone[event.column]++));
        }
      }
    }
    return result;
  }
}
