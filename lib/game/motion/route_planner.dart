import 'dart:math' as math;
import 'dart:ui';

import '../../engine/model/bus.dart';
import '../../engine/model/heading.dart';
import '../layout/scene_layout.dart';
import 'easing.dart';
import 'path_track.dart';
import 'pose.dart';

/// The ways buses move between the lot and the station (roadmap 4.8). Buses
/// drive in on the half of the road near the lot, wait at the gate beside
/// their bay until it is clear and turn in; full buses back out onto the
/// half near the station and drive off to the right.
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

  /// Seconds to drive [track]: a short start, then about 11 tiles a second.
  double driveSeconds(PathTrack track) =>
      0.35 + track.length / (layout.tile * 11.5);

  /// The bus standing in the lot.
  Pose lotPose(Bus bus) {
    final span = bus.length - 1;
    final center = bus.heading.isHorizontal
        ? layout.tileCenter(bus.x + span / 2, bus.y.toDouble())
        : layout.tileCenter(bus.x.toDouble(), bus.y + span / 2);
    return Pose(center, _angleOf(bus.heading));
  }

  /// The bus parked in [bay] of [bayCount], nose towards the zone.
  Pose parkPose(int bay, int bayCount, int length) =>
      Pose(layout.parkCenter(bay, bayCount, length), 0);

  /// From the lot, forwards out to the ring road, up to the near half of
  /// the road and along it to the gate beside [bay].
  PathTrack drive(Bus bus, int bay, int bayCount) {
    final start = lotPose(bus).center;
    final near = layout.roadInY;
    final left = layout.lotLeft - layout.ring / 2;
    final right = layout.lotLeft + _lotWidth + layout.ring / 2;
    final bottom = layout.lotBottom + layout.ring / 2;
    final points = <Offset>[start];
    switch (bus.heading) {
      case Heading.up:
        points.add(Offset(start.dx, near));
      case Heading.right:
        points.addAll([Offset(right, start.dy), Offset(right, near)]);
      case Heading.left:
        points.addAll([Offset(left, start.dy), Offset(left, near)]);
      case Heading.down:
        final side = start.dx < layout.lotLeft + _lotWidth / 2 ? left : right;
        points.addAll([
          Offset(start.dx, bottom),
          Offset(side, bottom),
          Offset(side, near),
        ]);
    }
    final joined = points.last.dx;
    final bayX = layout.bayX(bay, bayCount);
    final side = joined > bayX ? 1 : -1;
    points.add(Offset(bayX + side * layout.tile * 1.4, near));
    return PathTrack.through(points, layout.tile * 1.1);
  }

  /// From the gate at [from] (where [drive] ended), round the corner and
  /// up into [bay].
  PathTrack enter(Offset from, int bay, int bayCount, int length) {
    final park = layout.parkCenter(bay, bayCount, length);
    return PathTrack.through([
      from,
      Offset(park.dx, layout.roadInY),
      park,
    ], layout.tile * 0.9);
  }

  /// [k] of the way (0 to 1) out of [bay]: backs out onto the half of the
  /// road near the station turning right, then speeds off the right of the screen.
  Pose leavePose(int bay, int bayCount, int length, double k) {
    final park = layout.parkCenter(bay, bayCount, length);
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

  double get _lotWidth => layout.lotWidth * layout.tile;

  static double _angleOf(Heading heading) => switch (heading) {
    Heading.up => 0,
    Heading.right => math.pi / 2,
    Heading.down => math.pi,
    Heading.left => 3 * math.pi / 2,
  };
}
