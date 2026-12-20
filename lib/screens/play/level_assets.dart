import 'package:flutter/services.dart';

import '../../engine/legacy/level/level_source.dart';
import '../../engine/legacy/level/level_spec_codec.dart';
import '../../engine/legacy/level/seed_list.dart';

/// Loads the packaged levels (roadmap 8.5): the checked seeds and the
/// levels drawn by hand.
final class LevelAssets {
  const LevelAssets();

  /// Level numbers drawn by hand, each in `assets/levels/legacy/level_<N>.json`.
  static const List<int> handmade = [1];

  Future<LevelSource> load(AssetBundle bundle) async {
    final seeds = SeedList.decode(
      await bundle.loadString('assets/levels/legacy/seeds.json'),
    );
    return LevelSource(
      seeds: seeds,
      handmade: {
        for (final n in handmade)
          n: const LevelSpecCodec().decode(
            await bundle.loadString('assets/levels/legacy/level_$n.json'),
          ),
      },
    );
  }
}
