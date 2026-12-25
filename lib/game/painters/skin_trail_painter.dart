import 'dart:ui';

import '../ambience/day_phase.dart';
import '../scene/dust_puff.dart';
import '../scene/skin_trails.dart';

/// Draws what a race car leaves on the road (roadmap 10): dark tire marks
/// on the bends, under every bus, and puffs of dust behind it. [pixel] is
/// one sprite pixel.
final class SkinTrailPainter {
  const SkinTrailPainter(this.pixel, {this.phase = DayPhase.day});

  final double pixel;
  final DayPhase phase;

  static const _rubber = Color(0xFF0E1014);
  static const _dustDay = Color(0xFFD8D0C0);
  static const _dustNight = Color(0xFF8A8C96);

  /// The tire marks, drawn on the road before any bus.
  void paintMarks(Canvas canvas, SkinTrails trails, double now) {
    final paint = Paint()..strokeWidth = pixel * 2;
    for (final mark in trails.marks) {
      paint.color = _rubber.withValues(alpha: 0.6 * mark.strengthAt(now));
      canvas.drawLine(mark.from, mark.to, paint);
    }
  }

  /// The dust, drawn behind the buses on the road.
  void paintDust(Canvas canvas, SkinTrails trails) {
    final color = phase == DayPhase.night ? _dustNight : _dustDay;
    final paint = Paint()..isAntiAlias = false;
    for (final puff in trails.puffs) {
      final k = puff.progress;
      final side = puff.size * (1 + k * 1.6);
      paint.color = color.withValues(alpha: 0.5 * (1 - k));
      canvas.drawRect(_snapped(puff, side), paint);
    }
  }

  /// [puff] as a square of [side], on whole sprite pixels so it stays
  /// pixel art.
  Rect _snapped(DustPuff puff, double side) {
    final x = (puff.position.dx / pixel).roundToDouble() * pixel;
    final y = (puff.position.dy / pixel).roundToDouble() * pixel;
    final s = (side / pixel).roundToDouble() * pixel;
    return Rect.fromCenter(center: Offset(x, y), width: s, height: s);
  }
}
