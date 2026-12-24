import 'package:busloop/engine/model/heading.dart';
import 'package:busloop/engine/model/lot.dart';
import 'package:busloop/game/scene/hidden_buses.dart';
import 'package:busloop/game/scene/scene_effects.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../engine/lot_test_helpers.dart';

void main() {
  test('a revealed bus stays gray until the bus in its way sets off', () {
    final hidden = bus(2, 0, 2, 2, Heading.up, red).asHidden();
    final lot = Lot(width: 1, height: 4, buses: [hidden]);
    final effects = SceneEffects();
    final buses = HiddenBuses()..reveal([hidden], 1, effects);
    expect(buses.isHidden(hidden, lot, 0.5), isTrue);
    expect(buses.isHidden(hidden, lot, 1 + HiddenBuses.delay), isFalse);
    expect(
      SceneEffects.activeOf(effects.sparkles, 2, 1 + HiddenBuses.delay),
      isNotNull,
    );
  });

  test('a hidden bus with a bus in its way stays gray', () {
    final hidden = bus(2, 0, 2, 2, Heading.up, red).asHidden();
    final lot = Lot(
      width: 1,
      height: 4,
      buses: [hidden, bus(1, 0, 0, 2, Heading.up, blue)],
    );
    expect(HiddenBuses().isHidden(hidden, lot, 99), isTrue);
  });
}
