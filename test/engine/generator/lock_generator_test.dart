import 'package:busloop/engine/difficulty/solution_check.dart';
import 'package:busloop/engine/generator/difficulty_table.dart';
import 'package:busloop/engine/generator/generated_level.dart';
import 'package:busloop/engine/generator/level_generator.dart';
import 'package:busloop/engine/level/level_spec.dart';
import 'package:busloop/engine/math/rng.dart';
import 'package:test/test.dart';

/// The generator locks buses from level 35 (roadmap 4.12).
void main() {
  GeneratedLevel generatedOf(int n) {
    for (var seed = 0; ; seed++) {
      final generated = const LevelGenerator().generate(n, seed);
      if (generated != null) return generated;
    }
  }

  int locksIn(LevelSpec level) =>
      level.buses.where((bus) => bus.lock != null).length;

  test('locks come at level 35: one there, then 1 or 2 on most levels', () {
    for (var n = 1; n < 35; n++) {
      expect(DifficultyTable.lockCountFor(n, Rng(n)), 0, reason: 'level $n');
    }
    expect(DifficultyTable.lockCountFor(35, Rng(7)), 1);
    final counts = [
      for (var n = 36; n < 236; n++) DifficultyTable.lockCountFor(n, Rng(n)),
    ];
    expect(counts.every((count) => count >= 0 && count <= 2), isTrue);
    expect(counts.where((count) => count > 0).length, greaterThan(100));
    expect(counts, contains(2));
  });

  test('levels before 35 have no lock', () {
    for (final n in [1, 10, 30, 34]) {
      expect(locksIn(generatedOf(n).level), 0, reason: 'level $n');
    }
  });

  test('every lock has one key and never sits on a hidden bus', () {
    for (var n = 35; n <= 45; n++) {
      final level = generatedOf(n).level;
      expect(level.problems(), isEmpty, reason: 'level $n');
      expect(level.keys.length, locksIn(level), reason: 'level $n');
      for (final bus in level.buses.where((bus) => bus.lock != null)) {
        expect(bus.hidden, isFalse, reason: 'level $n $bus');
      }
    }
    expect(locksIn(generatedOf(35).level), 1);
  });

  test('the reference solution still wins with locks', () {
    for (var n = 35; n <= 45; n++) {
      final generated = generatedOf(n);
      expect(
        const SolutionCheck().wins(generated.level, generated.solution),
        isTrue,
        reason: 'level $n',
      );
    }
  });
}
