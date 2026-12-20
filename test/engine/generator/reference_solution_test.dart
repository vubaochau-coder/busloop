import 'package:busloop/engine/generator/column_builder.dart';
import 'package:busloop/engine/generator/reference_solution.dart';
import 'package:busloop/engine/math/rng.dart';
import 'package:busloop/engine/model/bus_color.dart';
import 'package:busloop/engine/model/heading.dart';
import 'package:busloop/engine/model/lot.dart';
import 'package:test/test.dart';

import '../lot_test_helpers.dart';

void main() {
  final lot = Lot(
    width: 4,
    height: 3,
    buses: [
      bus(0, 0, 0, 2, Heading.right, red),
      bus(1, 2, 0, 2, Heading.right, blue),
      bus(2, 0, 1, 3, Heading.left, red),
      bus(3, 3, 1, 2, Heading.down, yellow),
    ],
  );

  test('taps every bus once, in an order the lot allows', () {
    for (var seed = 0; seed < 20; seed++) {
      final solution = ReferenceSolution.simulate(lot, 2, Rng(seed));
      expect(solution.taps.toSet(), {0, 1, 2, 3});
      final rest = lot.copy();
      for (final id in solution.taps) {
        final bus = rest.busById(id)!;
        expect(rest.blockerOf(bus), isNull, reason: 'seed $seed bus $id');
        rest.remove(bus);
      }
    }
  });

  test('boards exactly the seats of every color', () {
    final solution = ReferenceSolution.simulate(lot, 3, Rng(7));
    int count(BusColor c) => solution.boardings.where((b) => b == c).length;
    expect(count(red), 4 + 6);
    expect(count(blue), 4);
    expect(count(yellow), 4);
  });

  test('columns keep the boarding order and stay level', () {
    final boardings = ReferenceSolution.simulate(lot, 2, Rng(3)).boardings;
    final columns = const ColumnBuilder().build(boardings, 5, Rng(3));
    expect(columns, hasLength(5));
    final heights = columns.map((c) => c.length).toList()..sort();
    expect(heights.last - heights.first, lessThanOrEqualTo(2));
    expect(columns.expand((c) => c).length, boardings.length);
  });

  test('a column read from the curb out is a subsequence of the boardings', () {
    final boardings = [red, blue, red, yellow, blue, red, red, yellow];
    final columns = const ColumnBuilder().build(boardings, 3, Rng(11));
    for (final column in columns) {
      var from = 0;
      for (final color in column) {
        from = boardings.indexOf(color, from) + 1;
        expect(from, greaterThan(0));
      }
    }
  });
}
