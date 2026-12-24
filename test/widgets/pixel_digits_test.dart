import 'package:busloop/widgets/pixel_digit_pixels.dart';
import 'package:busloop/widgets/pixel_digits_painter.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every digit and x is a 7-row rectangle of # and .', () {
    expect(pixelDigitRows.keys, containsAll('0123456789x'.split('')));
    for (final MapEntry(:key, :value) in pixelDigitRows.entries) {
      expect(value, hasLength(pixelDigitHeight), reason: key);
      final width = value.first.length;
      for (final row in value) {
        expect(row, matches(RegExp('^[#.]{$width}\$')), reason: key);
      }
    }
  });

  test('no two digits share a map, 2 and 8 above all', () {
    final maps = {
      for (final e in pixelDigitRows.entries) e.value.join(): e.key,
    };
    expect(maps, hasLength(pixelDigitRows.length));
    expect(pixelDigitRows['2'], isNot(pixelDigitRows['8']));
  });

  test('measure counts a bold column and a gap between letters', () {
    expect(PixelDigitsPainter.measure('x2', 2), const Size(22, 14));
    expect(PixelDigitsPainter.measure('120', 2), const Size(32, 14));
    expect(PixelDigitsPainter.measure('', 2), const Size(0, 14));
  });
}
