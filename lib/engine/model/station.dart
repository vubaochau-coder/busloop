import 'parked_bus.dart';

/// The station between the zone and the lot: a row of bays, each empty or
/// holding one bus (roadmap 4.1).
final class Station {
  Station({required int bayCount, int limit = maxBays})
    : _bays = List.filled(bayCount, null, growable: true),
      _limit = limit {
    if (bayCount < 1 || bayCount > maxBays) {
      throw RangeError.range(bayCount, 1, maxBays, 'bayCount');
    }
    if (limit < bayCount || limit > maxBays) {
      throw RangeError.range(limit, bayCount, maxBays, 'limit');
    }
  }

  /// A station in the middle of a level, with [bays] as they were left.
  Station.restored(List<ParkedBus?> bays, {required int limit})
    : _bays = List.of(bays),
      _limit = limit {
    if (bays.isEmpty || limit < bays.length || limit > maxBays) {
      throw RangeError.range(limit, bays.length, maxBays, 'limit');
    }
  }

  /// Bays never go past this, whatever boosters and revives add.
  static const int maxBays = 7;

  int _limit;

  /// Most bays this station may open in this level (roadmap 4.10).
  int get limit => _limit;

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

  bool get canAddBay => bayCount < _limit;

  /// Allows one more bay than [limit] (the VIP bay, roadmap 4.10).
  void raiseLimit() {
    if (_limit >= maxBays) throw StateError('the limit is already $maxBays');
    _limit++;
  }

  void park(int bay, ParkedBus parked) {
    if (_bays[bay] != null) throw StateError('bay $bay is taken');
    _bays[bay] = parked;
  }

  void clear(int bay) => _bays[bay] = null;

  void addBay() {
    if (!canAddBay) throw StateError('the station already has $_limit bays');
    _bays.add(null);
  }

  Station copy() {
    final station = Station(bayCount: 1).._limit = _limit;
    station._bays
      ..clear()
      ..addAll([for (final parked in _bays) parked?.copy()]);
    return station;
  }
}
