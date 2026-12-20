import 'world.dart';

/// Columns fall towards their curb (roadmap 4.5).
final class Gravity {
  const Gravity();

  void apply(World world) {
    for (final column in world.columns) {
      column.applyGravity(world.config.gravity);
    }
  }
}
