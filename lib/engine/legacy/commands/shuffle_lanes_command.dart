import '../../math/rng.dart';
import '../model/bus.dart';
import '../simulation/game_status.dart';
import '../simulation/world.dart';

/// "Xáo Làn": the waiting buses are shuffled between the lanes; every lane
/// keeps its number of buses (roadmap 4.7). The random numbers come from
/// `(level seed, times already shuffled)`, so the same play gives the same
/// result. Only while playing: it cannot end a jam (the loop stays full).
final class ShuffleLanesCommand {
  const ShuffleLanesCommand();

  bool canApply(World world) =>
      world.status == GameStatus.playing && world.depot.busCount >= 2;

  bool apply(World world) {
    if (!canApply(world)) return false;
    final lanes = world.depot.lanes;
    final buses = <Bus>[for (final lane in lanes) ...lane];
    final rng = Rng(
      Rng.mul32(world.seed + 1, 0x9E3779B1) ^
          Rng.mul32(world.shuffleCount + 1, 0x85EBCA6B),
    );
    rng.shuffle(buses);
    var next = 0;
    for (final lane in lanes) {
      for (var i = 0; i < lane.length; i++) {
        lane[i] = buses[next++];
      }
    }
    world.shuffleCount += 1;
    return true;
  }
}
