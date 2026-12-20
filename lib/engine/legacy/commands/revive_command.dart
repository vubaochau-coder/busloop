import '../simulation/game_status.dart';
import '../simulation/world.dart';
import 'clear_curb_command.dart';

/// Revive after a jam: a free "Hốt Hàng Đáy" (roadmap 4.6, 10). The level may
/// jam again later; reviving again is then allowed.
final class ReviveCommand {
  const ReviveCommand();

  bool canApply(World world) =>
      world.status == GameStatus.jammed &&
      const ClearCurbCommand().canApply(world);

  bool apply(World world) =>
      canApply(world) && const ClearCurbCommand().apply(world);
}
