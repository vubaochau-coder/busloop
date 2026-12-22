import 'package:flutter/rendering.dart';

import 'pixel_palette.dart';

/// Drawing helpers shared by the pixel controls (roadmap 6.3): boxes
/// with their corner pixels cut off, on the grid of [PixelPalette.unit].
abstract final class PixelDraw {
  static const double u = PixelPalette.unit;

  /// [rect] in [color] without its four corner pixels.
  static void notched(Canvas canvas, Rect rect, Color color) {
    final paint = Paint()..color = color;
    canvas
      ..drawRect(
        Rect.fromLTRB(rect.left + u, rect.top, rect.right - u, rect.bottom),
        paint,
      )
      ..drawRect(
        Rect.fromLTRB(rect.left, rect.top + u, rect.right, rect.bottom - u),
        paint,
      );
  }

  /// A plain rectangle of [color].
  static void fill(Canvas canvas, Rect rect, Color color) =>
      canvas.drawRect(rect, Paint()..color = color);

  /// A framed box like a button: a hard shadow [depth] units under it
  /// (none when [pressed], the box sinking instead), an outline, a [face]
  /// and a [highlight] line on top. [rect] includes the shadow; returns
  /// the box as drawn, outline included.
  static Rect box(
    Canvas canvas,
    Rect rect, {
    required Color face,
    Color? highlight,
    int depth = 0,
    bool pressed = false,
  }) {
    final drop = depth * u;
    final body = Rect.fromLTWH(
      rect.left,
      rect.top,
      rect.width,
      rect.height - drop,
    );
    if (drop > 0 && !pressed) {
      notched(canvas, body.shift(Offset(0, drop)), PixelPalette.shadow);
    }
    final shown = pressed ? body.shift(Offset(0, drop)) : body;
    notched(canvas, shown, PixelPalette.outline);
    final inner = shown.deflate(u);
    notched(canvas, inner, face);
    if (highlight != null) {
      fill(
        canvas,
        Rect.fromLTWH(inner.left + u, inner.top, inner.width - 2 * u, u),
        highlight,
      );
    }
    return shown;
  }

  /// A small bitmap of [rows], one unit per letter, `.` left empty.
  static void glyph(Canvas canvas, List<String> rows, Offset at, Color color) {
    for (var y = 0; y < rows.length; y++) {
      for (var x = 0; x < rows[y].length; x++) {
        if (rows[y][x] == '.') continue;
        fill(canvas, Rect.fromLTWH(at.dx + x * u, at.dy + y * u, u, u), color);
      }
    }
  }

  /// Snaps [value] down to the pixel grid.
  static double snap(double value) => (value / u).floorToDouble() * u;
}
