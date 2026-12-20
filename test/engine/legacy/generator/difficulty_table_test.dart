import 'package:busloop/engine/legacy/generator/difficulty_table.dart';
import 'package:test/test.dart';

void main() {
  const table = DifficultyTable();

  test('level 1 is small: 6 buses in 3 lanes', () {
    final params = table.paramsFor(1);
    expect(params.busCount, 6);
    expect(params.laneCount, 3);
  });

  test('levels grow simply and never shrink, up to 24 buses', () {
    var previous = table.paramsFor(2).busCount;
    expect(previous, 9);
    for (var n = 3; n <= 500; n++) {
      final buses = table.paramsFor(n).busCount;
      expect(buses, greaterThanOrEqualTo(previous), reason: 'level $n');
      expect(buses, lessThanOrEqualTo(DifficultyTable.maxBuses));
      previous = buses;
    }
    expect(table.paramsFor(10).busCount, 12);
    expect(table.paramsFor(30).busCount, 18);
    expect(previous, DifficultyTable.maxBuses);
  });

  test('lanes go from 4 to 3 after level 20', () {
    expect(table.paramsFor(2).laneCount, 4);
    expect(table.paramsFor(20).laneCount, 4);
    expect(table.paramsFor(21).laneCount, 3);
    expect(table.paramsFor(400).laneCount, 3);
  });
}
