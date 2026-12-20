import 'package:busloop/engine/difficulty/every_order_check.dart';
import 'package:busloop/engine/difficulty/random_play.dart';
import 'package:busloop/engine/difficulty/seed_finder.dart';
import 'package:busloop/engine/difficulty/solution_check.dart';
import 'package:busloop/engine/generator/difficulty_table.dart';
import 'package:busloop/engine/generator/level_generator.dart';
import 'package:busloop/engine/model/heading.dart';
import 'package:test/test.dart';

import '../lot_test_helpers.dart';

void main() {
  group('SolutionCheck', () {
    test('wins the sample level in a good order', () {
      expect(const SolutionCheck().wins(sampleLevel(), [3, 1, 2]), isTrue);
    });

    test('rejects a blocked tap, an unknown bus and an unfinished level', () {
      expect(const SolutionCheck().wins(sampleLevel(), [2, 3, 1]), isFalse);
      expect(const SolutionCheck().wins(sampleLevel(), [9]), isFalse);
      expect(const SolutionCheck().wins(sampleLevel(), [3, 1]), isFalse);
    });
  });

  group('EveryOrderCheck', () {
    test('counts the orders of the sample level and its jams', () {
      final result = const EveryOrderCheck().run(sampleLevel());
      // Orders: 1-3-2, 3-1-2, 3-2-1 (bus 2 waits for bus 3).
      expect(result.orders, 3);
      expect(result.losses, greaterThanOrEqualTo(0));
      expect(result.losses, lessThan(result.orders));
    });

    test('a level with one bus in a single bay has one winning order', () {
      final single = level(
        buses: [bus(0, 0, 0, 2, Heading.up, red)],
        columns: [
          [red, red],
          [red, red],
        ],
        bayCount: 1,
      );
      final result = const EveryOrderCheck().run(single);
      expect((result.orders, result.losses), (1, 0));
    });
  });

  group('RandomPlay', () {
    test('is deterministic for a seed', () {
      final generated = const LevelGenerator().generate(12, 0)!;
      final a = const RandomPlay().wins(generated.level, 5);
      final b = const RandomPlay().wins(generated.level, 5);
      expect(a, b);
      expect(a, inInclusiveRange(0, 300));
    });

    test('always wins a level that every order wins', () {
      final single = level(
        buses: [bus(0, 0, 0, 2, Heading.up, red)],
        columns: [
          [red, red, red, red],
        ],
        bayCount: 1,
      );
      expect(const RandomPlay(plays: 20).wins(single, 0), 20);
    });
  });

  group('SeedFinder', () {
    test('level 1 is won in every tap order', () {
      final seed = const SeedFinder().find(1)!;
      final generated = const LevelGenerator().generate(1, seed)!;
      final result = const EveryOrderCheck().run(generated.level);
      expect(result.orders, greaterThan(100));
      expect(result.losses, 0);
    });

    test('found levels win at random within the table range', () {
      for (final n in [3, 7, 14, 26]) {
        final seed = const SeedFinder().find(n)!;
        final level = const LevelGenerator().generate(n, seed)!.level;
        final p = DifficultyTable.paramsFor(n);
        final percent = const RandomPlay().wins(level, seed) * 100 ~/ 300;
        expect(
          percent,
          inInclusiveRange(p.minWinPercent, p.maxWinPercent),
          reason: 'level $n',
        );
      }
    });
  });
}
