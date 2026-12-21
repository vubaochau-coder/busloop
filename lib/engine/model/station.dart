import 'parked_bus.dart';

/// The station between the zone and the lot: a row of bays, each empty or
/// holding one bus (roadmap 4.1).
final class Station {
  Station({required int bayCount, required this.columnCount})
    : _bays = List.filled(bayCount, null, growable: true) {
    if (bayCount < 1 || bayCount > maxBays) {
      throw RangeError.range(bayCount, 1, maxBays, 'bayCount');
    }
  }

  /// Bays never go past this, whatever boosters and revives add.
  static const int maxBays = 7;

  /// Number of passenger columns, for the anchor columns.
  final int columnCount;

  final List<ParkedBus?> _bays;

  int get bayCount => _bays.length;

  List<ParkedBus?> get bays => List.unmodifiable(_bays);

  ParkedBus? bayAt(int bay) => _bays[bay];

  /// The leftmost empty bay, or null when the station is full.
  int? get firstEmptyBay {
    final bay = _bays.indexOf(null);
    return bay < 0 ? null : bay;
  }

  bool get isFull => !_bays.contains(null);

  bool get isEmpty => _bays.every((bay) => bay == null);

  bool get canAddBay => bayCount < maxBays;

  /// The column a bay takes passengers from first: the station always
  /// shows all [maxBays] bay places, spread evenly, open or locked, so an
  /// anchor never moves when a bay opens (roadmap 4.10, 7).
  int anchorColumn(int bay) => columnCount * (2 * bay + 1) ~/ (2 * maxBays);

  void park(int bay, ParkedBus parked) {
    if (_bays[bay] != null) throw StateError('bay $bay is taken');
    _bays[bay] = parked;
  }

  void clear(int bay) => _bays[bay] = null;

  void addBay() {
    if (!canAddBay) throw StateError('the station already has $maxBays bays');
    _bays.add(null);
  }

  Station copy() {
    final station = Station(bayCount: 1, columnCount: columnCount);
    station._bays
      ..clear()
      ..addAll([for (final parked in _bays) parked?.copy()]);
    return station;
  }
}
