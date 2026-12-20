import '../difficulty/seed_finder.dart';
import '../generator/level_generator.dart';
import 'level_spec.dart';
import 'seed_list.dart';

/// The level of every number (roadmap 8.5): drawn by hand, built from the
/// packaged seed, or, past the seed list, searched on the device.
final class LevelSource {
  const LevelSource({
    required this.seeds,
    this.handmade = const {},
    this.finder = const SeedFinder(),
  });

  final SeedList seeds;
  final Map<int, LevelSpec> handmade;
  final SeedFinder finder;

  LevelGenerator get generator => finder.generator;

  LevelSpec specFor(int levelNumber) {
    final drawn = handmade[levelNumber];
    if (drawn != null) return drawn;
    final seed = seeds.seedOf(levelNumber) ?? finder.find(levelNumber);
    if (seed == null) {
      throw StateError('no seed fits level $levelNumber');
    }
    final generated = generator.generate(levelNumber, seed);
    if (generated == null) {
      throw StateError('seed $seed gives no level $levelNumber');
    }
    return generated.level;
  }
}
