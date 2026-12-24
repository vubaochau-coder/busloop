import 'package:busloop/engine/difficulty/solution_check.dart';
import 'package:busloop/engine/generator/difficulty_table.dart';
import 'package:busloop/engine/generator/generated_level.dart';
import 'package:busloop/engine/generator/level_generator.dart';
import 'package:busloop/engine/math/rng.dart';
import 'package:test/test.dart';

/// The generator puts barriers on lot edges from level 40 (roadmap 4.12).
void main() {
  GeneratedLevel generatedOf(int n) {
    for (var seed = 0; ; seed++) {
      final generated = const LevelGenerator().generate(n, seed);
      if (generated != null) return generated;
    }
  }

  test('barriers come at level 40: one there, then 1 or 2 on every level', () {
    for (var n = 1; n < 40; n++) {
      expect(DifficultyTable.barrierCountFor(n, Rng(n)), 0, reason: '$n');
    }
    expect(DifficultyTable.barrierCountFor(40, Rng(7)), 1);
    final counts = [
      for (var n = 41; n < 241; n++) DifficultyTable.barrierCountFor(n, Rng(n)),
    ];
    expect(counts.every((count) => count == 1 || count == 2), isTrue);
    expect(counts, contains(2));
  });

  test('levels before 40 have no barrier', () {
    for (final n in [1, 30, 35, 39]) {
      expect(generatedOf(n).level.barriers, isEmpty, reason: 'level $n');
    }
  });

  test('every barrier has one card and stops two buses or more', () {
    var barriers = 0;
    for (var n = 40; n <= 52; n++) {
      final generated = generatedOf(n);
      final level = generated.level;
      expect(level.problems(), isEmpty, reason: 'level $n');
      expect(level.cards.length, level.barriers.length, reason: 'level $n');
      barriers += level.barriers.length;
      expect(
        const SolutionCheck().wins(level, generated.solution),
        isTrue,
        reason: 'level $n',
      );
    }
    expect(generatedOf(40).level.barriers, hasLength(1));
    expect(barriers, greaterThan(6));
  });
}
