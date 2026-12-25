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

  test('the rocket alone shows its front without an arrow', () {
    for (final skin in BusSkin.values) {
      final plain = skinBusPixels(skin, 3).join();
      final marked = skinBusPixels(skin, 3, arrow: true).join();
      expect(skinHasArrow(skin), skin != BusSkin.rocket);
      expect(marked != plain, skinHasArrow(skin), reason: '$skin');
      if (skinHasArrow(skin)) {
        expect(plain, isNot(contains('a')), reason: '$skin on the road');
        expect(marked, contains('a'), reason: '$skin in the lot');
      }
    }
  });

  test('the race car has no cockpit, and the arrow of the city bus', () {
    expect(skinBusPixels(BusSkin.raceCar, 2).join(), isNot(contains('g')));
    for (final length in [2, 3]) {
      List<int> arrowOf(BusSkin skin) {
        final all = skinBusPixels(skin, length, arrow: true).join();
        return [
          for (var i = 0; i < all.length; i++)
            if (all[i] == 'a') i,
        ];
      }

      expect(arrowOf(BusSkin.raceCar), arrowOf(BusSkin.city));
    }
  });

  test('a rocket and a race car have their tail lights at the back', () {
    for (final skin in [BusSkin.rocket, BusSkin.raceCar]) {
      final rows = skinBusPixels(skin, 3);
      expect(
        rows.skip(rows.length - 3).join(),
        contains('r'),
        reason: 'tail lights at the back of $skin',
      );
      expect(rows.take(3).join(), isNot(contains('r')));
    }
  });
}
