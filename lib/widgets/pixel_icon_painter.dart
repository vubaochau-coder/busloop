import 'package:flutter/rendering.dart';

import 'pixel_icon.dart';
import 'pixel_icon_pixels.dart';

/// Paints one [PixelIcon] centred in its square, each map pixel a sharp
/// square.
///
/// With a [devicePixelRatio], every map pixel is the same whole number of
/// physical pixels, so a 16-pixel icon at a size such as 18 or 24 does not
/// mix wide and narrow pixels; the icon shrinks by under one map pixel to
/// fit. Without one (game canvases that are scaled again), edges snap to
/// whole logical pixels.
class PixelIconPainter extends CustomPainter {
  const PixelIconPainter(this.icon, {this.devicePixelRatio});

  final PixelIcon icon;
  final double? devicePixelRatio;

  @override
  void paint(Canvas canvas, Size size) {
    final rows = icon.rows;
    final count = rows.length;
    final ratio = devicePixelRatio;
    final snapped = ratio != null && ratio > 0;
    final cell = snapped ? _physicalCell(size, count, ratio) : null;
    final step = cell ?? size.shortestSide / count;
    final drawn = step * count;
    double origin(double extent) {
      final value = (extent - drawn) / 2;
      return snapped ? (value * ratio).roundToDouble() / ratio : value;
    }

    final left = origin(size.width);
    final top = origin(size.height);
    double edge(double from, int i) {
      final value = from + i * step;
      return snapped ? value : value.roundToDouble();
    }

    final paint = Paint()..isAntiAlias = false;
    for (var y = 0; y < count; y++) {
      final row = rows[y];
      for (var x = 0; x < row.length; x++) {
        final color = pixelIconColors[row[x]];
        if (color == null) continue;
        final rect = Rect.fromLTRB(
          edge(left, x),
          edge(top, y),
          edge(left, x + 1),
          edge(top, y + 1),
        );
        canvas.drawRect(rect, paint..color = color);
      }
    }
  }

  /// The logical width of a map pixel that is a whole number of physical
  /// pixels (at least one) and fits [count] of them in [size].
  static double _physicalCell(Size size, int count, double ratio) {
    final physical = (size.shortestSide * ratio / count).floorToDouble();
    return (physical < 1 ? 1 : physical) / ratio;
  }

  @override
  bool shouldRepaint(PixelIconPainter old) =>
      old.icon != icon || old.devicePixelRatio != devicePixelRatio;
}
