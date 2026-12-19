import '../simulation/world.dart';
import 'booster_kind.dart';
import 'clear_curb_command.dart';
import 'extra_loop_place_command.dart';
import 'shuffle_lanes_command.dart';

/// Runs the command of a [BoosterKind].
final class BoosterCommands {
  const BoosterCommands();

  bool canApply(World world, BoosterKind kind) => switch (kind) {
    BoosterKind.clearCurb => const ClearCurbCommand().canApply(world),
    BoosterKind.extraLoopPlace => const ExtraLoopPlaceCommand().canApply(world),
    BoosterKind.shuffleLanes => const ShuffleLanesCommand().canApply(world),
  };

  bool apply(World world, BoosterKind kind) => switch (kind) {
    BoosterKind.clearCurb => const ClearCurbCommand().apply(world),
    BoosterKind.extraLoopPlace => const ExtraLoopPlaceCommand().apply(world),
    BoosterKind.shuffleLanes => const ShuffleLanesCommand().apply(world),
  };
}
