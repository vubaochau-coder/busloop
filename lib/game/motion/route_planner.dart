import 'dart:math' as math;
import 'dart:ui';

import '../../engine/model/bus.dart';
import '../../engine/model/heading.dart';
import '../layout/scene_layout.dart';
import '../sprites/bus_pixels.dart';
import 'easing.dart';
import 'path_track.dart';
import 'pose.dart';

/// The ways buses move between the lot and the station (roadmap 4.8). Buses
/// queue on the ring for their turn: up its L lane to the gate, the
/// opening in the fence, or left along T; then up through the opening onto
/// the road, right along its near half and into the bay. Full buses back out
/// onto the half near the station and drive off to the right.
final class RoutePlanner {
  const RoutePlanner(this.layout);

  final SceneLayout layout;

  /// Seconds a bus takes to back out of its bay and drive off screen.
  static const double leaveSeconds = 1.3;

  /// Share of [leaveSeconds] spent backing out of the bay.
  static const double backingShare = 0.45;

  /// Seconds the crane takes to carry a bus to the station.
  static const double craneSeconds = 1.0;

  /// Top speed on the road, in tiles a second: the same on every route,
  /// a long way round takes longer (roadmap 4.8).
  static const double cruiseTiles = 8;

  /// Top speed along [track], in logical pixels a second.
  double cruiseSpeed(PathTrack track) => layout.tile * cruiseTiles;

  /// Top speed from the gate into a bay: the same as on the road.
  double get enterSpeed => layout.tile * cruiseTiles;

  /// The bus standing in the lot.
  Pose lotPose(Bus bus) {
    final span = bus.length - 1;
    final center = bus.heading.isHorizontal
        ? layout.tileCenter(bus.x + span / 2, bus.y.toDouble())
        : layout.tileCenter(bus.x.toDouble(), bus.y + span / 2);
    return Pose(center, _angleOf(bus.heading));
  }

  /// The bus parked in [bay], nose towards the zone.
  Pose parkPose(int bay, int length) => Pose(layout.parkCenter(bay, length), 0);

  /// From the lot the shortest way to where the bus waits for its turn to
  /// drive into its bay (roadmap 4.8). A bus facing down or left goes left
  /// along B and up L to the gate on top of L; a bus facing up goes up onto
  /// T, one facing right up R and onto T, and drives left along T to
  /// [hold], just right of L, queueing behind the buses there; or, facing
  /// up with no room to turn left before there, it goes a little further
  /// ([_holdUp]) or waits facing up at the edge of the lot ([waitUp]).
  PathTrack drive(Bus bus) {
    final start = lotPose(bus).center;
    final l = layout;
    final points = <Offset>[start];
    final hold = this.hold(bus.length);
    switch (bus.heading) {
      case Heading.up:
        final end = _holdUp(start.dx, hold);
        points.addAll(
          start.dx - end.dx < l.tile * _leastTurn
              ? [waitUp(bus)]
              : [Offset(start.dx, l.ringTopY), end],
        );
      case Heading.right:
        points.addAll([
          Offset(l.ringRightX, start.dy),
          Offset(l.ringRightX, l.ringTopY),
          hold,
        ]);
      case Heading.down:
        points.addAll([
          Offset(start.dx, l.ringBottomY),
          Offset(l.ringLeftX, l.ringBottomY),
          gate(bus.length),
        ]);
      case Heading.left:
        points.addAll([Offset(l.ringLeftX, start.dy), gate(bus.length)]);
    }
    return PathTrack.through(points, l.tile * 0.6);
  }

  /// Where a bus of [length] coming along T waits for its turn: facing
  /// left, its nose just clear of the L lane.
  Offset hold(int length) => Offset(
    layout.ringLeftX +
        layout.ring / 2 +
        (busPixelLength(length) / 32 + 0.5) * layout.tile,
    layout.ringTopY,
  );

  /// Least room to turn left onto T without a jerk, in tiles.
  static const double _leastTurn = 0.5;

