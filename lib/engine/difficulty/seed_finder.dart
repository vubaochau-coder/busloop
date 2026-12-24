import '../generator/difficulty_table.dart';
import '../generator/generated_level.dart';
import '../generator/level_generator.dart';
import '../level/level_spec.dart';
import 'every_order_check.dart';
import 'random_play.dart';

/// Finds the first seed whose level is rated right for its number (roadmap
/// 8.4, 9): random play wins within the range of the difficulty table, and
/// level 1 wins in every tap order.
final class SeedFinder {
  const SeedFinder({
    this.generator = const LevelGenerator(),
    this.randomPlay = const RandomPlay(),
    this.maxSeeds = 1500,
  });

  final LevelGenerator generator;
  final RandomPlay randomPlay;
  final int maxSeeds;

  /// The seed for [levelNumber], or null when none of the first [maxSeeds]
  /// fits.
  int? find(int levelNumber) {
    for (var seed = 0; seed < maxSeeds; seed++) {
      final generated = generator.generate(levelNumber, seed);
      if (generated != null && fits(levelNumber, generated)) return seed;
    }
    return null;
  }

  /// Whether [generated] is rated right for [levelNumber]. Locks and
  /// barriers are left out of the rating (roadmap 4.12): they come on top
  /// of the level, so a level keeps the seed it had before they existed.
  bool fits(int levelNumber, GeneratedLevel generated) {
    final params = DifficultyTable.paramsFor(levelNumber);
    final level = _withoutLocks(generated.level);
    final wins = randomPlay.wins(level, level.seed);
    final percent = wins * 100;
    if (percent < params.minWinPercent * randomPlay.plays) return false;
    if (percent > params.maxWinPercent * randomPlay.plays) return false;
    if (levelNumber > 1) return true;
    return const EveryOrderCheck().run(generated.level).losses == 0;
  }

  static LevelSpec _withoutLocks(LevelSpec level) {
    if (level.keys.isEmpty && level.barriers.isEmpty) return level;
    return LevelSpec(
      width: level.width,
      height: level.height,
      buses: [for (final bus in level.buses) bus.withLock(null)],
      columns: level.columns,
      bayCount: level.bayCount,
      seed: level.seed,
    );
  }
}
