import 'dart:math' as math;

import 'package:busloop/game/motion/pose.dart';
import 'package:busloop/game/scene/turn_signals.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  /// Straight up, then a quarter turn to [side] from 100 to 120.
  Pose Function(double) bend(int side) =>
      (at) => Pose(
        Offset(0, -at),
        side * ((at - 100) / 20).clamp(0.0, 1.0) * math.pi / 2,
      );

  for (final side in [-1, 1]) {
    test('signals to ${side < 0 ? 'the left' : 'the right'} from a little '
        'before the bend until through', () {
      final way = bend(side);
      expect(TurnSignals.ahead(way, 0, 20), 0, reason: 'too early');
      expect(TurnSignals.ahead(way, 70, 20), side);
      expect(TurnSignals.ahead(way, 105, 20), side);
      expect(TurnSignals.ahead(way, 120, 20), 0, reason: 'through');
    });
  }
}
