import '../simulation/game_status.dart';
import '../simulation/world.dart';

/// "+1 Xe Vòng": one more bus may take a place on the loop until the end of
/// the level (roadmap 4.7). Once per level: 5 → 6 places is enough for the
/// six colors. Also ends a jam, since another bus can now be sent.
final class ExtraLoopPlaceCommand {
  const ExtraLoopPlaceCommand();

  /// Places this booster may add in one level.
  static const int maxPerLevel = 1;

  bool canApply(World world) =>
      world.status != GameStatus.won &&
      world.extraLoopPlaces < maxPerLevel &&
      world.depot.busCount > 0;

  bool apply(World world) {
    if (!canApply(world)) return false;
    world
      ..extraLoopPlaces += 1
      ..maxLoopBuses += 1
      ..status = GameStatus.playing
      ..stuckTicks = 0;
    return true;
  }
}
