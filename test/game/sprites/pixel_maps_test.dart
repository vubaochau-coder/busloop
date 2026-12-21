import 'package:busloop/engine/model/bus_color.dart';
import 'package:busloop/game/sprites/bus_pixels.dart';
import 'package:busloop/game/sprites/passenger_pixels.dart';
import 'package:busloop/game/sprites/scenery_pixels.dart';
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
      expect(rows.join(), isNot(contains('a')), reason: 'no arrow');
      expect(rows[0], startsWith('...'), reason: 'rounded nose');
      expect(rows.last, startsWith('..k'), reason: 'square back');
      expect(rows[1], contains('y'), reason: 'headlights at the front');
      expect(rows[rows.length - 2], contains('r'), reason: 'tail lights');
      expect(rows[3], contains('g'), reason: 'windshield');
      expect(rows.indexWhere((row) => row.startsWith('kk')), lessThan(8));
    }
  });

  test('the arrow points up, right in the middle, behind the glass', () {
    for (final length in [2, 3]) {
      final rows = busPixels(length, arrow: true);
      expectSize(rows, busPixelWidth, busPixelLength(length));
      final tip = rows[busArrowTop];
      expect(tip.indexOf('a'), busPixelWidth ~/ 2, reason: 'centered tip');
      expect(tip.split('a').length - 1, 1);
      for (var y = busArrowTop; y <= busArrowTop + 6; y++) {
        final row = rows[y];
        expect(row.split('').reversed.join(), row, reason: 'symmetric $y');
      }
      expect(rows[busArrowTop + 6], contains('d'), reason: 'shadow under');
    }
  });

  test('the seats-left count sits on plain roof, between arrow and back', () {
    for (final length in [2, 3]) {
      final rows = busPixels(length, arrow: true);
      final (_, cy) = busLabelCenter(length);
      for (var y = (cy - 4).floor(); y <= (cy + 4).ceil(); y++) {
        expect(rows[y].substring(3, 12), 'ccccccccc', reason: 'row $y');
      }
    }
  });

  test('scenery frames of one plant or animal share one size', () {
    for (final frames in [
      tuftFrames,
      flowerFrames,
      const [bushPixels],
      butterflyFrames,
    ]) {
      for (final frame in frames) {
        expectSize(frame, frames.first.first.length, frames.first.length);
        expectLetters(frame, '.kglpy');
      }
    }
  });
}
