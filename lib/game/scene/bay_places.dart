import 'bus_phase.dart';
import 'visual_bus.dart';

/// Picks the bay place a bus parks in on screen (roadmap 4.3, 4.10). The
/// engine frees a bay as soon as its bus is full, while that bus may still
/// be boarding on screen; a new bus is only sent to a place the screen
/// shows free, so no two buses ever head for the same place and buses
/// park in the order they were tapped. Where a bus parks never changes
/// the rules.
abstract final class BayPlaces {
  /// The place for the next bus among the [open] places, or null when the
  /// screen shows none free (the tap is refused, as for a full station):
  /// first the leftmost empty place, then the place whose bus is soonest
  /// gone: driving off, then full, seated and about to drive off.
  static int? free(List<VisualBus> buses, int open) {
    int? best;
    var bestRank = 0.0;
    for (var place = 0; place < open; place++) {
      final rank = _rank(buses, place);
      if (rank != null && (best == null || rank < bestRank)) {
        best = place;
        bestRank = rank;
      }
    }
    return best;
  }

  /// How soon [place] is free, lower is sooner: empty first, then by the
  /// time its bus started to drive off, then a bus about to drive off;
  /// null when a bus stays there or is on its way.
  static double? _rank(List<VisualBus> buses, int place) {
    double? rank;
    for (final bus in buses) {
      if (bus.bay != place || bus.phase == BusPhase.gone) continue;
      if (!_leavingSoon(bus)) return null;
      final at = bus.phase == BusPhase.leaving ? bus.phaseAt - _later : _later;
      if (rank == null || at > rank) rank = at;
    }
    return rank ?? -2 * _later;
  }

  /// Longer than any level lasts, in scene seconds.
  static const double _later = 1e7;

  /// Whether [bus] stands in its bay full and seated, or drives off.
  static bool _leavingSoon(VisualBus bus) =>
      bus.phase == BusPhase.leaving ||
      (bus.phase == BusPhase.parked && bus.full && bus.pendingHops == 0);
}
