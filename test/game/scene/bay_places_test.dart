import 'package:busloop/engine/model/bus.dart';
import 'package:busloop/engine/model/bus_color.dart';
import 'package:busloop/engine/model/heading.dart';
import 'package:busloop/game/motion/path_track.dart';
import 'package:busloop/game/motion/pose.dart';
import 'package:busloop/game/motion/route_planner.dart';
import 'package:busloop/game/scene/bay_places.dart';
import 'package:busloop/game/scene/bus_phase.dart';
import 'package:busloop/game/scene/visual_bus.dart';
import 'package:flutter_test/flutter_test.dart';

final _track = PathTrack.through(const [Offset.zero, Offset(0, 10)], 1);

VisualBus _at(int bay, {BusPhase phase = BusPhase.parked, double at = 0}) =>
    VisualBus(
        bus: Bus(
          id: bay,
          x: 0,
          y: 0,
          length: 2,
          heading: Heading.up,
          color: BusColor.red,
        ),
        from: const Pose(Offset.zero, 0),
        drive: _track,
        cruise: 1,
        craned: false,
        launchAt: 0,
        plan: _track,
      )
      ..bay = bay
      ..phase = phase
      ..phaseAt = at;

void main() {
  test('the leftmost place with no bus in it shows free', () {
    expect(BayPlaces.free([], 4, 0), 0);
    expect(BayPlaces.free([_at(0), _at(1)], 4, 0), 2);
    expect(BayPlaces.free([_at(0, phase: BusPhase.gone), _at(1)], 4, 0), 0);
  });

  test('a place shows free only once its bus has backed out of it, not '
      'while a full bus still boards or one turns in', () {
    final full = _at(0)..full = true;
    final entering = _at(1, phase: BusPhase.entering);
    final leaving = _at(2, phase: BusPhase.leaving);
    final lifting = _at(3, phase: BusPhase.lifting);
    final buses = [full, entering, leaving, lifting];
    const backedOut = RoutePlanner.leaveSeconds * RoutePlanner.backingShare;
    expect(BayPlaces.free(buses, 4, backedOut - 0.01), isNull);
    expect(BayPlaces.free(buses, 4, backedOut + 0.01), 2);
  });

  test('buses still on their way hold no place', () {
    final coming = _at(0, phase: BusPhase.driving)..bay = -1;
    expect(BayPlaces.free([coming], 2, 0), 0);
  });
}
