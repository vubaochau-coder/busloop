import 'package:busloop/engine/model/bus_color.dart';
import 'package:busloop/game/sprites/bus_pixels.dart';
import 'package:busloop/game/sprites/passenger_pixels.dart';
import 'package:busloop/game/sprites/label_pixels.dart';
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
  test('passengers are 16×16, told apart by shirt color only', () {
    for (final color in BusColor.values) {
      final rows = passengerPixels(color);
      expectSize(rows, 16, 16);
      expectLetters(rows, '.khscd');
    }
  });

  test('buses show a round front and a square, red-lit back', () {
    for (final length in [2, 3]) {
      final rows = busPixels(length);
      expectSize(rows, busPixelWidth, busPixelLength(length));
      expectLetters(rows, '.kcdgwyr');
      expect(rows[0], startsWith('...'), reason: 'rounded nose');
      expect(rows.last, startsWith('..k'), reason: 'square back');
      expect(rows[1], contains('y'), reason: 'headlights at the front');
      expect(rows[rows.length - 2], contains('r'), reason: 'tail lights');
      expect(rows[3], contains('g'), reason: 'windshield');
      expect(rows.indexWhere((row) => row.startsWith('kk')), lessThan(8));
    }
  });

  test('the seat count sits on plain roof, between glass and back', () {
    for (final length in [2, 3]) {
      final rows = busPixels(length);
      final (cx, cy) = busLabelCenter(length);
      final label = seatLabelPixels(2 * length, 2 * length);
      final left = cx.round() - label.first.length ~/ 2;
      final top = (cy - 3).round();
      for (var y = 0; y < label.length; y++) {
        for (var x = 0; x < label[y].length; x++) {
          final under = rows[top + y][left + x];
          if (label[y][x] == 'w') {
            expect('cd'.contains(under), isTrue, reason: '$x,$y');
          }
          if (label[y][x] == 'k') expect(under, isNot('.'));
        }
      }
    }
  });

  test('seat labels read "n/cap" in 3×5 glyphs with a shadow', () {
    expect(digitPixels, hasLength(10));
    for (final glyph in digitPixels) {
      expectSize(glyph, 3, 5);
    }
    expectSize(slashPixels, 2, 5);
    expect({for (final digit in digitPixels) digit.join()}, hasLength(10));
    final label = seatLabelPixels(3, 6);
    expectSize(label, 11, 6);
    expectLetters(label, '.wk');
    expect(label[0].substring(0, 3), 'www');
    expect(label.last[0], '.');
  });
}
