import 'package:busloop/engine/model/bus_color.dart';
import 'package:busloop/game/sprites/bus_pixels.dart';
import 'package:busloop/game/sprites/passenger_pixels.dart';
import 'package:busloop/game/sprites/symbol_pixels.dart';
import 'package:flutter_test/flutter_test.dart';

void expectSize(List<String> rows, int width, int height) {
  expect(rows, hasLength(height));
  for (final row in rows) {
    expect(row.length, width, reason: row);
  }
}

void expectLetters(List<String> rows, String allowed) {
  for (final row in rows) {
    for (final letter in row.split('')) {
      expect(allowed.contains(letter), isTrue, reason: 'letter $letter');
    }
  }
}

void main() {
  test('every color has its own 5×5 symbol', () {
    for (final color in BusColor.values) {
      expectSize(symbolPixels[color]!, 5, 5);
    }
    final shapes = {
      for (final color in BusColor.values) symbolPixels[color]!.join(),
    };
    expect(shapes, hasLength(BusColor.values.length));
  });

  test('passengers are 16×16 and carry the symbol of their color', () {
    for (final color in BusColor.values) {
      final rows = passengerPixels(color);
      expectSize(rows, 16, 16);
      expectLetters(rows, '.khscdw');
      final shirt = [
        for (final row in rows.sublist(9, 14)) row.substring(5, 10),
      ];
      final symbol = symbolPixels[color]!;
      for (var y = 0; y < 5; y++) {
        for (var x = 0; x < 5; x++) {
          expect(shirt[y][x] == 'w', symbol[y][x] == 'w');
        }
      }
    }
  });

  test('buses are 14 wide, 30 or 46 long, lights at both ends', () {
    for (final length in [2, 3]) {
      final rows = busPixels(length);
      expectSize(rows, busPixelWidth, busPixelLength(length));
      expectLetters(rows, '.kcdgyr');
      expect(rows[1], contains('y'), reason: 'headlights at the front');
      expect(rows[rows.length - 2], contains('r'), reason: 'tail lights');
      expect(rows[3], contains('g'), reason: 'windshield');
    }
  });

  test('seats fit on the roof, two per tile, without overlapping', () {
    for (final length in [2, 3]) {
      final rows = busPixels(length);
      final taken = <(int, int)>{};
      for (var seat = 0; seat < 2 * length; seat++) {
        final (left, top) = busSeatRect(length, seat);
        for (var y = top; y < top + 5; y++) {
          for (var x = left; x < left + 4; x++) {
            expect(rows[y][x], 'c', reason: 'seat $seat at $x,$y');
            expect(taken.add((x, y)), isTrue);
          }
        }
        expect(top, greaterThan(busSymbolCenter.$2 + 3));
      }
    }
  });
}
