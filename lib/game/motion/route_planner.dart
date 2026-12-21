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

  /// Longest drive from the lot to the gate on a clear road: longer
  /// routes go faster.
  static const double maxDriveSeconds = 2.2;

  /// Top speed along [track], in logical pixels a second: about 11 tiles
  /// a second, faster on a long way round.
  double cruiseSpeed(PathTrack track) =>
      math.max(layout.tile * 11.5, track.length / (maxDriveSeconds - 0.35));

  /// Top speed from the gate into a bay.
  double get enterSpeed => layout.tile * 9;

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
  /// then one way round it, T → R → B → L, and up L to the gate (roadmap
  /// 4.8).
  PathTrack drive(Bus bus) {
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
    points.add(gate(bus.length));
    return PathTrack.through(points, l.tile * 0.6);
  }

  /// Where a bus of [length] waits for its bay: at the top of the L lane,
  /// its nose at the opening in the fence, off the road (roadmap 4.8).
  /// It lies above every lot row, so buses only ever drive up to it.
  Offset gate(int length) => Offset(
    layout.ringLeftX,
    layout.roadBottom + busPixelLength(length) / 32 * layout.tile,
  );

  /// From the gate at [from] up onto the road and into [bay]: straight up
  /// for bay 0, which lines up with the L lane; for the others right along
  /// the near half of the road, then up.
  PathTrack enter(Offset from, int bay, int length) {
    final park = layout.parkCenter(bay, length);
    return PathTrack.through([
      from,
      if (bay > 0) ...[
        Offset(from.dx, layout.roadInY),
        Offset(park.dx, layout.roadInY),
      ],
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
