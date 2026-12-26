import '../level/level_spec.dart';
import '../math/rng.dart';
import '../model/bus.dart';
import '../model/bus_color.dart';
import '../model/lot.dart';
import '../difficulty/solution_check.dart';
import 'barrier_placer.dart';
import 'column_builder.dart';
import 'difficulty_table.dart';
import 'generated_level.dart';
import 'generator_params.dart';
import 'lock_placer.dart';
import 'lot_builder.dart';
import 'reference_solution.dart';

/// Builds level N from `(N, version, seed)` (roadmap 8). The same input
/// always gives the same level, on every device.
final class LevelGenerator {
  const LevelGenerator({this.maxAttempts = 400});

  /// Bump to change the levels from some level number on; released levels
  /// keep the code of their version (roadmap 8.5). Version 2 adds hidden
  /// buses from level 30 and leaves levels 1–29 as version 1 built them.
  /// Version 3 adds locked buses from level 35 (roadmap 4.12) and leaves
  /// levels without locks as version 2 built them. Version 4 adds
  /// barriers from level 40 and leaves levels without barriers as version
  /// 3 built them. Version 5 leaves out locks and barriers that can trap
  /// the player (roadmap 8.4) and leaves levels 1–34 as version 4 built
  /// them.
  static const int version = 5;

  /// Lot attempts per seed before giving up on it.
  final int maxAttempts;

  /// The level for [levelNumber] and [seed], or null when no attempt gave a
  /// level whose reference solution wins in the engine.
  GeneratedLevel? generate(int levelNumber, int seed) {
    final params = DifficultyTable.paramsFor(levelNumber);
    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      final rng = Rng(_mix(levelNumber, seed, attempt));
      final level = _attempt(params, seed, rng);
      if (level != null) {
        final hidden = _hide(
          level,
          params.hiddenCount,
          _mix(levelNumber, seed, -1),
        );
        final lockRng = Rng(_mix(levelNumber, seed, -2));
        final locks = DifficultyTable.lockCountFor(levelNumber, lockRng);
        final locked = const LockPlacer().place(hidden, locks, lockRng);
        final barrierRng = Rng(_mix(levelNumber, seed, -3));
        final barriers = DifficultyTable.barrierCountFor(
          levelNumber,
          barrierRng,
        );
        return const BarrierPlacer().place(locked, barriers, barrierRng);
      }
    }
    return null;
  }

  GeneratedLevel? _attempt(GeneratorParams params, int seed, Rng rng) {
    final placed = const LotBuilder().build(params, rng);
    if (placed == null) return null;
    final buses = _paint(placed, params.colorCount, rng);
    final lot = Lot(width: params.width, height: params.height, buses: buses);
    final solution = ReferenceSolution.simulate(lot, params.conc, rng);
    final level = LevelSpec(
      width: params.width,
      height: params.height,
      buses: buses,
      columns: const ColumnBuilder().build(
        solution.boardings,
        params.columnCount,
        rng,
      ),
      bayCount: params.bayCount,
      seed: seed,
    );
    if (!const SolutionCheck().wins(level, solution.taps)) return null;
    return GeneratedLevel(level: level, solution: solution.taps);
  }

  /// Hides [count] buses blocked at the start (roadmap 4.11). Its own
  /// random numbers, drawn after the level is built, keep the rest of the
  /// level as it was without hidden buses. Play does not change: only
  /// what the player sees.
  GeneratedLevel _hide(GeneratedLevel generated, int count, int seed) {
    if (count == 0) return generated;
    final level = generated.level;
    final lot = Lot(
      width: level.width,
      height: level.height,
      buses: level.buses,
    );
    final blocked = [
      for (final bus in level.buses)
        if (lot.blockerOf(bus) != null) bus.id,
    ];
    Rng(seed).shuffle(blocked);
    final hidden = blocked.take(count).toSet();
    return GeneratedLevel(
      level: LevelSpec(
        width: level.width,
        height: level.height,
        buses: [
          for (final bus in level.buses)
            hidden.contains(bus.id) ? bus.asHidden() : bus,
        ],
        columns: level.columns,
        bayCount: level.bayCount,
        seed: level.seed,
      ),
      solution: generated.solution,
    );
  }

  /// Bus `i` gets color `i mod k`, then the colors are shuffled (roadmap 8.2).
  List<Bus> _paint(List<Bus> buses, int colorCount, Rng rng) {
    final colors = [
      for (var i = 0; i < buses.length; i++) BusColor.values[i % colorCount],
    ];
    rng.shuffle(colors);
    return [
      for (var i = 0; i < buses.length; i++) buses[i].withColor(colors[i]),
    ];
  }

  static int _mix(int levelNumber, int seed, int attempt) =>
      Rng.mul32(levelNumber & 0xFFFFFFFF, 0x9E3779B1) ^
      Rng.mul32((seed + 1) & 0xFFFFFFFF, 0x85EBCA6B) ^
      Rng.mul32(attempt + 1, 0xC2B2AE35);
}
