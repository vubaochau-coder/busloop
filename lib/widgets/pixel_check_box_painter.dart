import 'package:flutter/rendering.dart';

import 'pixel_draw.dart';
import 'pixel_palette.dart';

/// A pixel check box 8 units wide: white and empty, or green with a white
/// tick when [checked]. Marks the picked choice of a list.
class PixelCheckBoxPainter extends CustomPainter {
  const PixelCheckBoxPainter({required this.checked});

  final bool checked;

  static const double _u = PixelDraw.u;

  /// Side of the box.
  static const double side = 8 * _u;

  static const _tick = [
    '......',
    '.....w',
    '....ww',
    'w..ww.',
    'wwww..',
    '.ww...',
  ];

  @override
  void paint(Canvas canvas, Size size) {
    const box = Rect.fromLTWH(0, 0, side, side);
    PixelDraw.notched(canvas, box, PixelPalette.outline);
    final inner = box.deflate(_u);
    if (!checked) {
      PixelDraw.notched(canvas, inner, const Color(0xFFFFFFFF));
      PixelDraw.fill(
        canvas,
        Rect.fromLTWH(inner.left + _u, inner.top, inner.width - 2 * _u, _u),
        const Color(0xFFE4DDCB),
      );
      return;
    }
    PixelDraw.notched(canvas, inner, const Color(0xFF3BAA50));
    PixelDraw.glyph(canvas, _tick, inner.topLeft, const Color(0xFFFFFFFF));
  }

  @override
  bool shouldRepaint(PixelCheckBoxPainter old) => old.checked != checked;
}
