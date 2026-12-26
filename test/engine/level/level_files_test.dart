import 'dart:io';
import 'dart:isolate';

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

  test(
    'levels keep their golden hash: released levels never change',
    () async {
      final lines = File('test/golden/level_hashes.txt')
          .readAsLinesSync()
          .where((line) => line.isNotEmpty && !line.startsWith('#'))
          .toList();
      expect(lines.length, seeds.seeds.length);
      final wrong = await Future.wait([
        for (var part = 0; part < _parts; part++)
          Isolate.run(() => _wrongLevels(seeds, lines, part)),
      ]);
      expect(wrong.expand((levels) => levels), isEmpty);
    },
    timeout: const Timeout(Duration(minutes: 5)),
  );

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

/// Isolates the levels are split between: building all takes a while.
const _parts = 4;

/// The levels of [lines] number [part], [part] + [_parts]... whose hash is
/// not the golden one.
List<String> _wrongLevels(SeedList seeds, List<String> lines, int part) {
  final source = LevelSource(seeds: seeds);
  final wrong = <String>[];
  for (var i = part; i < lines.length; i += _parts) {
    final [number, hash] = lines[i].split(' ');
    final actual = const LevelHash().of(source.specFor(int.parse(number)));
    if (actual.toRadixString(16).padLeft(8, '0') != hash) {
      wrong.add('level $number');
    }
  }
  return wrong;
}
