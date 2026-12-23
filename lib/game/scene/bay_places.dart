import '../motion/route_planner.dart';
import 'bus_phase.dart';
import 'visual_bus.dart';

/// The bay places as the screen shows them (roadmap 4.3, 4.8). The engine
/// decides every tap at once and frees a bay as soon as its bus is full;
/// on screen a place is free only once its last bus has backed out of it.
/// Buses on their way get no place when tapped: they queue in the order
/// tapped, and the first in line takes the first place that shows free.
/// Where a bus parks never changes the rules: passengers board by the
/// order buses were tapped, not by place.
abstract final class BayPlaces {
  /// The leftmost of the [open] places that shows free at [clock], or
  /// null when none does.
  static int? free(List<VisualBus> buses, int open, double clock) {
    for (var place = 0; place < open; place++) {
      if (buses.every((bus) => bus.bay != place || _gone(bus, clock))) {
        return place;
      }
    }
    return null;
  }

  /// Whether one more bus may queue for a place: no more buses wait for
  /// one than there are [open] places, so the road never jams.
  static bool hasRoom(List<VisualBus> buses, int open) =>
      buses.where((bus) => bus.bay < 0).length < open;

  /// Whether every bus in [buses] (earliest tapped first) tapped before
  /// [bus] already has its place: [bus] is first in line.
  static bool turnOf(List<VisualBus> buses, VisualBus bus) {
    for (final other in buses) {
      if (identical(other, bus)) return true;
      if (other.bay < 0) return false;
    }
    return true;
  }

  /// Whether [bus] has left its place: gone, or backed out of it.
  static bool _gone(VisualBus bus, double clock) => switch (bus.phase) {
    BusPhase.gone => true,
    BusPhase.leaving =>
      bus.elapsed(clock) / RoutePlanner.leaveSeconds >=
          RoutePlanner.backingShare,
    _ => false,
  };
}
