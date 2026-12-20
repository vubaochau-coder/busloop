import 'dart:ui';

import '../motion/pose.dart';
import 'bus_phase.dart';
import 'visual_bus.dart';

/// Keeps buses from driving through each other at the station: a bus turns
/// into its bay, or backs out of it, only when no other bus would cross its
/// way meanwhile (roadmap 4.8).
final class TrafficGuard {
  const TrafficGuard({required this.tile, required this.ahead});

  /// Seconds between two looks ahead.
  static const double step = 0.05;

  final double tile;

  /// Where a moving bus will be [seconds] from now, or null once it stands
  /// still in its bay or has gone.
  final Pose? Function(VisualBus bus, double seconds) ahead;

  /// Whether [bus], moving along [path] for [seconds], comes too close to
  /// any bus in [others] that is turning in or driving off.
  bool clashes(
    VisualBus bus,
    Pose Function(double seconds) path,
    double seconds,
    Iterable<VisualBus> others, {
    Set<BusPhase> watch = turning,
  }) {
    for (final other in others) {
      if (identical(other, bus) || !watch.contains(other.phase)) continue;
      final reach = tile * (0.6 + 0.35 * (bus.bus.length + other.bus.length));
      for (var t = 0.0; t <= seconds + 1e-9; t += step) {
        final there = ahead(other, t);
        if (there == null) break;
        if (_gap(path(t).center, there.center) < reach) return true;
      }
    }
    return false;
  }

  /// Buses turning into or backing out of a bay.
  static const turning = {BusPhase.entering, BusPhase.leaving};

  /// Buses on the road towards the station.
  static const driving = {BusPhase.driving, BusPhase.entering};

  static double _gap(Offset a, Offset b) => (a - b).distance;
}
