import '../math/rng.dart';
import '../model/bus.dart';
import '../model/bus_color.dart';
import '../model/heading.dart';
import '../model/lot.dart';
import 'generator_params.dart';

/// Places the buses of a level in the lot (roadmap 8.1). Colors come later
/// ([BusColor.red] for now).
final class LotBuilder {
  const LotBuilder();

  static const int maxTries = 6000;

  /// One attempt: the buses, or null when they do not fit, the lot cannot
  /// be cleared, or too few buses are blocked.
  List<Bus>? build(GeneratorParams params, Rng rng) {
    final buses = _place(params, rng);
    if (buses == null) return null;
    final lot = Lot(width: params.width, height: params.height, buses: buses);
    final blocked = buses.length - lot.freeBuses.length;
    if (blocked * 100 < params.minBlockedPercent * buses.length) return null;
    return isClearable(lot) ? buses : null;
  }

  /// Whether removing every bus that can drive out, again and again,
  /// empties [lot]. Taking a bus out only opens ways, so a clearable lot
  /// always has a bus that can drive out.
  static bool isClearable(Lot lot) {
    final rest = lot.copy();
    while (!rest.isEmpty) {
      final free = rest.freeBuses;
      if (free.isEmpty) return false;
      free.forEach(rest.remove);
    }
    return true;
  }

  List<Bus>? _place(GeneratorParams params, Rng rng) {
    final taken = List.filled(params.width * params.height, false);
    final buses = <Bus>[];
    for (var t = 0; t < maxTries && buses.length < params.busCount; t++) {
      final bus = _randomBus(params, rng, buses.length);
      final tiles = bus.tiles;
      if (tiles.any((tile) => taken[tile.$2 * params.width + tile.$1])) {
        continue;
      }
      for (final (x, y) in tiles) {
        taken[y * params.width + x] = true;
      }
      buses.add(bus);
    }
    return buses.length == params.busCount ? buses : null;
  }

  Bus _randomBus(GeneratorParams params, Rng rng, int id) {
    final length = rng.nextInt(100) < params.longPercent ? 3 : 2;
    final horizontal = rng.nextInt(2) == 0;
    final spanX = horizontal ? length : 1;
    final spanY = horizontal ? 1 : length;
    final x = rng.nextInt(params.width - spanX + 1);
    final y = rng.nextInt(params.height - spanY + 1);
    final forward = rng.nextInt(2) == 0;
    final heading = horizontal
        ? (forward ? Heading.right : Heading.left)
        : (forward ? Heading.down : Heading.up);
    return Bus(
      id: id,
      x: x,
      y: y,
      length: length,
      heading: heading,
      color: BusColor.red,
    );
  }
}
