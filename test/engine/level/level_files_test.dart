import 'dart:io';

import 'package:busloop/engine/difficulty/every_order_check.dart';
import 'package:busloop/engine/difficulty/solution_check.dart';
import 'package:busloop/engine/generator/level_generator.dart';
import 'package:busloop/engine/level/level_hash.dart';
import 'package:busloop/engine/level/level_source.dart';
import 'package:busloop/engine/level/seed_list.dart';
import 'package:test/test.dart';

/// Checks the packaged levels: the seeds and the golden hashes (roadmap 8.5).
void main() {
  final seeds = SeedList.decode(
    File('assets/levels/seeds.json').readAsStringSync(),
  );
  final source = LevelSource(seeds: seeds);

  test('seeds come from the current generator version', () {
    expect(seeds.generatorVersion, LevelGenerator.version);
    expect(seeds.seeds, hasLength(1000));
  });

  test('levels keep their golden hash: released levels never change', () {
    final lines = File('test/golden/level_hashes.txt').readAsLinesSync().where(
      (line) => line.isNotEmpty && !line.startsWith('#'),
    );
    expect(lines.length, seeds.seeds.length);
    for (final line in lines) {
      final [number, hash] = line.split(' ');
      final n = int.parse(number);
      final actual = const LevelHash().of(source.specFor(n));
      expect(
        actual.toRadixString(16).padLeft(8, '0'),
        hash,
        reason: 'level $n',
      );
    }
  });

  test('level 1 is won in every tap order', () {
    final result = const EveryOrderCheck().run(source.specFor(1));
    expect(result.losses, 0);
  });

  test('the first levels replay their reference solution to a win', () {
    for (var n = 1; n <= 20; n++) {
      final generated = const LevelGenerator().generate(n, seeds.seedOf(n)!)!;
      expect(
        const SolutionCheck().wins(generated.level, generated.solution),
        isTrue,
        reason: 'level $n',
      );
    }
  });
}
