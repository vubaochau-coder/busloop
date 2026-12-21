import 'package:busloop/engine/model/bus.dart';
import 'package:busloop/engine/model/bus_color.dart';
import 'package:busloop/engine/model/heading.dart';
import 'package:busloop/game/motion/path_track.dart';
import 'package:busloop/game/motion/pose.dart';
import 'package:busloop/game/scene/bay_places.dart';
import 'package:busloop/game/scene/bus_phase.dart';
import 'package:busloop/game/scene/visual_bus.dart';
import 'package:flutter_test/flutter_test.dart';

VisualBus _at(int bay, {BusPhase phase = BusPhase.parked, bool full = false}) =>
    VisualBus(
        bus: Bus(
          id: bay,
          x: 0,
          y: 0,
          length: 2,
          heading: Heading.up,
          color: BusColor.red,
        ),
        bay: bay,
        from: const Pose(Offset.zero, 0),
        drive: PathTrack.through(const [Offset.zero, Offset(0, 10)], 1),
        driveSeconds: 1,
        craned: false,
        launchAt: 0,
      )
      ..phase = phase
      ..full = full;

void main() {
  test('a bus takes the leftmost place free on screen', () {
    expect(BayPlaces.free([], 4), 0);
    expect(BayPlaces.free([_at(0), _at(1)], 4), 2);
    expect(BayPlaces.free([_at(0, phase: BusPhase.gone), _at(1)], 4), 0);
  });

  test('a place whose bus is full but still boarding is used last', () {
    final buses = [_at(0, full: true), _at(1), _at(2), _at(3)];
    expect(BayPlaces.free(buses, 4), 0);
    expect(BayPlaces.free([_at(0, full: true), _at(1)], 4), 2);
  });
}
