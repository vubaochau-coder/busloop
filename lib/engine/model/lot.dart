import 'bus.dart';
import 'lock_kind.dart';

/// The parking lot: a [width] × [height] grid where each tile is empty or
/// covered by exactly one bus (roadmap 4.1).
final class Lot {
  Lot({required this.width, required this.height, required Iterable<Bus> buses})
    : _owner = List.filled(width * height, -1) {
    for (final bus in buses) {
      _add(bus);
    }
  }

  final int width;
  final int height;

  /// Buses by id, in the order they were added (deterministic iteration).
  final Map<int, Bus> _buses = {};

  /// Id of the bus covering each tile (row by row), or -1.
  final List<int> _owner;

  List<Bus> get buses => List.unmodifiable(_buses.values);

  bool get isEmpty => _buses.isEmpty;

  Bus? busById(int id) => _buses[id];

  bool contains(int x, int y) => x >= 0 && y >= 0 && x < width && y < height;

  /// The bus covering tile ([x], [y]), if any.
  Bus? busAt(int x, int y) {
    if (!contains(x, y)) return null;
    final id = _owner[y * width + x];
    return id < 0 ? null : _buses[id];
  }

  /// The first bus in front of [bus] on its way to the lot edge, or null
  /// when the way out is clear (roadmap 4.2).
  Bus? blockerOf(Bus bus) {
    var (x, y) = bus.front;
    while (true) {
      x += bus.heading.dx;
      y += bus.heading.dy;
      if (!contains(x, y)) return null;
      final other = busAt(x, y);
      if (other != null) return other;
    }
  }

  /// Whether [bus] still hides its color: it is a hidden bus and a bus
  /// stands in its way (roadmap 4.11). Once shown it never hides again,
  /// since buses only leave the lot.
  bool isHidden(Bus bus) => bus.hidden && blockerOf(bus) != null;

  /// Buses hiding their color now.
  List<Bus> get hiddenBuses => [
    for (final bus in _buses.values)
      if (isHidden(bus)) bus,
  ];

  /// Buses that can drive out now.
  List<Bus> get freeBuses => [
    for (final bus in _buses.values)
      if (blockerOf(bus) == null) bus,
  ];

  /// Buses a tap sends to the station now: free and not locked (roadmap
  /// 4.12).
  List<Bus> get tappableBuses => [
    for (final bus in _buses.values)
      if (bus.lock == null && blockerOf(bus) == null) bus,
  ];

  /// Whether some bus is still locked.
  bool get hasLock => _buses.values.any((bus) => bus.lock != null);

  /// The bus locked with [lock], if any.
  Bus? lockedWith(LockKind lock) {
    for (final bus in _buses.values) {
      if (bus.lock == lock) return bus;
    }
    return null;
  }

  void remove(Bus bus) {
    if (_buses.remove(bus.id) == null) {
      throw ArgumentError.value(bus, 'bus', 'not in the lot');
    }
    for (final (x, y) in bus.tiles) {
      _owner[y * width + x] = -1;
    }
  }

  /// Swaps in [bus] for the bus with the same id and tiles (booster Recolor).
  void replace(Bus bus) {
    if (!_buses.containsKey(bus.id)) {
      throw ArgumentError.value(bus, 'bus', 'not in the lot');
    }
    _buses[bus.id] = bus;
  }

  /// An independent copy, for the generator to try moves.
  Lot copy() => Lot(width: width, height: height, buses: _buses.values);

  void _add(Bus bus) {
    for (final (x, y) in bus.tiles) {
      if (!contains(x, y) || _owner[y * width + x] >= 0) {
        throw ArgumentError.value(bus, 'bus', 'outside the lot or overlapping');
      }
      _owner[y * width + x] = bus.id;
    }
    _buses[bus.id] = bus;
  }
}
