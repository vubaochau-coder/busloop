import 'package:test/test.dart';

import 'world_test_helpers.dart';

void main() {
  test('a copy plays on exactly like the original, independently', () {
    final world = worldOf(
      columns: [
        [...n(r, 4), ...n(b, 4)],
        [...n(b, 4), ...n(r, 4)],
      ],
      lanes: [
        [r, b],
        [b, r],
      ],
    );
    world.tapLane(0);
    for (var i = 0; i < 300; i++) {
      world.step();
    }
    final copy = world.copy();
    String state(w) => [
      w.tick,
      w.status,
      for (final bus in w.active) '${bus.id}:${bus.s}:${bus.passengerCount}',
      for (final column in w.columns) column.passengers.length,
    ].join(' ');
    expect(state(copy), state(world));
    copy.tapLane(1);
    for (var i = 0; i < 200; i++) {
      copy.step();
    }
    expect(world.active, hasLength(1));
    expect(world.depot.busCount, 3);
    expect(copy.depot.busCount, 2);
  });
}
