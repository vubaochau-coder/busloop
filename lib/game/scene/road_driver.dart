import 'dart:math' as math;
import 'dart:ui';

import '../motion/bus_box.dart';
import '../motion/pose.dart';
import '../sprites/bus_pixels.dart';
import 'bus_phase.dart';
import 'same_road.dart';
import 'visual_bus.dart';

/// Drives buses from the lot to the gate and into their bay like traffic
/// (roadmap 4.8): each speeds up to its top speed and brakes to a stop
/// where it must, and never drives into a bus in its way: it slows down
/// and queues behind it. A bus driving off keeps its whole way out to
/// itself. A bus on the road goes before one still coming out of the lot:
/// that one merges only where the road stays clear a little way back.
final class RoadDriver {
  const RoadDriver({
    required this.tile,
    required this.footprint,
    required this.inLotAt,
  });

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
  }

  /// Whether [bus] has not put its nose out of the lot yet.
  bool inLot(VisualBus bus) =>
      bus.phase == BusPhase.waiting || inLotAt(bus, footprint(bus).first);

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
  /// still has to go (see [_kept]).
  bool clear(
    VisualBus bus,
    List<Pose> path,
    Iterable<VisualBus> others, {
    bool ways = false,
  }) {
    final boxes = [for (final pose in path) _box(bus, pose)];
    var earlier = true;
    for (final other in others) {
      if (identical(other, bus)) earlier = false;
      if (identical(other, bus) || !_onGround(other)) continue;
      final (poses, reach) = ways
          ? _kept(bus, path, other, earlier: earlier)
          : ([footprint(other).first], path.length);
      for (final pose in poses) {
        final there = _box(other, pose);
        if (boxes.take(reach).any(there.overlaps)) return false;
      }
    }
    return true;
  }

  /// Where [other] keeps [bus], about to drive [path], off, and how many
  /// steps of [path] it minds: all the way still ahead of a bus turning
  /// in or driving off, else where it stands; nothing of a bus sent after
  /// [bus] (not [earlier]) still in its lot spot, as in [_passes]. [bus]
  /// follows a bus turning in ahead on [path] like traffic (roadmap 4.8):
  /// that bus keeps clear only where [path] joins its road, and up to
  /// where it stands, its way on from where it leaves [path].
  (List<Pose>, int) _kept(
    VisualBus bus,
    List<Pose> path,
    VisualBus other, {
    required bool earlier,
  }) {
    if (!earlier && _atLotSpot(other)) return (const <Pose>[], 0);
    final here = footprint(other).first;
    final same = SameRoad(tile);
    final at = other.phase == BusPhase.entering ? same.at(path, here) : -1;
    if (at >= 0) {
      final road = other.track.posesFrom(0, lookStep * tile);
      final join = path.indexWhere((pose) => same.along(road, pose));
      final spaced = _box(other, here, spaced: true);
      final boxes = [for (final pose in path.take(join + 1)) _box(bus, pose)];
      if (boxes.any(spaced.overlaps)) return ([here], join + 1);
      final way = _way(other);
      final apart = way.indexWhere((pose) => !same.along(path, pose));
      return (apart < 0 ? const <Pose>[] : way.sublist(apart), at);
    }
    return (_turning(other) ? _way(other) : [here], path.length);
  }

  /// Everywhere [bus] still goes: the rest of its road, or for a bus
  /// driving off, its way out.
  List<Pose> _way(VisualBus bus) {
    if (!_moves(bus)) return footprint(bus);
    return bus.track.posesFrom(bus.travelled, lookStep * tile);
  }

  /// Distance [bus] can drive before it would touch a bus in its way.
  /// Two buses that already touch (a crane drop, a bay opened under a
  /// bus) part with the one sent first driving on.
  double _room(VisualBus bus, List<VisualBus> order) {
    var room = double.infinity;
    final here = _box(bus, footprint(bus).first);
    final index = order.indexOf(bus);
    for (final other in order) {
      if (identical(other, bus) || !_onGround(other)) continue;
      // A bus turning in only minds the others turning in or driving off:
      // the rest keep clear of its way.
      if (_turning(bus) && !_turning(other)) continue;
      final first = index < order.indexOf(other);
      if (_passes(bus, other, first: first)) continue;
      final hit = _hit(bus, other, later: !first);
      if (hit == null || hit >= room) continue;
      // Never wait for a bus sent after this one that waits for it.
      if (first && _waitsFor(other, bus)) continue;
      final touching = here.overlaps(_box(other, footprint(other).first));
      if (touching && first) continue;
      room = hit;
    }
    return room;
  }

  /// Whether [bus] drives on past [other] as past a bus parked in the lot
  /// (the lot keeps every way out clear of those): [other] has not left
  /// its lot spot yet, and was sent after [bus] or [bus] is out of the
  /// lot. [other] waits for it.
  bool _passes(VisualBus bus, VisualBus other, {required bool first}) {
    return _atLotSpot(other) && (first || !inLot(bus));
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
    if (other.phase == BusPhase.entering && !_turning(bus)) {
      return [for (final pose in _way(other)) _box(other, pose)];
    }
    // A bus sent earlier that waits in the lot keeps its way out to
    // itself: buses sent after it never stop in that way, unless they
    // already stand in it (then they drive off first).
    final lotWay = other.lotWay;
    if (later && lotWay != null && other.phase == BusPhase.waiting) {
      final way = [
        for (final pose in [...footprint(other), ...lotWay]) _box(other, pose),
      ];
      final here = _box(bus, footprint(bus).first);
      if (!way.any(here.overlaps)) return way;
    }
    final boxes = [for (final pose in footprint(other)) _box(other, pose)];
    final reach = _reach(bus, other, later);
    if (reach == 0) return boxes;
    final track = other.track;
    final end = math.min(track.length, other.travelled + reach);
    final ahead = [
      for (var d = other.travelled; d <= end; d += lookStep * tile)
        track.poseAt(d),
    ];
    // Where [bus] already stands in that way, [other] waits for it.
    final here = _box(bus, footprint(bus).first);
    final blocks = ahead.any(
      (p) => _box(other, p, spaced: true).overlaps(here),
    );
    return blocks ? boxes : [...boxes, for (final p in ahead) _box(other, p)];
  }

  /// How far ahead of [other] [bus] keeps clear, or 0 for none.
  double _reach(VisualBus bus, VisualBus other, bool later) {
    if (!_moves(other)) return 0;
    if (inLot(other)) return later && inLot(bus) ? swingTiles * tile : 0;
    if (inLot(bus)) {
      return math.max(mergeTiles * tile, other.speed * mergeSeconds);
    }
    // A bus on the road minds the swing only of a bus ahead of it.
    return _left(other) < _left(bus) ? swingTiles * tile : 0;
  }

  /// How far [bus] can drive along its road before touching [other], or
  /// null when [other] is not in the way.
  double? _hit(VisualBus bus, VisualBus other, {required bool later}) {
    final there = _obstacle(bus, other, later);
    final track = bus.track;
    final look = inLot(bus) ? lotLookTiles : lookTiles;
    final end = math.min(track.length, bus.travelled + look * tile);
    for (var d = bus.travelled; d <= end; d += lookStep * tile) {
      final box = _box(bus, track.poseAt(d), spaced: true);
      // Stop short of the first touching step: the last clear one.
      if (there.any(box.overlaps)) {
        return math.max(0, d - bus.travelled - lookStep * tile);
      }
    }
    return null;
  }

  /// The ground [bus] covers at [pose]; when [spaced], with [spacing]
  /// more in front.
  BusBox _box(VisualBus bus, Pose pose, {bool spaced = false}) {
    final extra = spaced ? spacing * tile / 2 : 0.0;
    final front = Offset(math.sin(pose.angle), -math.cos(pose.angle));
    return BusBox(
      Pose(pose.center + front * extra, pose.angle),
      halfLength: busPixelLength(bus.bus.length) / 32 * tile + extra,
      halfWidth: 15 / 32 * tile,
    );
  }

  bool _atLotSpot(VisualBus bus) =>
      bus.phase == BusPhase.waiting ||
      (bus.phase == BusPhase.driving && bus.travelled == 0 && inLot(bus));

  /// How far [bus] still drives along its road.
  static double _left(VisualBus bus) => bus.track.length - bus.travelled;

  /// Buses turning into a bay or driving off: their way is kept clear.
  static bool _turning(VisualBus bus) =>
      bus.phase == BusPhase.entering || bus.phase == BusPhase.leaving;

  static bool _moves(VisualBus bus) =>
      bus.phase == BusPhase.driving ||
      bus.phase == BusPhase.entering ||
      bus.phase == BusPhase.waiting;

  /// Buses that take up room on the ground: all but those in the air or
  /// gone.
  static bool _onGround(VisualBus bus) =>
      bus.phase != BusPhase.lifting && bus.phase != BusPhase.gone;
}
