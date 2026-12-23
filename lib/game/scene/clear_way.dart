import '../motion/bus_box.dart';
import '../motion/pose.dart';
import 'bus_phase.dart';
import 'same_road.dart';
import 'visual_bus.dart';

/// Whether a bus may set off along a way at once, turning into its bay or
/// driving off, without running into another bus (roadmap 4.8).
final class ClearWay {
  ClearWay({
    required this.tile,
    required this.feet,
    required this.way,
    required this.box,
    required this.atLotSpot,
  });

  final double tile;

  /// Where a bus stands (first pose) and, driving off, still goes.
  final List<Pose> Function(VisualBus bus) feet;

  /// Everywhere a bus still goes.
  final List<Pose> Function(VisualBus bus) way;

  /// The ground a bus covers at a pose; when spaced, with room in front.
  final BusBox Function(VisualBus bus, Pose pose, {bool spaced}) box;

  /// Whether a bus has not left its lot spot yet.
  final bool Function(VisualBus bus) atLotSpot;

  /// Whether [path] of [bus] stays clear of every bus in [others] (sent
  /// earliest first): of where it stands, or with [ways], of the way it
  /// still has to go (see [_kept]).
  bool check(
    VisualBus bus,
    List<Pose> path,
    Iterable<VisualBus> others, {
    bool ways = false,
  }) {
    final boxes = [for (final pose in path) box(bus, pose)];
    // A bus sent later only stops [bus] where they would run right into
    // each other: a back swinging over it round a corner is let be
    // (roadmap 4.8).
    final cores = [for (final pose in path) _core(bus, pose)];
    var earlier = true;
    for (final other in others) {
      if (identical(other, bus)) earlier = false;
      if (identical(other, bus) || !other.onGround) continue;
      final (poses, reach) = ways
          ? _kept(bus, path, other, earlier: earlier)
          : ([feet(other).first], path.length);
      final loose = ways && !earlier;
      final mine = loose ? cores : boxes;
      for (final pose in poses) {
        final there = loose ? _core(other, pose) : box(other, pose);
        if (mine.take(reach).any(there.overlaps)) return false;
      }
    }
    return true;
  }

  /// The middle of the ground [bus] covers at [pose]: [swingTiles] in
  /// from every side.
  BusBox _core(VisualBus bus, Pose pose) {
    final full = box(bus, pose);
    final cut = swingTiles * tile;
    return BusBox(
      pose,
      halfLength: full.halfLength - cut,
      halfWidth: full.halfWidth - cut,
    );
  }

  /// How far a back may swing over a bus sent later, in tiles.
  static const double swingTiles = 0.35;

  /// Where [other] keeps [bus], about to drive [path], off, and how many
  /// steps of [path] it minds: all the way still ahead of a bus turning
  /// in or driving off, else where it stands; nothing of a bus sent after
  /// [bus] (not [earlier]) still in its lot spot, as in [RoadDriver]. [bus]
  /// follows a bus turning in ahead on [path] like traffic (roadmap 4.8):
  /// that bus keeps clear only where [path] joins its road, and up to
  /// where it stands, its way on from where it leaves [path].
  (List<Pose>, int) _kept(
    VisualBus bus,
    List<Pose> path,
    VisualBus other, {
    required bool earlier,
  }) {
    if (!earlier && atLotSpot(other)) return (const <Pose>[], 0);
    final here = feet(other).first;
    final same = SameRoad(tile);
    final at = other.phase == BusPhase.entering ? same.at(path, here) : -1;
    if (at >= 0) {
      final road = other.track.posesFrom(0, tile / 10);
      final join = path.indexWhere((pose) => same.along(road, pose));
      final spaced = box(other, here, spaced: true);
      final boxes = [for (final pose in path.take(join + 1)) box(bus, pose)];
      if (boxes.any(spaced.overlaps)) return ([here], join + 1);
      final ahead = way(other);
      final apart = ahead.indexWhere((pose) => !same.along(path, pose));
      return (apart < 0 ? const <Pose>[] : ahead.sublist(apart), at);
    }
    return (other.turning ? way(other) : [here], path.length);
  }
}
