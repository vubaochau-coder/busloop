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
        cruise: 1,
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

  test('with every place taken, the soonest gone one: driving off first, '
      'then full and seated; none while a bus still boards or comes', () {
    final boarding = _at(0, full: true)..pendingHops = 2;
    final seated = _at(1, full: true);
    final leaving = _at(2, phase: BusPhase.leaving, full: true);
    final coming = _at(3, phase: BusPhase.driving);
    expect(BayPlaces.free([boarding, seated, leaving, coming], 4), 2);
    expect(BayPlaces.free([boarding, seated, _at(2), coming], 4), 1);
    expect(BayPlaces.free([boarding, _at(1), _at(2), coming], 4), isNull);
  });

  test('a place is not handed out twice', () {
    final seated = _at(0, full: true);
    final next = _at(0, phase: BusPhase.driving);
    expect(BayPlaces.free([seated, next, _at(1)], 2), isNull);
  });
}
