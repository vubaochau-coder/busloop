import '../../economy/bus_skin.dart';
import 'bay_places.dart';
import 'bus_phase.dart';
import 'lot_scene.dart';
import 'visual_bus.dart';

/// What the screen asks of the scene: passengers left, whether it has
/// played out, buses not yet off.
extension LotSceneStatus on LotScene {
  /// Passengers not seated yet, as shown.
  int get passengersLeft =>
      columns.fold(0, (sum, column) => sum + column.length) +
      hops.where((hop) => hop.started).length;

  /// Whether every event has played out: nothing moving, nobody jumping,
  /// no key in the air.
  bool get isSettled =>
      hops.isEmpty &&
      locks.flights.isEmpty &&
      barriers.flights.isEmpty &&
      buses.every((bus) => bus.phase == BusPhase.parked && !bus.full);

  /// Whether one more bus may queue for a place (roadmap 4.8).
  bool get hasRoom => BayPlaces.hasRoom(buses, bayCount);

  /// Buses that left the lot in the engine but still stand there on screen.
  Iterable<VisualBus> get waiting =>
      buses.where((bus) => bus.phase == BusPhase.waiting);

  /// Moves on what [skin] shows on the road, [dt] seconds later; without
  /// [effects] it is all gone at once (a setting).
  void moveSkin(BusSkin skin, double dt, {required bool effects}) {
    if (effects) {
      sway.update(this, skin, dt);
      trails.update(this, skin, dt);
    } else {
      sway.clear();
      trails.clear();
    }
  }
}
