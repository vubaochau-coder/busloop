import 'package:busloop/engine/model/bus_color.dart';
import 'package:busloop/game/sprites/bus_pixels.dart';
import 'package:busloop/game/sprites/passenger_pixels.dart';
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
      final (_, cy) = busLabelCenter(length);
      for (var y = (cy - 4).floor(); y <= (cy + 4).ceil(); y++) {
        expect(rows[y].substring(3, 11), 'cccccccc', reason: 'row $y');
      }
    }
  });
}
