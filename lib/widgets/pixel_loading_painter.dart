import 'package:flutter/rendering.dart';

import 'pixel_draw.dart';
import 'pixel_palette.dart';

/// Paints `PixelLoadingWidget`: eight pixel blocks in a ring, a gold one
/// at [frame] (0 to 7) with a fading tail behind it.
class PixelLoadingPainter extends CustomPainter {
  const PixelLoadingPainter(this.frame);

  final int frame;

  static const double _u = PixelDraw.u;

  /// Side of the whole ring.
  static const double side = 14 * _u;

  /// Top-left corner of each block, in units, clockwise from the top.
  static const _spots = [
    (5, 0),
    (9, 1),
    (10, 5),
    (9, 9),
    (5, 10),
    (1, 9),
    (0, 5),
    (1, 1),
  ];

  /// Colors from the head of the tail to the unlit blocks.
  static const _tail = [
    Color(0xFFF6C531),
    Color(0xFFB88A12),
    Color(0xFF6B5A2A),
    Color(0xFF4A4F57),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < _spots.length; i++) {
      final (x, y) = _spots[i];
      final behind = (frame - i) % _spots.length;
      final color = _tail[behind < _tail.length ? behind : _tail.length - 1];
      final block = Rect.fromLTWH(x * _u, y * _u, 4 * _u, 4 * _u);
      PixelDraw.notched(canvas, block, PixelPalette.outline);
      PixelDraw.fill(canvas, block.deflate(_u), color);
    }
  }

  @override
  bool shouldRepaint(PixelLoadingPainter old) => old.frame != frame;
}
