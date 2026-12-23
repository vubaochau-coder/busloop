import 'package:busloop/screens/home/widgets/bus_side_pixels.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final length in [2, 3]) {
    group('a bus $length tiles long seen from the side', () {
      final rows = busSidePixels(length);

      test('is a rectangle of known letters', () {
        expect(rows, hasLength(busSideHeight));
        for (final row in rows) {
          expect(row.length, busSideLength(length));
          expect(row, matches(RegExp(r'^[.ktlcdDgGwyrmhs]+$')));
        }
      });

      test('has a headlight in front and a tail light behind', () {
        final lamps = rows[busSideLampRow];
        expect(lamps[lamps.length - 2], 'y');
        expect(lamps[1], 'r');
      });

      test('has a dark well over each wheel, the wheels drawn apart', () {
        for (final x in busSideWheels(length)) {
          expect(rows[busSideWheelTop + 1][x], 'D');
          expect(rows.last[x], '.');
        }
      });

      test('its wheels reach the bottom row', () {
        expect(busSideWheelTop + busSideWheelSize, busSideHeight);
      });

      test('carries passengers in some windows', () {
        expect(rows.join(), contains('s'));
      });
    });
  }

  group('a wheel seen from the side', () {
    test('is a round of known letters, in two turns', () {
      for (final turn in [0, 1]) {
        final rows = busSideWheelPixels(turn);
        expect(rows, hasLength(busSideWheelSize));
        for (final row in rows) {
          expect(row, matches(RegExp(r'^[.kbm]{9}$')));
        }
        expect(rows.last[busSideWheelSize ~/ 2], 'k');
      }
    });

    test('turns: its spokes change from one turn to the next', () {
      expect(busSideWheelPixels(0), isNot(busSideWheelPixels(1)));
      expect(busSideWheelPixels(2), busSideWheelPixels(0));
    });
  });
}
