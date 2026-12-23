import 'dart:math' as math;

import '../motion/bus_box.dart';
import '../motion/pose.dart';
import 'same_road.dart';
import 'visual_bus.dart';

/// Keeps buses in the order tapped where their ways meet (roadmap 4.8): a
/// bus tapped later never cuts in on the way still ahead of a bus tapped
/// earlier that is not ahead of it yet; it waits, then follows.
final class TapOrder {
  TapOrder({
    required this.tile,
    required this.step,
    required this.reach,
    required this.feet,
    required this.box,
  });

  /// Size of a tile, and of one step along a way, in logical pixels.
  final double tile;
  final double step;

  /// How far from a bus the way of another one counts, in logical pixels.
  final double reach;

  /// Where a bus stands (first pose) and, driving off, still goes.
  final List<Pose> Function(VisualBus bus) feet;

  /// The ground a bus covers at a pose.
  final BusBox Function(VisualBus bus, Pose pose) box;

  final Map<VisualBus, List<Pose>> _rests = {};

  /// The way of [other], tapped before [bus], that [bus] keeps off, or
  /// null for none. Still in its lot spot ([still]), [bus] waits even
  /// where it already stands in that way; out of it, it drives on.
  List<BusBox>? kept(VisualBus bus, VisualBus other, {required bool still}) {
    if (!other.queued || _ahead(bus, other)) return null;
    final way = [for (final pose in _near(bus, other)) box(other, pose)];
    final here = box(bus, feet(bus).first);
    return still || !way.any(here.overlaps) ? way : null;
  }

  /// The way still ahead of [other] near [bus] that leaves the way of
  /// [bus]: there the back of [other] swings wide.
  Iterable<BusBox> apart(VisualBus bus, VisualBus other) {
    final rest = _rest(bus);
    final same = SameRoad(tile);
    return [
      for (final pose in _near(bus, other))
        if (!same.along(rest, pose)) box(other, pose),
    ];
  }

  /// Forgets what was worked out for [bus], after it moved.
  void forget(VisualBus bus) => _rests.remove(bus);

  /// Whether [other] stands on the way [bus] still goes, facing that way.
  bool _ahead(VisualBus bus, VisualBus other) =>
      SameRoad(tile).along(_rest(bus), feet(other).first);

  /// The way still ahead of [other], as far as [bus] may reach it soon.
  List<Pose> _near(VisualBus bus, VisualBus other) {
    final at = feet(bus).first.center;
    return [
      for (final pose in _rest(other))
        if ((pose.center - at).distance <= reach) pose,
    ];
  }

  /// Where [bus] still goes, from where it is into its bay.
  List<Pose> _rest(VisualBus bus) => _rests[bus] ??= _restOf(bus);

  List<Pose> _restOf(VisualBus bus) {
    final route = bus.route ??= [
      ...bus.drive.posesFrom(0, step),
      ...bus.plan.posesFrom(0, step),
    ];
    final skip = bus.enter == null ? 0 : (bus.drive.length / step).ceil() + 1;
    final done = skip + (bus.travelled / step).floor();
    return route.sublist(math.min(done, route.length - 1));
  }
}
