import 'package:busloop/engine/model/heading.dart';
import 'package:test/test.dart';

import '../lot_test_helpers.dart';

void main() {
  test('the sample level is valid', () {
    expect(sampleLevel().problems(), isEmpty);
    expect(sampleLevel().passengerCount, 12);
  });

  test('passengers of each color must fill that color exactly', () {
    final spec = level(
      buses: [bus(1, 0, 0, 2, Heading.up, red)],
      columns: [
        [red, red, red],
      ],
    );
    expect(spec.problems().single, contains('red: 3 passengers for 4 seats'));
  });

  test(
    'buses must fit the lot, not overlap, be 2 or 3 long, have unique ids',
    () {
      List<String> problemsOf(List<dynamic> buses) => level(
        buses: [...buses.cast()],
        columns: [
          [for (var i = 0; i < 4 * buses.length; i++) red],
        ],
      ).problems();
      expect(
        problemsOf([bus(1, 3, 3, 2, Heading.up, red)]).first,
        contains('outside'),
      );
      expect(
        problemsOf([
          bus(1, 0, 0, 2, Heading.up, red),
          bus(2, 0, 1, 2, Heading.right, red),
        ]).first,
        contains('overlaps'),
      );
      expect(
        problemsOf([
          bus(1, 0, 0, 2, Heading.up, red),
          bus(1, 1, 0, 2, Heading.up, red),
        ]).first,
        contains('duplicate'),
      );
      final long = level(
        buses: [bus(1, 0, 0, 4, Heading.up, red)],
        columns: [
          [for (var i = 0; i < 8; i++) red],
        ],
      );
      expect(long.problems().first, contains('2 or 3 long'));
    },
  );

  test('bay count is 1..7 and the zone has columns', () {
    final spec = level(buses: const [], columns: const [], bayCount: 8);
    expect(spec.problems(), hasLength(2));
  });
}
