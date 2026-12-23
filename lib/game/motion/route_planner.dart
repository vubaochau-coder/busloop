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
/// go one way round the ring and up its L lane to the gate, the opening in
/// the fence, where they queue until their bay is clear; then up onto the
/// road, right along its near half and into the bay. Full buses back out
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
  /// along B and up L to the gate on top of L; a bus facing right goes up
  /// R to [hold], just short of T. T runs under the bays, where buses
  /// turning in swing their back: no room to wait. So a bus facing up, or
  /// facing right in the top rows, waits in the lot (its road ends a pixel
  /// ahead) and drives the whole way, [enter], once its turn comes.
  PathTrack drive(Bus bus) {
    final start = lotPose(bus).center;
    final l = layout;
    final points = <Offset>[start];
    final hold = this.hold(bus.length);
    switch (bus.heading) {
      case Heading.right when start.dy >= hold.dy + l.tile:
        points.addAll([Offset(l.ringRightX, start.dy), hold]);
      case Heading.up || Heading.right:
        points.add(start + Offset(bus.heading.dx * 1.0, bus.heading.dy * 1.0));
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

  /// Where a bus of [length] coming up R waits for its turn: its nose
  /// level with the top of the lot, clear of T.
  Offset hold(int length) => Offset(
    layout.ringRightX,
    layout.lotTop + busPixelLength(length) / 32 * layout.tile,
  );

  /// Where a bus of [length] waits for its bay: at the top of the L lane,
  /// its nose at the opening in the fence, off the road (roadmap 4.8).
  /// It lies above every lot row, so buses only ever drive up to it.
  Offset gate(int length) => Offset(
    layout.ringLeftX,
    layout.roadBottom + busPixelLength(length) / 32 * layout.tile,
  );

  /// From where a bus waits ([from]: the gate, [hold] on R, or its lot
  /// spot) through the opening, up onto the road and into [bay]:
  /// straight up for bay 0, which lines up with the L lane; for the
  /// others right along the near half of the road, then up.
  PathTrack enter(Pose from, int bay, int length) {
    final l = layout;
    final park = l.parkCenter(bay, length);
    final at = from.center;
    final top = l.ringTopY;
    final left = l.ringLeftX;
    final onL = (at.dx - left).abs() < l.tile / 4;
    final right = !onL && math.sin(from.angle) > 0.5;
    return PathTrack.through([
      at,
      if (right) ...[Offset(l.ringRightX, at.dy), Offset(l.ringRightX, top)],
      if (!onL && !right) Offset(at.dx, top),
      if (!onL) Offset(left, top),
      if (bay > 0) ...[Offset(left, l.roadInY), Offset(park.dx, l.roadInY)],
      park,
    ], l.tile * 0.8);
  }

  /// For a bus that waits in the lot ([drive] ends a pixel ahead, see
  /// [drive]): its way into [bay] as far as it still touches the lot;
  /// otherwise null.
  List<Pose>? lotWay(PathTrack drive, int bay, int length) {
    if (drive.length > 2) return null;
    final l = layout;
    final lot = Rect.fromLTRB(
      l.lotLeft,
      l.lotTop,
      l.lotLeft + l.lotWidth * l.tile,
      l.lotBottom,
    );
    final reach = (busPixelLength(length) / 32 + 0.5) * l.tile;
    final way = <Pose>[];
    for (final pose in enter(
      drive.poseAt(drive.length),
      bay,
      length,
    ).posesFrom(0, l.tile / 8)) {
      final c = pose.center;
      final dx = math.max(0.0, math.max(lot.left - c.dx, c.dx - lot.right));
      final dy = math.max(0.0, math.max(lot.top - c.dy, c.dy - lot.bottom));
      if (math.sqrt(dx * dx + dy * dy) > reach) break;
      way.add(pose);
    }
    return way;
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
