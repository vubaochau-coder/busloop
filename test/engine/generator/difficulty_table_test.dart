import 'package:busloop/engine/generator/difficulty_table.dart';
import 'package:test/test.dart';

void main() {
  test('level 1 is small and must always be won', () {
    final p = DifficultyTable.paramsFor(1);
    expect((p.width, p.height, p.busCount, p.colorCount), (6, 6, 7, 2));
    expect((p.bayCount, p.conc, p.columnCount), (4, 2, 6));
    expect((p.minWinPercent, p.maxWinPercent), (100, 100));
  });

  test('bus counts grow inside each row of the table (roadmap 9)', () {
    List<int> counts(int from, int to) => [
      for (var n = from; n <= to; n++) DifficultyTable.paramsFor(n).busCount,
    ];
    expect(counts(2, 5), [10, 11, 12, 14]);
    expect(counts(6, 10), [16, 17, 19, 20, 22]);
    expect(counts(11, 20).first, 24);
    expect(counts(11, 20).last, 30);
    expect(counts(21, 200).toSet(), {30, 31, 32, 33, 34, 35, 36});
  });

  test('every row keeps fewer reference buses than bays and fits the lot', () {
    for (var n = 1; n <= 300; n++) {
      final p = DifficultyTable.paramsFor(n);
      expect(p.conc, lessThan(p.bayCount), reason: 'level $n');
      expect(p.colorCount, inInclusiveRange(2, 6), reason: 'level $n');
      expect(p.busCount * 3, lessThan(p.width * p.height), reason: 'level $n');
      expect(p.minWinPercent, lessThanOrEqualTo(p.maxWinPercent));
      final long = p.longPercent;
      expect(long, inInclusiveRange(15, 30), reason: 'level $n');
    }
  });

  test('level numbers start at 1', () {
    expect(() => DifficultyTable.paramsFor(0), throwsRangeError);
  });
}
