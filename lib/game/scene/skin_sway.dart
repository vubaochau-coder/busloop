import '../../economy/bus_skin.dart';
import '../motion/pose.dart';
import 'body_spring.dart';
import 'bus_phase.dart';
import 'lot_scene.dart';
import 'skin_trails.dart';
import 'visual_bus.dart';

/// The bodies of the buses on the road, each moving in the way of the skin
/// (roadmap 10, [BodySpring]). Only pictures: traffic goes by
/// [LotScene.poseOf], drawing by [bodyOf].
final class SkinSway {
  final Map<int, BodySpring> _springs = {};

  /// The longest step: after a pause the bodies go on from where they were.
  static const double maxStep = 0.05;

  void update(LotScene scene, BusSkin skin, double dt) {
    final seen = <int>{};
    for (final bus in scene.buses) {
      seen.add(bus.bus.id);
      _springs
          .putIfAbsent(bus.bus.id, BodySpring.new)
          .advance(
            skin,
            dt.clamp(0, maxStep),
            turn: scene.turnOf(bus),
            backing: SkinTrails.backing(bus, scene.clock),
            onRoad: SkinTrails.onRoad(bus.phase),
          );
    }
    _springs.removeWhere((id, _) => !seen.contains(id));
  }

  /// Where [bus] is drawn now.
  Pose bodyOf(LotScene scene, VisualBus bus, BusSkin skin) {
    final pose = scene.poseOf(bus);
    final spring = _springs[bus.bus.id];
    if (spring == null || bus.phase == BusPhase.lifting) return pose;
    return spring.bodyAt(
      pose,
      skin,
      bus.bus.length,
      scene.planner.layout.busTile / 16,
      now: scene.clock,
      seed: bus.bus.id,
    );
  }

  /// Whether race car [bus] slides now, its tires smoking.
  bool drifting(VisualBus bus) {
    final spring = _springs[bus.bus.id];
    return spring != null &&
        SkinTrails.onRoad(bus.phase) &&
        spring.swing.abs() > BodySpring.driftSwing;
  }

  void clear() => _springs.clear();
}
