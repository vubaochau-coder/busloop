import 'package:busloop/engine/difficulty/solution_check.dart';
import 'package:busloop/engine/generator/difficulty_table.dart';
import 'package:busloop/engine/generator/level_generator.dart';
import 'package:busloop/engine/level/level_spec.dart';
import 'package:busloop/engine/model/lot.dart';
import 'package:test/test.dart';

/// The generator places hidden buses from level 30 (roadmap 4.9, 4.11).
void main() {
  LevelSpec levelOf(int n) {
    for (var seed = 0; ; seed++) {
      final generated = const LevelGenerator().generate(n, seed);
      if (generated != null) return generated.level;
    }
  }

  int hiddenIn(LevelSpec level) =>
      level.buses.where((bus) => bus.hidden).length;

  test('hidden buses come at level 30: 3, then 4 to 6', () {
    expect(DifficultyTable.paramsFor(29).hiddenCount, 0);
    expect(DifficultyTable.paramsFor(30).hiddenCount, 3);
    expect(
      [for (var n = 31; n <= 36; n++) DifficultyTable.paramsFor(n).hiddenCount],
      [4, 5, 6, 4, 5, 6],
    );
  });

  test('levels before 30 have no hidden bus', () {
    for (final n in [1, 5, 10, 20, 29]) {
      expect(hiddenIn(levelOf(n)), 0, reason: 'level $n');
    }
  });

  test('only buses blocked at the start are hidden', () {
    for (var n = 30; n <= 36; n++) {
      final level = levelOf(n);
      final lot = Lot(
        width: level.width,
        height: level.height,
        buses: level.buses,
      );
      expect(
        hiddenIn(level),
        DifficultyTable.paramsFor(n).hiddenCount,
        reason: 'level $n',
      );
      for (final bus in level.buses.where((bus) => bus.hidden)) {
        expect(lot.isHidden(bus), isTrue, reason: 'level $n $bus');
      }
    }
  });

  test('the reference solution still wins with hidden buses', () {
    for (final n in [30, 31, 32]) {
      for (var seed = 0; ; seed++) {
        final generated = const LevelGenerator().generate(n, seed);
        if (generated == null) continue;
        expect(hiddenIn(generated.level), greaterThan(0));
        expect(
          const SolutionCheck().wins(generated.level, generated.solution),
          isTrue,
          reason: 'level $n',
        );
        break;
      }
    }
  });
}
