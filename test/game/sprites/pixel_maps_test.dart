import 'package:busloop/engine/model/bus_color.dart';
import 'package:busloop/game/sprites/bus_pixels.dart';
import 'package:busloop/game/sprites/digit_pixels.dart';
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

  test('buses are 20×36, front first, with the symbol twice as big', () {
    for (final color in BusColor.values) {
      final rows = busPixels(color);
      expectSize(rows, busPixelWidth, busPixelLength);
      expectLetters(rows, '.kcdgyw');
      expect(rows[1], contains('y'), reason: 'headlights at the front');
      expect(rows[busPixelLength - 2], contains('d'), reason: 'dark rear');
      final whites = rows.join().split('').where((p) => p == 'w').length;
      final symbolWhites = symbolPixels[color]!.join().split('w').length - 1;
      expect(whites, symbolWhites * 4);
    }
  });

  test('the squash frame is wider and shorter, symbol intact', () {
    for (final color in BusColor.values) {
      final rows = busSquashPixels(color);
      expectSize(rows, busSquashPixelWidth, busSquashPixelLength);
      final whites = rows.join().split('').where((p) => p == 'w').length;
      final normal = busPixels(color).join().split('').where((p) => p == 'w');
      expect(whites, normal.length);
    }
  });

  test('digits are 3×5 and all different', () {
    expect(digitPixels, hasLength(10));
    for (final digit in digitPixels) {
      expectSize(digit, 3, 5);
    }
    expect({for (final digit in digitPixels) digit.join()}, hasLength(10));
  });
}
