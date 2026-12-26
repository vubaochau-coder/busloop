import '../motion/pose.dart';
import 'bus_phase.dart';
import 'visual_bus.dart';

/// Which way a city bus signals (roadmap 10): towards the next bend, from a
/// little before it until the bus is through.
abstract final class TurnSignals {
  /// How far ahead a bend is signalled, in lot tiles.
  static const double reach = 2.6;

  /// A smaller change of heading, in radians, is no bend.
  static const double least = 0.15;

  /// -1 for left, 1 for right, 0 for straight on: the first bend of the way
  /// [poseAt] within [reach] tiles of [tile] pixels from [from].
  static int ahead(Pose Function(double at) poseAt, double from, double tile) {
    final now = poseAt(from);
    for (var d = 0.2; d < reach; d += 0.2) {
      final turn = now.turnTo(poseAt(from + d * tile));
      if (turn.abs() > least) return turn < 0 ? -1 : 1;
    }
    return 0;
  }

  /// The side [bus] signals to while it drives.
  static int of(VisualBus bus, double tile) {
    final driving =
        bus.phase == BusPhase.driving || bus.phase == BusPhase.entering;
    if (!driving) return 0;
    final track = bus.track;
    return ahead(
      (at) => track.poseAt(at.clamp(0, track.length)),
      bus.travelled,
      tile,
    );
  }
}
