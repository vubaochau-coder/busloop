import 'bus_phase.dart';
import 'visual_bus.dart';

/// Picks the bay place a bus parks in on screen (roadmap 4.3, 4.10): the
/// engine frees a bay as soon as its bus is full, while that bus may still
/// be boarding on screen, and where a bus parks never changes the rules.
abstract final class BayPlaces {
  /// The leftmost of the [open] places no bus on screen is headed for or
  /// standing in; when every one is taken, the leftmost one whose bus is
  /// full and about to leave.
  static int free(List<VisualBus> buses, int open) {
    bool taken(int place, {required bool countFull}) => buses.any(
      (bus) =>
          bus.bay == place &&
          bus.phase != BusPhase.gone &&
          (countFull || !bus.full),
    );
    for (final countFull in const [true, false]) {
      for (var place = 0; place < open; place++) {
        if (!taken(place, countFull: countFull)) return place;
      }
    }
    return 0;
  }
}
