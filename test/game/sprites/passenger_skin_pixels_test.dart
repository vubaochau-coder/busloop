import 'package:busloop/economy/passenger_skin.dart';
import 'package:busloop/game/sprites/passenger_pixels.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pixel_maps_test.dart';

int _count(List<String> rows, String letters) =>
    rows.join().split('').where((letter) => letters.contains(letter)).length;

void main() {
  // Trim is white, gray or the dark visor: no letter for another bus
  // color, so the color still tells which bus a passenger waits for.
  test('every passenger skin is 16×16 with neutral trim only', () {
    for (final skin in PassengerSkin.values) {
      final rows = passengerPixels(skin);
      expectSize(rows, 16, 16);
      expectLetters(rows, '.khscdagwSX');
    }
  });

  test('the color covers a good part of every skin', () {
    final classic = _count(passengerPixels(PassengerSkin.classic), 'cd');
    for (final skin in PassengerSkin.values) {
      final color = _count(passengerPixels(skin), 'cd');
      expect(color, greaterThanOrEqualTo(classic), reason: '$skin');
    }
  });

  test('feet stand on the bottom row like the classic passenger', () {
    final feet = passengerPixels(PassengerSkin.classic).last;
    for (final skin in PassengerSkin.values) {
      expect(passengerPixels(skin).last, feet, reason: '$skin');
    }
  });

  test('helmets take no winter hat, the classic look does', () {
    expect(PassengerSkin.classic.helmet, isFalse);
    expect(PassengerSkin.astronaut.helmet, isTrue);
    expect(PassengerSkin.racer.helmet, isTrue);
  });
}
