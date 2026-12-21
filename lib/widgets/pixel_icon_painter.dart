import 'package:flutter/rendering.dart';

import 'pixel_icon.dart';
import 'pixel_icon_pixels.dart';

/// Paints one [PixelIcon] to fill its square, each map pixel a sharp
/// square snapped to whole logical pixels so no seams show between them.
class PixelIconPainter extends CustomPainter {
  const PixelIconPainter(this.icon);

  final PixelIcon icon;

  @override
  void paint(Canvas canvas, Size size) {
    final rows = icon.rows;
    final side = size.shortestSide;
    final cell = side / rows.length;
    final left = (size.width - side) / 2;
    final top = (size.height - side) / 2;
    double edge(double origin, int i) => (origin + i * cell).roundToDouble();
    final paint = Paint()..isAntiAlias = false;
    for (var y = 0; y < rows.length; y++) {
      final row = rows[y];
      for (var x = 0; x < row.length; x++) {
        final color = pixelIconColors[row[x]];
        if (color == null) continue;
        canvas.drawRect(
          Rect.fromLTRB(
            edge(left, x),
            edge(top, y),
            edge(left, x + 1),
            edge(top, y + 1),
          ),
          paint..color = color,
        );
      }
    }
  }

  @override
  bool shouldRepaint(PixelIconPainter old) => old.icon != icon;
}
