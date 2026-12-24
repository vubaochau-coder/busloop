import '../lot_cue.dart';
import 'hop.dart';
import 'lot_scene.dart';

/// A passenger landing on their bus (roadmap 4.8, 4.12).
extension LotSceneLanding on LotScene {
  /// [hop] lands: one more seat taken, a pop where they land, and the key
  /// or card they carry flies to its lock or barrier.
  void landHop(Hop hop) {
    hop.bus
      ..seats += 1
      ..pendingHops -= 1;
    final at = poseOf(hop.bus).center;
    effects.landed(hop, at, planner.layout.tile, clock);
    locks.landed(hop, at, planner, clock);
    barriers.landed(hop, at, planner.layout, clock);
    onCue?.call(LotCue.board);
  }
}
