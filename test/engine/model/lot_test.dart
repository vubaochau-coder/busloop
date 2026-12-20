import 'package:busloop/engine/model/heading.dart';
import 'package:busloop/engine/model/lot.dart';
import 'package:test/test.dart';

import '../lot_test_helpers.dart';

void main() {
  group('Bus', () {
    test('tiles run right or down from the top-left tile', () {
      expect(bus(0, 1, 2, 3, Heading.left, red).tiles, [
        (1, 2),
        (2, 2),
        (3, 2),
      ]);
      expect(bus(0, 1, 2, 2, Heading.up, red).tiles, [(1, 2), (1, 3)]);
    });

    test('front is the tile the heading points from', () {
      expect(bus(0, 1, 1, 3, Heading.right, red).front, (3, 1));
      expect(bus(0, 1, 1, 3, Heading.left, red).front, (1, 1));
      expect(bus(0, 1, 1, 2, Heading.down, red).front, (1, 2));
      expect(bus(0, 1, 1, 2, Heading.up, red).front, (1, 1));
    });

    test('capacity is two seats per tile', () {
      expect(bus(0, 0, 0, 2, Heading.up, red).capacity, 4);
      expect(bus(0, 0, 0, 3, Heading.up, red).capacity, 6);
    });
  });

  group('Lot', () {
    // A drives right along row 1 into B (column 3), then C (column 5).
    final a = bus(1, 0, 1, 2, Heading.right, red);
    final b = bus(2, 3, 0, 2, Heading.down, blue);
    final c = bus(3, 5, 0, 3, Heading.up, yellow);
    Lot lot() => Lot(width: 6, height: 3, buses: [a, b, c]);

    test('the blocker is the first bus in front', () {
      expect(lot().blockerOf(a)?.id, 2);
    });

    test('a bus facing the edge, or with a clear row, can leave', () {
      final l = lot();
      expect(l.blockerOf(b), isNull);
      expect(l.blockerOf(c), isNull);
      expect(l.freeBuses.map((x) => x.id), [2, 3]);
    });

    test('removing a bus clears its tiles and the way behind it', () {
      final l = lot()..remove(b);
      expect(l.busAt(3, 0), isNull);
      expect(l.blockerOf(a)?.id, 3);
      l.remove(c);
      expect(l.blockerOf(a), isNull);
    });

    test('rejects overlapping buses and buses outside the lot', () {
      expect(
        () => Lot(
          width: 6,
          height: 3,
          buses: [a, bus(9, 1, 0, 2, Heading.up, red)],
        ),
        throwsArgumentError,
      );
      expect(
        () =>
            Lot(width: 2, height: 2, buses: [bus(9, 1, 1, 2, Heading.up, red)]),
        throwsArgumentError,
      );
    });

    test('copy is independent', () {
      final l = lot();
      final copy = l.copy()..remove(b);
      expect(l.busById(2), isNotNull);
      expect(copy.busById(2), isNull);
    });

    test('replace keeps the tiles and changes the color', () {
      final l = lot()..replace(a.withColor(green));
      expect(l.busAt(1, 1)?.color, green);
    });
  });
}
