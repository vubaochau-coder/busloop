import 'package:flutter/rendering.dart';

import 'pixel_draw.dart';

/// Fills its whole size with [color], corner pixels cut off: the plain
/// pixel background of a pressed or picked row.
class PixelFillPainter extends CustomPainter {
  const PixelFillPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) =>
      PixelDraw.notched(canvas, Offset.zero & size, color);

  @override
  bool shouldRepaint(PixelFillPainter old) => old.color != color;
}
