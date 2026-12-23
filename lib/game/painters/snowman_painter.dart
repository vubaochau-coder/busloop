import 'dart:ui';

import '../ambience/day_phase.dart';
import '../sprites/snowman_pixels.dart';
import 'snow_cover_painter.dart';

/// A snowman standing on the snow (roadmap 6.2), in the light of [phase]
/// like the lying snow. [pixel] is one sprite pixel.
final class SnowmanPainter {
  const SnowmanPainter({required this.pixel, this.phase = DayPhase.day});

  final double pixel;
  final DayPhase phase;

  /// Pixels wide and high.
  static const width = 14;
  static const height = 15;

  /// Draws the snowman with the middle of its bottom row on [foot].
  void paint(Canvas canvas, Offset foot) {
    final p = pixel;
    final left = foot.dx - width / 2 * p;
    final top = foot.dy - height * p;
    final fill = Paint()..isAntiAlias = false;
    for (var row = 0; row < snowmanPixels.length; row++) {
      final line = snowmanPixels[row];
      for (var col = 0; col < line.length; col++) {
        final color = snowmanColors[line[col]];
        if (color == null) continue;
        fill.color = SnowCoverPainter.lit(color, phase);
        canvas.drawRect(
          Rect.fromLTWH(left + col * p, top + row * p, p, p),
          fill,
        );
      }
    }
  }
}
