import 'package:busloop/engine/generator/difficulty_table.dart';
import 'package:busloop/engine/generator/lot_builder.dart';
import 'package:busloop/engine/math/rng.dart';
import 'package:busloop/engine/model/heading.dart';
import 'package:busloop/engine/model/lot.dart';
import 'package:test/test.dart';

import '../lot_test_helpers.dart';

void main() {
  test('built lots fit, can be cleared and are blocked enough', () {
    final params = DifficultyTable.paramsFor(30);
    var built = 0;
    for (var seed = 0; seed < 3000 && built < 5; seed++) {
      final buses = const LotBuilder().build(params, Rng(seed));
      if (buses == null) continue;
      built++;
      final lot = Lot(width: params.width, height: params.height, buses: buses);
      expect(buses, hasLength(params.busCount));
      expect(LotBuilder.isClearable(lot), isTrue);
      final blocked = buses.length - lot.freeBuses.length;
      expect(blocked * 100, greaterThanOrEqualTo(60 * buses.length));
      expect(buses.every((b) => b.length == 2 || b.length == 3), isTrue);
    }
    expect(built, 5);
  });

  test('two buses facing each other cannot be cleared', () {
    final lot = Lot(
      width: 4,
      height: 1,
      buses: [
        bus(0, 0, 0, 2, Heading.right, red),
        bus(1, 2, 0, 2, Heading.left, red),
      ],
    );
    expect(lot.freeBuses, isEmpty);
    expect(LotBuilder.isClearable(lot), isFalse);
  });

  test('a lot is cleared layer by layer', () {
    final lot = Lot(
      width: 4,
      height: 1,
      buses: [
        bus(0, 0, 0, 2, Heading.right, red),
        bus(1, 2, 0, 2, Heading.right, red),
      ],
    );
    expect(lot.freeBuses.map((b) => b.id), [1]);
    expect(LotBuilder.isClearable(lot), isTrue);
  });
}
