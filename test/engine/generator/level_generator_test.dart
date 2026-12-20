import 'package:busloop/engine/difficulty/solution_check.dart';
import 'package:busloop/engine/generator/difficulty_table.dart';
import 'package:busloop/engine/generator/generated_level.dart';
import 'package:busloop/engine/generator/level_generator.dart';
import 'package:busloop/engine/level/level_hash.dart';
import 'package:test/test.dart';

void main() {
  test('levels follow the difficulty table and their solution wins', () {
    for (final n in [1, 2, 5, 8, 12, 20, 21, 40]) {
      final p = DifficultyTable.paramsFor(n);
      final generated = _first(n);
      final level = generated.level;
      expect(level.problems(), isEmpty, reason: 'level $n');
      expect((level.width, level.height), (p.width, p.height));
      expect(level.buses, hasLength(p.busCount));
      expect(level.columns, hasLength(p.columnCount));
      expect(level.bayCount, p.bayCount);
      final colors = level.buses.map((b) => b.color).toSet();
      expect(colors, hasLength(p.colorCount), reason: 'level $n');
      expect(generated.solution, hasLength(p.busCount));
      expect(
        const SolutionCheck().wins(level, generated.solution),
        isTrue,
        reason: 'level $n',
      );
    }
  });

  test('the same level number and seed give the same level', () {
    for (final n in [1, 9, 33]) {
      final a = _first(n).level;
      final b = _first(n).level;
      expect(const LevelHash().of(a), const LevelHash().of(b));
    }
  });

  test('different seeds give different levels', () {
    final levels = [
      for (var seed = 0; seed < 12; seed++)
        const LevelGenerator().generate(15, seed)?.level,
    ].nonNulls.toList();
    final hashes = {for (final l in levels) const LevelHash().of(l)};
    expect(levels.length, greaterThanOrEqualTo(8));
    expect(hashes.length, levels.length);
  });

  test('colors are shared out evenly before shuffling', () {
    final level = _first(25).level;
    final counts = <int>[
      for (final color in level.buses.map((b) => b.color).toSet())
        level.buses.where((b) => b.color == color).length,
    ]..sort();
    expect(counts.last - counts.first, lessThanOrEqualTo(1));
  });
}

/// The level of the first seed that gives one.
GeneratedLevel _first(int levelNumber) {
  for (var seed = 0; ; seed++) {
    final generated = const LevelGenerator().generate(levelNumber, seed);
    if (generated != null) return generated;
  }
}
