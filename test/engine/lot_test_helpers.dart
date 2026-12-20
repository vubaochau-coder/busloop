import 'package:busloop/engine/level/level_spec.dart';
import 'package:busloop/engine/model/bus.dart';
import 'package:busloop/engine/model/bus_color.dart';
import 'package:busloop/engine/model/heading.dart';

const red = BusColor.red;
const blue = BusColor.blue;
const yellow = BusColor.yellow;
const green = BusColor.green;

Bus bus(int id, int x, int y, int length, Heading heading, BusColor color) =>
    Bus(id: id, x: x, y: y, length: length, heading: heading, color: color);

LevelSpec level({
  int width = 4,
  int height = 4,
  required List<Bus> buses,
  required List<List<BusColor>> columns,
  int bayCount = 5,
  int seed = 0,
}) => LevelSpec(
  width: width,
  height: height,
  buses: buses,
  columns: columns,
  bayCount: bayCount,
  seed: seed,
);

/// 4 × 4 lot: R1 (red) and R2 (red) can leave, B1 (blue) is blocked by R2.
/// Columns hold 8 red and 4 blue passengers; two bays.
LevelSpec sampleLevel() => level(
  buses: [
    bus(1, 0, 0, 2, Heading.up, red),
    bus(2, 1, 0, 2, Heading.down, blue),
    bus(3, 1, 2, 2, Heading.down, red),
  ],
  columns: [
    [red, red, blue, blue],
    [red, red, red, red],
    [blue, blue, red, red],
  ],
  bayCount: 2,
);
