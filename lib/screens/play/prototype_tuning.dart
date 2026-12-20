import '../../engine/legacy/math/fixed_point.dart';
import '../../engine/legacy/simulation/sim_config.dart';

/// Values the prototype lets the tester change while playing (roadmap stage
/// 3), in friendly units. Turned into a [SimConfig] for the engine.
final class PrototypeTuning {
  const PrototypeTuning({
    this.busTilesPerSecond = 4,
    this.gravityTilesPerSecond2 = 40,
    this.boardIntervalTicks = 5,
  });

  final double busTilesPerSecond;
  final double gravityTilesPerSecond2;
  final int boardIntervalTicks;

  PrototypeTuning copyWith({
    double? busTilesPerSecond,
    double? gravityTilesPerSecond2,
    int? boardIntervalTicks,
  }) => PrototypeTuning(
    busTilesPerSecond: busTilesPerSecond ?? this.busTilesPerSecond,
    gravityTilesPerSecond2:
        gravityTilesPerSecond2 ?? this.gravityTilesPerSecond2,
    boardIntervalTicks: boardIntervalTicks ?? this.boardIntervalTicks,
  );

  SimConfig toConfig() {
    final speed = (busTilesPerSecond * 1000).round();
    return SimConfig(
      busSpeed: unitsPerTick(speed),
      leavingSpeed: unitsPerTick(speed * 5 ~/ 4),
      gravity: unitsPerTickSquared((gravityTilesPerSecond2 * 1000).round()),
      boardIntervalTicks: boardIntervalTicks,
    );
  }
}
