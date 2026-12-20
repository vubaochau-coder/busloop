import 'package:busloop/engine/legacy/model/bus_state.dart';
import 'package:busloop/engine/legacy/simulation/game_status.dart';
import 'package:busloop/engine/legacy/simulation/tap_result.dart';
import 'package:test/test.dart';

import 'world_test_helpers.dart';

void main() {
  group('tapping a lane', () {
    test('sends the front bus and moves the next one up', () {
      final world = worldOf(
        columns: [n(r, 4), n(b, 4)],
        lanes: [
          [r, b],
        ],
      );
      expect(world.tapLane(0), TapResult.accepted);
      expect(world.active.single.color, r);
      expect(world.active.single.state, BusState.toEntry);
      expect(world.depot.front(0)?.color, b);
    });

    test('does nothing on an empty or unknown lane', () {
      final world = worldOf(
        columns: [n(r, 4)],
        lanes: [
          [r],
          [],
        ],
      );
      expect(world.tapLane(1), TapResult.laneEmpty);
      expect(world.tapLane(5), TapResult.laneEmpty);
    });

    test('is refused while the loop has maxLoopBuses buses', () {
      final world = worldOf(
        columns: [
          [y, ...n(r, 8)],
        ],
        lanes: [
          [r, r, y],
        ],
        maxLoopBuses: 2,
      );
      expect(world.tapLane(0), TapResult.accepted);
      expect(world.tapLane(0), TapResult.accepted);
      expect(world.tapLane(0), TapResult.loopFull);
      expect(world.depot.front(0)?.color, y);
    });
  });

  test('a bus drives to the entry and joins the loop there', () {
    final world = worldOf(
      columns: [
        [y, ...n(r, 4)],
      ],
      lanes: [
        [r],
        [y],
      ],
    );
    world.tapLane(0);
    final bus = world.active.single;
    runUntil(world, () => bus.state == BusState.looping);
    expect(bus.s, lessThan(world.config.busSpeed * 2));
    expect(world.loopOccupancy, 1);
  });

  test('buses never come closer than minGap', () {
    final world = worldOf(
      columns: [
        [y, ...n(r, 12)],
      ],
      lanes: [
        [r, r, r],
        [y],
      ],
    );
    final layout = world.layout;
    for (var i = 0; i < 3000; i++) {
      world.tapLane(0);
      world.step();
      final fronts = [
        for (final bus in world.active)
          if (bus.state == BusState.looping) bus.s,
      ]..sort();
      for (var j = 0; j < fronts.length && fronts.length > 1; j++) {
        final next = fronts[(j + 1) % fronts.length];
        expect(
          layout.distanceAhead(fronts[j], next),
          greaterThanOrEqualTo(world.config.minGap),
        );
      }
    }
    expect(
      world.active.where((bus) => bus.state == BusState.looping),
      hasLength(3),
    );
  });

  test('a full bus leaves at the exit and frees its place', () {
    final world = worldOf(
      columns: [n(r, 4), n(b, 4)],
      lanes: [
        [r],
        [b],
      ],
    );
    world.tapLane(0);
    final bus = world.active.single;
    runUntil(world, () => bus.state == BusState.leaving);
    expect(bus.passengerCount, 4);
    runUntil(world, () => bus.state == BusState.exiting);
    expect(world.loopOccupancy, 0);
    runUntil(world, () => world.active.isEmpty);
    expect(bus.state, BusState.gone);
  });

  group('when no passenger of a color is left', () {
    final world = worldOf(
      columns: [n(r, 2), n(b, 4)],
      lanes: [
        [r],
        [r],
        [b],
      ],
    );

    test('the bus leaves without being full, and the depot sends '
        'the other buses of that color away', () {
      world.tapLane(0);
      final bus = world.active.single;
      runUntil(world, () => bus.state == BusState.leaving);
      expect(bus.passengerCount, 2);
      expect(world.depot.front(1), isNull);
      expect(world.depot.front(2)?.color, b);
      expect(world.status, GameStatus.playing);
    });
  });

  test('the level is won when every column is empty', () {
    final world = worldOf(
      columns: [
        [r, r, b, b],
        [b, b, r, r],
      ],
      lanes: [
        [r],
        [b],
      ],
    );
    world.tapLane(0);
    world.tapLane(1);
    runUntil(world, () => world.status != GameStatus.playing);
    expect(world.status, GameStatus.won);
    expect(world.remainingPassengers, 0);
    expect(world.tapLane(0), TapResult.notPlaying);
  });

  group('jam', () {
    test('a full loop with no match for any curb passenger jams after '
        'jamTicks', () {
      final world = worldOf(
        columns: [
          [...n(r, 4), ...n(g, 4)],
        ],
        lanes: [
          [g],
          [r],
        ],
        maxLoopBuses: 1,
      );
      world.tapLane(0);
      for (var i = 1; i < world.config.jamTicks; i++) {
        world.step();
        expect(world.status, GameStatus.playing);
      }
      world.step();
      expect(world.status, GameStatus.jammed);
    });

    test('a bus on its way that matches a curb passenger is no jam', () {
      final world = worldOf(
        columns: [
          [...n(r, 4), ...n(g, 4)],
        ],
        lanes: [
          [g],
          [r],
        ],
        maxLoopBuses: 1,
      );
      world.tapLane(1);
      runUntil(world, () => world.loopOccupancy == 0);
      expect(world.status, GameStatus.playing);
      world.tapLane(0);
      runUntil(world, () => world.status != GameStatus.playing);
      expect(world.status, GameStatus.won);
    });
  });
}
