import 'package:busloop/economy/bus_skin.dart';
import 'package:busloop/game/sprites/bus_pixels.dart';
import 'package:busloop/game/sprites/skin_pixels.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pixel_maps_test.dart';

void main() {
  // Trim is gray or the bus's own color (no letter for another bus
  // color), so the colors of the game stay readable.
  test('every skin fits the frame of a bus, at every length', () {
    for (final skin in BusSkin.values) {
      for (final length in [2, 3, 4]) {
        for (final arrow in [false, true]) {
          final rows = skinBusPixels(skin, length, arrow: arrow);
          expectSize(rows, busPixelWidth, busPixelLength(length));
          expectLetters(rows, '.kcdlgwyrXSa');
        }
      }
    }
  });

  test('the city skin is the bus drawn so far', () {
    expect(skinBusPixels(BusSkin.city, 3), busPixels(3));
  });

  test('a rocket and a race car show their front without an arrow', () {
    expect(skinHasArrow(BusSkin.city), isTrue);
    for (final skin in [BusSkin.rocket, BusSkin.raceCar]) {
      expect(skinHasArrow(skin), isFalse);
      final rows = skinBusPixels(skin, 3, arrow: true);
      expect(rows, skinBusPixels(skin, 3), reason: 'no arrow on $skin');
      expect(
        rows.skip(rows.length - 3).join(),
        contains('r'),
        reason: 'tail lights at the back of $skin',
      );
      expect(rows.take(3).join(), isNot(contains('r')));
    }
  });
}
