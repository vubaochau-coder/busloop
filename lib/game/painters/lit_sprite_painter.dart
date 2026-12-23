import 'dart:ui';

import '../ambience/day_phase.dart';
import 'snow_cover_painter.dart';

/// A small pixel-art prop drawn straight from its pixel map (roadmap 6.2),
/// such as the snowman or the Christmas tree, in the light of [phase]
/// like the lying snow; the letters in [glow] (lights) keep their color
/// at night. [pixel] is one sprite pixel.
final class LitSpritePainter {
  const LitSpritePainter(
    this.rows,
    this.colors, {
    required this.pixel,
    this.phase = DayPhase.day,
    this.glow = const {},
  });

  final List<String> rows;
  final Map<String, Color> colors;
  final double pixel;
  final DayPhase phase;
  final Set<String> glow;

  /// Pixels wide and high.
  int get width => rows.first.length;
  int get height => rows.length;

  /// Draws the prop with the middle of its bottom row on [foot].
  void paintOn(Canvas canvas, Offset foot) => paintAt(
    canvas,
    Offset(foot.dx - width / 2 * pixel, foot.dy - height * pixel),
  );

  /// Draws the prop with its top left corner at [topLeft].
  void paintAt(Canvas canvas, Offset topLeft) {
    final p = pixel;
    final fill = Paint()..isAntiAlias = false;
    for (var row = 0; row < rows.length; row++) {
      final line = rows[row];
      for (var col = 0; col < line.length; col++) {
        final letter = line[col];
        final color = colors[letter];
        if (color == null) continue;
        fill.color = glow.contains(letter)
            ? color
            : SnowCoverPainter.lit(color, phase);
        canvas.drawRect(
          Rect.fromLTWH(topLeft.dx + col * p, topLeft.dy + row * p, p, p),
          fill,
        );
      }
    }
  }
}
