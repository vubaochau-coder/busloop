import 'dart:math' as math;
import 'dart:ui';

import '../../engine/legacy/simulation/world.dart';
import '../effects/arena_effects.dart';
import '../sprites/sprite_sheet.dart';
import 'zone_painter.dart';

/// Draws the passengers jumping onto buses and the exhaust puffs.
final class EffectsPainter {
  const EffectsPainter(this.effects);

  final ArenaEffects effects;

  static const _pixel = 1 / 16;

  void paint(Canvas canvas, World world) {
    _paintPuffs(canvas);
    _paintJumps(canvas, world);
  }

  void _paintJumps(Canvas canvas, World world) {
    final sheet = SpriteSheet.instance;
    for (final jump in effects.jumps) {
      final bus = world.active.where((bus) => bus.id == jump.busId).firstOrNull;
      final to = bus == null ? null : effects.buses.centerOf(world, bus);
      if (to == null) continue;
      final from = ZonePainter.curbCenter(world, jump.column);
      final t = jump.age / ArenaEffects.jumpSeconds;
      final lift = math.sin(t * math.pi) * 0.9;
      final at = Offset.lerp(from, to, t)! - Offset(0, lift);
      canvas.drawImageRect(
        sheet.passengers[jump.color]!,
        const Rect.fromLTWH(0, 0, 16, 16),
        Rect.fromCenter(center: at, width: 1, height: 1),
        SpriteSheet.paintFor(),
      );
    }
  }

  void _paintPuffs(Canvas canvas) {
    for (final puff in effects.puffs) {
      final t = puff.age / ArenaEffects.puffSeconds;
      final side = (3 + (t * 3).floor()) * _pixel;
      canvas.drawRect(
        Rect.fromCenter(center: puff.position, width: side, height: side),
        Paint()
          ..color = Color.from(
            alpha: 0.7 * (1 - t),
            red: 0.92,
            green: 0.92,
            blue: 0.9,
          ),
      );
    }
  }
}
