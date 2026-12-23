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
          expect(row, matches(RegExp(r'^[.ktlcdDgGwyrbmhs]+$')));
        }
      });

      test('has a headlight in front and a tail light behind', () {
        final lamps = rows[busSideLampRow];
        expect(lamps[lamps.length - 2], 'y');
        expect(lamps[1], 'r');
      });

      test('stands on its two wheels', () {
        final bottom = rows.last;
        for (final x in busSideWheels(length)) {
          expect(bottom[x], 'k');
          expect(rows[busSideHeight - 7][x], 'm'); // hubcap
        }
      });

      test('carries passengers in some windows', () {
        expect(rows.join(), contains('s'));
      });
    });
  }
}
