import 'package:busloop/engine/difficulty/seed_finder.dart';
import 'package:busloop/engine/generator/difficulty_table.dart';
import 'package:busloop/engine/level/daily_level.dart';
import 'package:busloop/engine/level/level_hash.dart';
import 'package:busloop/engine/level/level_source.dart';
import 'package:busloop/engine/level/seed_list.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('day d plays level 1000000 + d', () {
    expect(DailyLevel.levelNumberOf(0), 1000000);
    expect(DailyLevel.levelNumberOf(20811), 1020811);
    expect(() => DailyLevel.levelNumberOf(-1), throwsRangeError);
  });

  test('a daily level is of the hardest group and the same every time', () {
    final levelNumber = DailyLevel.levelNumberOf(20811);
    final params = DifficultyTable.paramsFor(levelNumber);
    expect(params.colorCount, DifficultyTable.paramsFor(21).colorCount);
    const source = LevelSource(seeds: SeedList(generatorVersion: 1, seeds: []));
    final seed = const SeedFinder().find(levelNumber);
    expect(seed, isNotNull);
    final a = source.specFor(levelNumber);
    final b = source.specFor(levelNumber);
    expect(a.seed, seed);
    expect(const LevelHash().of(a), const LevelHash().of(b));
    expect(a.width, params.width);
  });
}
