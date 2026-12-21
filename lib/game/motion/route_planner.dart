import 'dart:math' as math;
import 'dart:ui';

import '../../engine/model/bus.dart';
import '../../engine/model/heading.dart';
import '../layout/scene_layout.dart';
import 'easing.dart';
import 'path_track.dart';
import 'pose.dart';

/// The ways buses move between the lot and the station (roadmap 4.8). Buses
/// go one way round the ring, up its L lane and right along the near half
/// of the road, wait at the gate of their bay until it is clear and turn
/// in; full buses back out onto the half near the station and drive off to
/// the right.
final class RoutePlanner {
  const RoutePlanner(this.layout);

  final SceneLayout layout;

  /// Seconds a bus takes to back out of its bay and drive off screen.
  static const double leaveSeconds = 1.3;

  /// Share of [leaveSeconds] spent backing out of the bay.
  static const double backingShare = 0.45;

  /// Seconds the crane takes to carry a bus to the station.
  static const double craneSeconds = 1.0;

  /// Seconds from the gate into the bay.
  static const double enterSeconds = 0.55;

  /// Longest drive from the lot to the gate: longer routes speed up.
  static const double maxDriveSeconds = 2.2;

  /// Seconds to drive [track]: a short start, then about 11 tiles a second,
  /// faster on a long way round.
  double driveSeconds(PathTrack track) =>
      math.min(0.35 + track.length / (layout.tile * 11.5), maxDriveSeconds);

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

  /// From the lot, forwards out to the side of the ring the bus faces,
  /// then one way round it, T → R → B → L, up L to the road Đ, and along
  /// it to the gate of [bay] (roadmap 4.8). The ring's L lane lines up
  /// with bay 0, so a bus for it stops at the gate facing up.
  PathTrack drive(Bus bus, int bay) {
    final start = lotPose(bus).center;
    final l = layout;
    final top = l.ringTopY;
    final bottom = l.ringBottomY;
    final left = l.ringLeftX;
    final right = l.ringRightX;
    final points = <Offset>[start];
    switch (bus.heading) {
      case Heading.up:
        points.addAll([
          Offset(start.dx, top),
          Offset(right, top),
          Offset(right, bottom),
          Offset(left, bottom),
        ]);
      case Heading.right:
        points.addAll([
          Offset(right, start.dy),
          Offset(right, bottom),
          Offset(left, bottom),
        ]);
      case Heading.down:
        points.addAll([Offset(start.dx, bottom), Offset(left, bottom)]);
      case Heading.left:
        points.add(Offset(left, start.dy));
    }
    points.add(Offset(left, l.roadInY));
    if (bay > 0) points.add(gateOf(bay));
    return PathTrack.through(points, l.tile * 0.6);
  }

  /// Where a bus waits for [bay] to clear: on the near half of the road,
  /// short of the bay, or for bay 0 at the top of the L lane.
  Offset gateOf(int bay) => bay == 0
      ? Offset(layout.ringLeftX, layout.roadInY)
      : Offset(layout.bayX(bay) - layout.tile * 0.9, layout.roadInY);

  /// From the gate at [from] (where [drive] ended), round the corner and
  /// up into [bay].
  PathTrack enter(Offset from, int bay, int length) {
    final park = layout.parkCenter(bay, length);
    return PathTrack.through([
      from,
      if (bay > 0) Offset(park.dx, layout.roadInY),
      park,
    ], layout.tile * 0.8);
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
    final end = layout.size.width + layout.tile * 3;
    return Pose(
      Offset(turn.dx + (end - turn.dx) * t * t, turn.dy),
      math.pi / 2,
    );
  }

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
