import 'package:flutter/services.dart';

import '../../engine/level/level_source.dart';
import '../../engine/level/seed_list.dart';

/// Loads the packaged levels (roadmap 8.5): the checked seed of each level.
final class LevelAssets {
  const LevelAssets();

  Future<LevelSource> load(AssetBundle bundle) async => LevelSource(
    seeds: SeedList.decode(await bundle.loadString('assets/levels/seeds.json')),
  );
}
