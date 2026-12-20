import 'dart:ui';

import '../motion/easing.dart';
import '../motion/pose.dart';
import '../motion/route_planner.dart';
import 'bus_phase.dart';
import 'visual_bus.dart';

/// Where a bus is drawn [t] seconds into its phase (roadmap 4.8).
final class BusPoser {
  const BusPoser(this.planner, this.bayCount);

  final RoutePlanner planner;

  /// Bays as shown.
  final int bayCount;

  Pose at(VisualBus bus, double t) {
    switch (bus.phase) {
      case BusPhase.waiting:
        return bus.from;
      case BusPhase.driving:
        final k = (t / bus.driveSeconds).clamp(0.0, 1.0);
        return bus.drive.poseAt(bus.drive.length * Easing.inOut(k));
      case BusPhase.atGate:
        return bus.drive.poseAt(bus.drive.length);
      case BusPhase.entering:
        final enter = bus.enter!;
        final k = (t / RoutePlanner.enterSeconds).clamp(0.0, 1.0);
        return enter.poseAt(enter.length * Easing.inOut(k));
      case BusPhase.lifting:
        final k = t / RoutePlanner.craneSeconds;
        return planner.cranePose(bus.from, park(bus), k);
      case BusPhase.parked:
        return Pose(park(bus).center + Offset(bus.slide, 0), 0);
      case BusPhase.leaving || BusPhase.gone:
        final k = t / RoutePlanner.leaveSeconds;
        return planner.leavePose(bus.bay, bayCount, bus.bus.length, k);
    }
  }

  /// [bus] standing in its bay.
  Pose park(VisualBus bus) =>
      planner.parkPose(bus.bay, bayCount, bus.bus.length);
}
