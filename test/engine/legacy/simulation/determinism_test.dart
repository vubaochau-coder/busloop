import 'package:busloop/engine/legacy/simulation/world.dart';
import 'package:test/test.dart';

import 'world_test_helpers.dart';

/// Plays a fixed script of taps and records every bus position each tick.
List<String> trace() {
  final world = worldOf(
    columns: [
      [r, b, y, r, b, y, r, b],
      [b, y, r, b, y, r, b, y],
      [y, r, b, y, r, b, y, r],
    ],
    lanes: [
      [r, b],
      [y, r],
      [b, y],
    ],
  );
  final log = <String>[];
  for (var i = 0; i < 4000; i++) {
    if (i % 37 == 0) world.tapLane(i % 3);
    world.step();
    log.add(_snapshot(world));
  }
  return log;
}

String _snapshot(World world) => [
  world.status.name,
  for (final bus in world.active)
    '${bus.id}:${bus.state.name}:${bus.s}:${bus.passengerCount}',
  for (final column in world.columns)
    '${column.passengers.length}/${column.fallOffset}',
].join(' ');

void main() {
  test('the same taps on the same ticks give the same game', () {
    expect(trace(), trace());
  });
}
