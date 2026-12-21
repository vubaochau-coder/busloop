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

  /// [bus] standing in its bay.
  Pose park(VisualBus bus) => planner.parkPose(bus.bay, bus.bus.length);
}
