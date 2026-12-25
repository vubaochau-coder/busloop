import 'dart:math' as math;

import '../motion/pose.dart';
import '../motion/route_planner.dart';
import 'bus_phase.dart';
import 'visual_bus.dart';

/// Where a bus is drawn [t] seconds into its phase (roadmap 4.8).
final class BusPoser {
  const BusPoser(this.planner);

  final RoutePlanner planner;

  Pose at(VisualBus bus, double t) {
    switch (bus.phase) {
      case BusPhase.waiting:
        return bus.from;
      case BusPhase.driving:
        return bus.drive.poseAt(bus.travelled);
      case BusPhase.atGate:
        return bus.drive.poseAt(bus.drive.length);
      case BusPhase.entering:
        return bus.enter!.poseAt(bus.travelled);
      case BusPhase.lifting:
        final k = t / RoutePlanner.craneSeconds;
        return planner.cranePose(bus.from, park(bus), k);
      case BusPhase.parked:
        return park(bus);
      case BusPhase.leaving || BusPhase.gone:
        final k = t / RoutePlanner.leaveSeconds;
        return planner.leavePose(bus.bay, bus.bus.length, k);
    }
  }

  /// Seconds between the two poses [turnRate] compares.
  static const double _turnStep = 0.03;

  /// How fast [bus] turns on its own wheels [t] seconds into its phase, in
  /// radians a second, clockwise above 0.
  double turnRate(VisualBus bus, double t) {
    switch (bus.phase) {
      case BusPhase.driving || BusPhase.entering:
        final track = bus.track;
        final step = bus.speed * _turnStep / 2;
        return _turned(
          track.poseAt(math.max(0, bus.travelled - step)),
          track.poseAt(math.min(track.length, bus.travelled + step)),
        );
      case BusPhase.leaving:
        return _turned(
          at(bus, math.max(0, t - _turnStep / 2)),
          at(bus, t + _turnStep / 2),
        );
      default:
        return 0;
    }
  }

  static double _turned(Pose from, Pose to) => from.turnTo(to) / _turnStep;

  /// [bus] standing in its bay.
  Pose park(VisualBus bus) => planner.parkPose(bus.bay, bus.bus.length);
}
