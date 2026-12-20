import '../level/level_spec.dart';
import '../math/rng.dart';
import '../model/bus.dart';
import '../model/bus_color.dart';
import '../model/lot.dart';
import '../difficulty/solution_check.dart';
import 'column_builder.dart';
import 'difficulty_table.dart';
import 'generated_level.dart';
import 'generator_params.dart';
import 'lot_builder.dart';
import 'reference_solution.dart';

/// Builds level N from `(N, version, seed)` (roadmap 8). The same input
/// always gives the same level, on every device.
final class LevelGenerator {
  const LevelGenerator({this.maxAttempts = 400});

  /// Bump to change the levels from some level number on; released levels
  /// keep the code of their version (roadmap 8.5).
  static const int version = 1;

  /// Lot attempts per seed before giving up on it.
  final int maxAttempts;

  /// The level for [levelNumber] and [seed], or null when no attempt gave a
  /// level whose reference solution wins in the engine.
  GeneratedLevel? generate(int levelNumber, int seed) {
    final params = DifficultyTable.paramsFor(levelNumber);
    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      final rng = Rng(_mix(levelNumber, seed, attempt));
      final level = _attempt(params, seed, rng);
      if (level != null) return level;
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
