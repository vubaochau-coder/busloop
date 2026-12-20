import 'package:busloop/engine/legacy/level/level_spec.dart';
import 'package:busloop/engine/model/bus_color.dart';
import 'package:busloop/engine/legacy/simulation/world.dart';

const r = BusColor.red;
const b = BusColor.blue;
const y = BusColor.yellow;
const g = BusColor.green;

/// [count] passengers or buses of [color].
List<BusColor> n(BusColor color, int count) => List.filled(count, color);

World worldOf({
  required List<List<BusColor>> columns,
  required List<List<BusColor>> lanes,
  int capacity = 4,
  int maxLoopBuses = 5,
}) => World.fromSpec(
  LevelSpec(
    columns: columns,
    lanes: lanes,
    capacity: capacity,
    maxLoopBuses: maxLoopBuses,
  ),
);

/// Steps [world] until [done] holds; fails after [maxTicks].
void runUntil(World world, bool Function() done, {int maxTicks = 20000}) {
  for (var i = 0; i < maxTicks; i++) {
    if (done()) return;
    world.step();
  }
  if (!done()) throw StateError('not done after $maxTicks ticks');
}
