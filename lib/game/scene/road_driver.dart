import 'dart:math' as math;

import '../motion/bus_box.dart';
import '../motion/pose.dart';
import 'bus_phase.dart';
import 'clear_way.dart';
import 'tap_order.dart';
import 'visual_bus.dart';

/// Drives buses from the lot to the gate and into their bay like traffic
/// (roadmap 4.8): each speeds up to its top speed and brakes to a stop
/// where it must, and never drives into a bus in its way: it slows down
/// and queues behind it. A bus driving off keeps its whole way out to
/// itself. A bus on the road goes before one still coming out of the lot:
/// that one merges only where the road stays clear a little way back.
final class RoadDriver {
  RoadDriver({
    required this.tile,
    required this.footprint,
    required this.inLotAt,
  }) {
    _order = TapOrder(
      tile: tile,
      step: lookStep * tile,
      reach: (lotLookTiles + 3) * tile,
      feet: _feet,
      box: _box,
    );
  }

  late final TapOrder _order;

  final double tile;

  /// Whether a bus standing at a pose is still all in the lot.
  final bool Function(VisualBus bus, Pose pose) inLotAt;

  /// Where a bus stands now, and for a bus driving off, everywhere it is
  /// still going to be.
  final List<Pose> Function(VisualBus bus) footprint;

  /// Seconds to reach cruise speed (and to brake from it).
  static const double speedUpSeconds = 0.3;

  /// How far ahead a bus looks, in tiles, and in what steps; a bus still
  /// in the lot looks further, to wait there rather than half out.
  static const double lookTiles = 3;
  static const double lotLookTiles = 6;
  static const double lookStep = 0.1;

  /// Room kept between two buses, in tiles.
  static const double spacing = 0.2;

  /// How far ahead of a bus on the road a merging bus keeps clear: at
  /// least [mergeTiles] tiles, or as far as that bus goes in
  /// [mergeSeconds].
  static const double mergeTiles = 2.5;
  static const double mergeSeconds = 0.6;

  /// How far ahead of a bus on the road others keep clear, in tiles: room
  /// for it to swing its back round the next corner.
  static const double swingTiles = 2;

  /// Moves [bus] on along its road by [dt] seconds at most [top] fast,
  /// stopping at the end of the road only when [stop]; [order] holds every
  /// bus on screen, earliest sent first.
  void move(
    VisualBus bus,
    List<VisualBus> order,
    double dt, {
    required double top,
    required bool stop,
  }) {
    final accel = top / speedUpSeconds;
    final left = bus.track.length - bus.travelled;
    var room = _room(bus, order);
    // Like at a crossing: wait in the lot rather than half out of it.
    if (room.isFinite && inLot(bus)) room = math.min(room, _toLotEdge(bus));
    if (stop) room = math.min(room, left);
    final brake = math.sqrt(2 * accel * math.max(0, room));
    bus.speed = math.min(math.min(bus.speed + accel * dt, top), brake);
    bus.travelled += math.min(bus.speed * dt, room);
    _looks.remove(bus);
    _order.forget(bus);
    _feets.remove(bus);
    _inLot.remove(bus);
  }

  /// Whether [bus] has not put its nose out of the lot yet.
  bool inLot(VisualBus bus) => _inLot[bus] ??=
      bus.phase == BusPhase.waiting || inLotAt(bus, _feet(bus).first);

  /// Where [bus] stands (see [footprint]), worked out once per driver.
  List<Pose> _feet(VisualBus bus) => _feets[bus] ??= footprint(bus);

  final Map<VisualBus, List<Pose>> _feets = {};
  final Map<VisualBus, bool> _inLot = {};

  /// How far [bus] can drive before its nose leaves the lot.
  double _toLotEdge(VisualBus bus) {
    final track = bus.track;
    for (var d = bus.travelled; d <= track.length; d += lookStep * tile) {
      if (!inLotAt(bus, track.poseAt(d))) {
        return math.max(0, d - bus.travelled - lookStep * tile);
      }
    }
    return double.infinity;
  }

  /// Whether [path] of [bus] stays clear of every bus in [others] (sent
  /// earliest first): of where it stands, or with [ways], of the way it
  /// still has to go (see [ClearWay]).
  bool clear(
    VisualBus bus,
    List<Pose> path,
    Iterable<VisualBus> others, {
    bool ways = false,
  }) => ClearWay(
    tile: tile,
    feet: _feet,
    way: _way,
    box: _box,
    atLotSpot: _atLotSpot,
  ).check(bus, path, others, ways: ways);

  /// Everywhere [bus] still goes: the rest of its road, or for a bus
  /// driving off, its way out.
  List<Pose> _way(VisualBus bus) {
    if (!bus.moves) return _feet(bus);
    return bus.track.posesFrom(bus.travelled, lookStep * tile);
  }

  /// Distance [bus] can drive before it would touch a bus in its way.
  /// Two buses that already touch (a crane drop, a bay opened under a
  /// bus) part with the one sent first driving on.
  double _room(VisualBus bus, List<VisualBus> order) {
    var room = double.infinity;
    final here = _box(bus, _feet(bus).first);
    final index = order.indexOf(bus);
    for (final other in order) {
      if (identical(other, bus) || !other.onGround) continue;
      // A bus turning in only minds the others turning in or driving off:
      // the rest keep clear of its way.
      if (bus.turning && !other.turning) continue;
      final first = index < order.indexOf(other);
      if (_passes(bus, other, first: first)) continue;
      final hit = _hit(bus, other, later: !first);
      if (hit == null || hit >= room) continue;
      // Never wait for a bus sent after this one that waits for it.
      if (first && _waitsFor(other, bus)) continue;
      final touching = here.overlaps(_box(other, _feet(other).first));
      if (touching && first) continue;
      room = hit;
    }
    return room;
  }