  /// Where a bus coming up onto T at [x] waits: at [hold], or further on,
  /// at most with its nose at the edge of the L lane, to turn in a wide
  /// bend.
  Offset _holdUp(double x, Offset hold) {
    final edge = hold.dx - layout.tile / 2;
    return Offset((x - layout.tile * 0.6).clamp(edge, hold.dx), hold.dy);
  }

  /// Where [bus], facing up too close to the L lane, waits for its turn:
  /// in the first row of the lot, off the T lane.
  Offset waitUp(Bus bus) =>
      layout.tileCenter(bus.x.toDouble(), (bus.length - 1) / 2);

  /// Where a bus of [length] waits for its bay: at the top of the L lane,
  /// its nose at the opening in the fence, off the road (roadmap 4.8).
  /// It lies above every lot row, so buses only ever drive up to it.
  Offset gate(int length) => Offset(
    layout.ringLeftX,
    layout.roadBottom + busPixelLength(length) / 32 * layout.tile,
  );

  /// From where a bus waits ([from]: the gate on L, [hold] on T, or
  /// [waitUp] in the lot, from where it first turns left onto T) up
  /// through the opening onto the road and into [bay]: straight up for
  /// bay 0, which lines up with the L lane; for the others right along the
  /// near half of the road, then up.
  PathTrack enter(Pose from, int bay, int length) {
    final l = layout;
    final park = l.parkCenter(bay, length);
    final at = from.center;
    final left = l.ringLeftX;
    final onL = (at.dx - left).abs() < l.tile / 4;
    final inLot = at.dy > l.lotTop;
    final out = inLot && !onL ? l.ringTopY : at.dy;
    return PathTrack.through([
      at,
      if (!onL) ...[if (inLot) Offset(at.dx, out), Offset(left, out)],
      if (bay > 0) ...[Offset(left, l.roadInY), Offset(park.dx, l.roadInY)],
      park,
    ], l.tile * 0.8);
  }

  /// [k] of the way (0 to 1) out of [bay]: backs out onto the half of the
  /// road near the station turning right, then speeds off the right of the screen.
  Pose leavePose(int bay, int length, double k) {
    final park = layout.parkCenter(bay, length);
    final turn = Offset(park.dx - layout.tile * 1.1, layout.roadOutY);
    if (k < backingShare) {
      final t = Easing.inOut(k / backingShare);
      final u = 1 - t;
      final x = (u * u + 2 * u * t) * park.dx + t * t * turn.dx;
      final y = u * u * park.dy + (2 * u * t + t * t) * turn.dy;
      return Pose(Offset(x, y), t * math.pi / 2);
    }
    final t = (k - backingShare) / (1 - backingShare);
    // The same run from every bay, so a bus never catches up with one
    // that left before it.
    final end = turn.dx + layout.size.width + layout.tile * 3;
    return Pose(
      Offset(turn.dx + (end - turn.dx) * t * t, turn.dy),
      math.pi / 2,
    );
  }

  /// Where a bus of [length] driving off [bay] goes from [k] of the way
  /// on to the end.
  List<Pose> leaveWay(int bay, int length, double k) => [
    for (var at = k; at <= 1; at += 0.03) leavePose(bay, length, at),
  ];

  /// [k] of the way of the crane: up, over and down into [park].
  Pose cranePose(Pose from, Pose park, double k) {
    final t = Easing.inOut(k);
    final center = Offset.lerp(from.center, park.center, t)!;
    var turn = (park.angle - from.angle) % (2 * math.pi);
    if (turn > math.pi) turn -= 2 * math.pi;
    final lift = math.sin(k.clamp(0.0, 1.0) * math.pi);
    return Pose(center, from.angle + turn * t, scale: 1 + 0.25 * lift);
  }

  static double _angleOf(Heading heading) => switch (heading) {
    Heading.up => 0,
    Heading.right => math.pi / 2,
    Heading.down => math.pi,
    Heading.left => 3 * math.pi / 2,
  };
}
