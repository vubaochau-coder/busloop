import '../generator/level_generator.dart';
import '../generator/seed_finder.dart';
import 'level_spec.dart';
import 'seed_list.dart';

/// Where level N comes from (roadmap 8.5): a level drawn by hand if there is
/// one, else the generator with the checked seed, else (past the seed list)
/// the generator with a seed found now by the solver.
final class LevelSource {
  const LevelSource({
    required this.seeds,
    this.handmade = const {},
    this.generator = const LevelGenerator(),
  });

  final SeedList seeds;

  /// Levels drawn by hand, by level number.
  final Map<int, LevelSpec> handmade;

  final LevelGenerator generator;

  /// Level [levelNumber]. Past the seed list this runs the solver, which
  /// can take a few seconds: call it off the UI thread.
  LevelSpec specFor(int levelNumber) {
    final drawn = handmade[levelNumber];
    if (drawn != null) return drawn;
    final seed =
        seeds.seedOf(levelNumber) ??
        SeedFinder(generator: generator).find(levelNumber) ??
        0;
    return generator.build(levelNumber, seed);
  }
}
