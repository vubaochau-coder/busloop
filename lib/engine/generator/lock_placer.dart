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
/// its lot, columns and seed.
final class LockPlacer {
  const LockPlacer();

  /// [generated] with up to [count] locked buses, chosen with [rng]; as it
  /// was when no bus fits.
  GeneratedLevel place(GeneratedLevel generated, int count, Rng rng) {
    if (count == 0) return generated;
    final level = generated.level;
    final before = _boardedBefore(level, generated.solution);
    if (before == null) return generated;
    final taps = generated.solution;
    // Skip the first quarter of the solution: a lock there would open
    // almost at once.
    final candidates = [
      for (var t = taps.length ~/ 4; t < taps.length; t++)
        if (before[t].isNotEmpty && !_isHidden(level, taps[t])) t,
    ];
    rng.shuffle(candidates);
    final locks = <int, LockKind>{};
    final keys = <KeySpot>[];
    for (final t in candidates) {
      if (keys.length == count) break;
      final spot = _holder(before[t], keys, rng);
      if (spot == null) continue;
      final lock = LockKind.values[keys.length];
      locks[taps[t]] = lock;
      keys.add(KeySpot(column: spot.$1, row: spot.$2, lock: lock));
    }
    if (keys.isEmpty) return generated;
    final locked = LevelSpec(
      width: level.width,
      height: level.height,
      buses: [
        for (final bus in level.buses)
          locks.containsKey(bus.id) ? bus.withLock(locks[bus.id]) : bus,
      ],
      columns: level.columns,
      bayCount: level.bayCount,
      seed: level.seed,
      keys: keys,
    );
    if (!const SolutionCheck().wins(locked, generated.solution)) {
      return generated;
    }
    return GeneratedLevel(level: locked, solution: generated.solution);
  }

  /// A passenger of [boarded] holding no key yet, preferring one who does
  /// not start at the curb, so the key is not used at once.
  (int, int)? _holder(List<(int, int)> boarded, List<KeySpot> keys, Rng rng) {
    bool free((int, int) spot) =>
        !keys.any((key) => key.column == spot.$1 && key.row == spot.$2);
    final back = [
      for (final spot in boarded)
        if (spot.$2 > 0 && free(spot)) spot,
    ];
    final any = back.isNotEmpty ? back : boarded.where(free).toList();
    if (any.isEmpty) return null;
    return any[rng.nextInt(any.length)];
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
