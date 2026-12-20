import 'package:busloop/engine/legacy/model/bus_state.dart';
import 'package:busloop/engine/legacy/simulation/boarding.dart';
import 'package:test/test.dart';

import 'world_test_helpers.dart';

void main() {
  test('only passengers of the bus color board, one every '
      'boardIntervalTicks', () {
    final world = worldOf(
      columns: [n(r, 20), n(b, 20), n(r, 20)],
      lanes: [
        [r],
        [b],
      ],
      capacity: 20,
    );
    world.tapLane(0);
    final bus = world.active.single;
    final boardedAt = <int>[];
    var count = 0;
    runUntil(world, () {
      if (bus.passengerCount > count) {
        count = bus.passengerCount;
        boardedAt.add(world.tick);
      }
      return bus.isFull;
    });
    for (var i = 1; i < boardedAt.length; i++) {
      expect(
        boardedAt[i] - boardedAt[i - 1],
        greaterThanOrEqualTo(world.config.boardIntervalTicks),
      );
    }
    expect(world.columns[1].passengers, hasLength(20));
  });

  test('takes the matching curb nearest the bus front', () {
    final world = worldOf(
      columns: [n(r, 1), n(r, 1), n(b, 1), n(r, 1)],
      lanes: [
        [r],
        [b],
      ],
    );
    world.tapLane(0);
    final bus = world.active.single
      ..state = BusState.looping
      ..s = world.layout.curbPositions[2] + 100;
    expect(const Boarding().pick(world, bus), same(world.columns[1]));

    bus.s = world.layout.curbPositions[3] + world.config.busLength;
    expect(
      const Boarding().pick(world, bus),
      isNull,
      reason: 'the curb is just behind the bus body',
    );
  });
}
