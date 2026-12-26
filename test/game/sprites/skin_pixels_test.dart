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
        expect(marked, contains('aaaaa'), reason: '$skin in the lot');
        expect(plain, isNot(contains('aaaaa')), reason: '$skin on the road');
      }
    }
  });

  test('the race car has no cockpit, but the arrow of the city bus', () {
    final marked = skinBusPixels(BusSkin.raceCar, 2, arrow: true);
    expect(marked.join(), isNot(contains('g')));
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

  test('the race car has the same engine cover in the lot and on the road', () {
    for (final length in [2, 3]) {
      final lot = skinBusPixels(BusSkin.raceCar, length, arrow: true);
      final road = skinBusPixels(BusSkin.raceCar, length);
      final cover = busArrowTop + 11;
      expect(lot.sublist(cover), road.sublist(cover));
      expect(lot.sublist(cover).where((row) => row.contains('l')), isNotEmpty);
      expect(
        lot.where((row) => row.startsWith('..kd') && row.contains('ddd')),
        isNotEmpty,
        reason: 'vents',
      );
    }
  });

  test('the race car shows its driver on the road, clear of the seats', () {
    for (final length in [2, 3]) {
      final rows = skinBusPixels(BusSkin.raceCar, length);
      final helmet = [
        for (final (y, row) in rows.indexed)
          if (row.contains('a')) y,
      ];
      expect(helmet, isNotEmpty);
      expect(rows[helmet.first - 1], contains('kgggk'));
      // The count is drawn 6.5 pixels high.
      final (_, seats) = busLabelCenter(length);
      expect(helmet.last + 2, lessThan(seats - 6.5 / 2));
    }
  });

  test('the rocket is made of plates: dark seams, light on its side', () {
    for (final length in [2, 3]) {
      final rows = skinBusPixels(BusSkin.rocket, length);
      final body = rows.sublist(8, rows.length - 8);
      final seams = [
        for (final (y, row) in body.indexed)
          if (row == '..kdddddddddk..') y,
      ];
      expect(seams, hasLength(length));
      expect(body.where((row) => row.contains('l')).length, greaterThan(6));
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
