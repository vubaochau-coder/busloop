import '../solver/solver.dart';
import 'level_generator.dart';

/// Finds the first seed of a level number that the solver can win
/// (roadmap 8.4): seeds 0, 1, 2… are tried in order, so the answer is the
/// same on every machine.
final class SeedFinder {
  const SeedFinder({
    this.generator = const LevelGenerator(),
    this.nodeBudget = 400,
    this.maxAttempts = 60,
  });

  final LevelGenerator generator;

  /// Solver nodes allowed per seed.
  final int nodeBudget;

  /// Seeds tried before giving up.
  final int maxAttempts;

  /// The first winnable seed of [levelNumber], or `null`.
  int? find(int levelNumber) {
    for (var seed = 0; seed < maxAttempts; seed++) {
      final spec = generator.build(levelNumber, seed);
      if (Solver(nodeBudget: nodeBudget).solve(spec) != null) return seed;
    }
    return null;
  }
}
