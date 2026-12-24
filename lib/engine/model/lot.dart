import 'barrier.dart';
import 'bus.dart';
import 'lock_kind.dart';

/// The parking lot: a [width] × [height] grid where each tile is empty or
/// covered by exactly one bus (roadmap 4.1).
final class Lot {
  Lot({
    required this.width,
    required this.height,
    required Iterable<Bus> buses,
    Iterable<Barrier> barriers = const [],
  }) : _owner = List.filled(width * height, -1),
       _barriers = List.of(barriers) {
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

  /// Barriers still closed (roadmap 4.12).
  final List<Barrier> _barriers;

  List<Barrier> get barriers => List.unmodifiable(_barriers);

  bool get hasBarrier => _barriers.isNotEmpty;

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

  /// The closed barrier [bus] meets on its way out before any bus, or
  /// null (roadmap 4.12).
  Barrier? barrierOf(Bus bus) {
    if (_barriers.isEmpty) return null;
    var (x, y) = bus.front;
    while (true) {
      for (final barrier in _barriers) {
        if (barrier.stops(x, y, bus.heading)) return barrier;
      }
      x += bus.heading.dx;
      y += bus.heading.dy;
      if (!contains(x, y) || busAt(x, y) != null) return null;
    }
  }

  /// Whether [bus] can drive out now: no bus and no barrier in its way.
  bool canLeave(Bus bus) => blockerOf(bus) == null && barrierOf(bus) == null;

  /// Whether [bus] still hides its color: it is a hidden bus that cannot
  /// drive out yet (roadmap 4.11, 4.12). Once shown it never hides again,
  /// since buses only leave the lot and barriers only open.
  bool isHidden(Bus bus) => bus.hidden && !canLeave(bus);

  /// Buses hiding their color now.
  List<Bus> get hiddenBuses => [
    for (final bus in _buses.values)
      if (isHidden(bus)) bus,
  ];

  /// Buses that can drive out now.
  List<Bus> get freeBuses => [
    for (final bus in _buses.values)
      if (canLeave(bus)) bus,
  ];

  /// Buses a tap sends to the station now: free and not locked (roadmap
  /// 4.12).
  List<Bus> get tappableBuses => [
    for (final bus in _buses.values)
      if (bus.lock == null && canLeave(bus)) bus,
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

  /// Opens the barrier of [lock]; the barrier, or null when there is none.
  Barrier? openBarrier(LockKind lock) {
    final index = _barriers.indexWhere((barrier) => barrier.lock == lock);
    if (index < 0) return null;
    return _barriers.removeAt(index);
  }

  /// An independent copy, for the generator to try moves.
  Lot copy() => Lot(
    width: width,
    height: height,
    buses: _buses.values,
    barriers: _barriers,
  );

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
