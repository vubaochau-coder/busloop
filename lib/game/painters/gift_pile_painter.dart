import 'dart:ui';

import '../ambience/day_phase.dart';
import '../sprites/holiday_pixels.dart';
import 'lit_sprite_painter.dart';

/// Three presents at the foot of a Christmas tree (roadmap 6.2): one on
/// each side and one in front, in turn red, green and gold.
final class GiftPilePainter {
  const GiftPilePainter({required this.pixel, required this.phase});

  final double pixel;
  final DayPhase phase;

  /// Draws them round [foot], the middle of the tree's bottom row.
  void paint(Canvas canvas, Offset foot) {
    final p = pixel;
    for (final (i, dx, dy) in [
      (1, -6.0, -1.0),
      (2, 6.0, -1.0),
      (0, 1.0, 1.0),
    ]) {
      LitSpritePainter(
        giftPixels,
        giftColors[i],
        pixel: p,
        phase: phase,
      ).paintOn(canvas, foot + Offset(dx * p, dy * p));
    }
  }
}
