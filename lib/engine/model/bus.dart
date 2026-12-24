import 'bus_color.dart';
import 'heading.dart';

/// A bus parked in the lot: a straight line of [length] tiles starting at
/// ([x], [y]) and running right (horizontal) or down (vertical).
final class Bus {
  const Bus({
    required this.id,
    required this.x,
    required this.y,
    required this.length,
    required this.heading,
    required this.color,
    this.hidden = false,
  });

  /// Stable id in the level.
  final int id;

  /// Top-left tile of the bus.
  final int x;
  final int y;

  /// 2 or 3 tiles.
  final int length;
  final Heading heading;
  final BusColor color;

  /// A hidden bus (roadmap 4.11) shows gray with a `?` while a bus stands
  /// in its way: it shows its color once it can drive out. The engine keeps
  /// no "shown" state: see `Lot.isHidden`.
  final bool hidden;

  /// Seats: two per tile of length (roadmap 4.1).
  int get capacity => 2 * length;

  /// Tiles covered by the bus, from ([x], [y]) along its axis.
  List<(int, int)> get tiles => [
    for (var i = 0; i < length; i++)
      heading.isHorizontal ? (x + i, y) : (x, y + i),
  ];

  /// The tile at the front of the bus.
  (int, int) get front => switch (heading) {
    Heading.right => (x + length - 1, y),
    Heading.down => (x, y + length - 1),
    Heading.up || Heading.left => (x, y),
  };

  /// The same bus painted [newColor] (booster Recolor).
  Bus withColor(BusColor newColor) => Bus(
    id: id,
    x: x,
    y: y,
    length: length,
    heading: heading,
    color: newColor,
    hidden: hidden,
  );

  /// The same bus, hidden until its way out is clear (generator).
  Bus asHidden() => Bus(
    id: id,
    x: x,
    y: y,
    length: length,
    heading: heading,
    color: color,
    hidden: true,
  );

  @override
  String toString() =>
      'Bus($id ${color.name}${hidden ? '?' : ''} $length@$x,$y ${heading.name})';
}