  /// Whether [bus] drives on past [other] as past a bus parked in the lot
  /// (the lot keeps every way out clear of those): [other] has not left
  /// its lot spot yet, and was sent after [bus], or waits for the crane
  /// while [bus] is out of the lot. [other] waits for it.
  bool _passes(VisualBus bus, VisualBus other, {required bool first}) {
    return _atLotSpot(other) && (first || (other.craned && !inLot(bus)));
  }

  /// Whether [bus] stands still in front of [other].
  bool _waitsFor(VisualBus bus, VisualBus other) {
    if (bus.speed > tile / 10) return false;
    final hit = _hit(bus, other, later: true);
    return hit != null && hit <= lookStep * tile;
  }

  /// Where [other] stands, as [bus] must keep clear of it: all the way
  /// still ahead of a bus turning into its bay (or driving off, see
  /// [footprint]); and the way just ahead of a moving [other] (where a
  /// bus swings its back round a corner) when [other] is ahead on the
  /// road, or when both are in the lot and [other] was sent first; further ahead while [bus]
  /// still comes out of the lot and [other] drives on the road; except
  /// where [bus] already stands.
  List<BusBox> _obstacle(VisualBus bus, VisualBus other, bool later) {
    if (other.phase == BusPhase.entering && !bus.turning) {
      return [for (final pose in _way(other)) _box(other, pose)];
    }
    // Buses go in the order tapped (see [TapOrder]).
    final kept = later ? _order.kept(bus, other, still: _atLotSpot(bus)) : null;
    if (kept != null) return kept;
    // A bus sent earlier that waits in the lot keeps its way out to
    // itself: buses sent after it never stop in that way, unless they
    // already stand in it (then they drive off first).
    final lotWay = other.lotWay;
    if (later && lotWay != null && other.phase == BusPhase.waiting) {
      final way = [
        for (final pose in [..._feet(other), ...lotWay]) _box(other, pose),
      ];
      final here = _box(bus, _feet(bus).first);
      if (!way.any(here.overlaps)) return way;
    }
    final boxes = [
      for (final pose in _feet(other)) _box(other, pose),
      // Behind a bus turning in, keep off where it turns away from this
      // bus's road: there its back swings wide.
      if (later && bus.turning && other.phase == BusPhase.entering)
        ..._order.apart(bus, other),
    ];
    final reach = _reach(bus, other, later);
    if (reach == 0) return boxes;
    final track = other.track;
    final end = math.min(track.length, other.travelled + reach);
    final ahead = [
      for (var d = other.travelled; d <= end; d += lookStep * tile)
        track.poseAt(d),
    ];
    // Where [bus] already stands in that way, [other] waits for it.
    final here = _box(bus, _feet(bus).first);
    final blocks = ahead.any(
      (p) => _box(other, p, spaced: true).overlaps(here),
    );
    return blocks ? boxes : [...boxes, for (final p in ahead) _box(other, p)];
  }

  /// How far ahead of [other] [bus] keeps clear, or 0 for none.
  double _reach(VisualBus bus, VisualBus other, bool later) {
    if (!other.moves) return 0;
    if (inLot(other)) return later && inLot(bus) ? swingTiles * tile : 0;
    // Merging, a bus tapped earlier goes first: a later one yields to it.
    if (inLot(bus)) {
      if (!later) return 0;
      return math.max(mergeTiles * tile, other.speed * mergeSeconds);
    }
    // A bus on the road minds the swing only of a bus ahead of it.
    return other.left < bus.left ? swingTiles * tile : 0;
  }

  /// How far [bus] can drive along its road before touching [other], or
  /// null when [other] is not in the way.
  double? _hit(VisualBus bus, VisualBus other, {required bool later}) {
    final steps = _look(bus);
    if (steps.isEmpty) return null;
    // Only what lies within reach of the way looked along.
    final at = steps.first.center;
    final reach = steps.length * lookStep * tile + 4 * tile;
    final there = [
      for (final box in _obstacle(bus, other, later))
        if ((box.center - at).distance <= reach) box,
    ];
    if (there.isEmpty) return null;
    for (var i = 0; i < steps.length; i++) {
      // Stop short of the first touching step: the last clear one.
      if (there.any(steps[i].overlaps)) {
        return math.max(0, (i - 1) * lookStep * tile);
      }
    }
    return null;
  }

  /// The ground [bus] covers, with [spacing] in front, at each step of the
  /// way it looks along; worked out once per driver.
  List<BusBox> _look(VisualBus bus) => _looks[bus] ??= [
    for (
      var d = bus.travelled;
      d <= math.min(bus.track.length, bus.travelled + _lookTiles(bus) * tile);
      d += lookStep * tile
    )
      _box(bus, bus.track.poseAt(d), spaced: true),
  ];

  final Map<VisualBus, List<BusBox>> _looks = {};

  double _lookTiles(VisualBus bus) => inLot(bus) ? lotLookTiles : lookTiles;

  /// The ground [bus] covers at [pose]; when [spaced], with [spacing]
  /// more in front.
  BusBox _box(VisualBus bus, Pose pose, {bool spaced = false}) => BusBox.of(
    bus.bus.length,
    pose,
    tile,
    extra: spaced ? spacing * tile / 2 : 0,
  );

  bool _atLotSpot(VisualBus bus) =>
      bus.phase == BusPhase.waiting ||
      (bus.phase == BusPhase.driving && bus.travelled == 0 && inLot(bus));
}
