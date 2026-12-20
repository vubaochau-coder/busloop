import 'dart:io';

import 'package:busloop/engine/legacy/level/level_hash.dart';
import 'package:busloop/engine/legacy/level/level_source.dart';
import 'package:busloop/engine/legacy/level/level_spec_codec.dart';
import 'package:busloop/engine/legacy/level/seed_list.dart';
import 'package:busloop/engine/legacy/simulation/game_status.dart';
import 'package:busloop/engine/legacy/solver/every_order_check.dart';
import 'package:busloop/engine/legacy/solver/solver.dart';
import 'package:test/test.dart';

/// Checks the packaged levels: level 1, the seeds and the golden hashes.
void main() {
  final levelOne = const LevelSpecCodec().decode(
    File('assets/levels/legacy/level_1.json').readAsStringSync(),
  );
  final seeds = SeedList.decode(
    File('assets/levels/legacy/seeds.json').readAsStringSync(),
  );
  final source = LevelSource(seeds: seeds, handmade: {1: levelOne});

  test('level 1 is drawn by hand, fully visible, and won in any order', () {
    expect(levelOne.problems(), isEmpty);
    final rows = levelOne.columns.map((column) => column.length).toSet();
    expect(rows, {levelOne.visibleRows});
    final result = const EveryOrderCheck().run(levelOne);
    expect(result.orders, greaterThan(1));
    expect(result.losses, 0);
  });

  test('levels keep their golden hash: released levels never change', () {
    final lines = File('test/golden/legacy_level_hashes.txt')
        .readAsLinesSync()
        .where((line) => line.isNotEmpty && !line.startsWith('#'));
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

  test('the first levels can be won without boosters', () {
    for (var n = 2; n <= 6; n++) {
      final spec = source.specFor(n);
      final moves = Solver(nodeBudget: 400).solve(spec);
      expect(moves, isNotNull, reason: 'level $n');
      expect(Solver.replay(spec, moves!).status, GameStatus.won);
    }
  });
}
