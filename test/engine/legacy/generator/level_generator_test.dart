import 'package:busloop/engine/legacy/generator/difficulty_table.dart';
import 'package:busloop/engine/legacy/generator/level_generator.dart';
import 'package:busloop/engine/model/bus_color.dart';
import 'package:test/test.dart';

void main() {
  const generator = LevelGenerator();

  test('every level follows the counting rule and has all six colors', () {
    for (final n in [2, 5, 10, 15, 25, 40, 120]) {
      final spec = generator.build(n, 3);
      final params = const DifficultyTable().paramsFor(n);
      expect(spec.problems(), isEmpty, reason: 'level $n');
      expect(spec.lanes, hasLength(params.laneCount));
      final buses = spec.lanes.expand((lane) => lane).toList();
      expect(buses, hasLength(params.busCount));
      expect(buses.toSet(), BusColor.values.toSet());
    }
  });

  test('the same level and seed give the same level; seeds differ', () {
    final a = generator.build(12, 4);
    final b = generator.build(12, 4);
    expect(a.columns, b.columns);
    expect(a.lanes, b.lanes);
    expect(generator.build(12, 5).columns, isNot(a.columns));
    expect(generator.build(13, 4).columns, isNot(a.columns));
  });
}
