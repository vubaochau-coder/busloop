import 'package:flutter/rendering.dart';

import 'pixel_palette.dart';

/// A pixel-art box: an outline one [PixelPalette.unit] thick with notched
/// corners, a face with a highlight line on top and, for buttons, a hard
/// shadow [depth] units deep under it. [openBottom] keeps the bottom
/// corners square, for a sheet that runs off the screen.
class PixelFramePainter extends CustomPainter {
  const PixelFramePainter({
    required this.face,
    required this.highlight,
    this.depth = 0,
    this.pressed = false,
    this.openBottom = false,
  });

  final Color face;
  final Color highlight;
  final int depth;
  final bool pressed;
  final bool openBottom;

  static const double _u = PixelPalette.unit;

  @override
  void paint(Canvas canvas, Size size) {
    final drop = depth * _u;
    final paint = Paint();
    final body = Rect.fromLTWH(0, 0, size.width, size.height - drop);
    if (drop > 0 && !pressed) {
      _notched(canvas, body.shift(Offset(0, drop)), paint, PixelPalette.shadow);
    }
    final box = pressed ? body.shift(Offset(0, drop)) : body;
    _notched(canvas, box, paint, PixelPalette.outline);
    final inner = openBottom
        ? Rect.fromLTRB(box.left + _u, box.top + _u, box.right - _u, box.bottom)
        : box.deflate(_u);
    _notched(canvas, inner, paint, face);
    canvas.drawRect(
      Rect.fromLTWH(inner.left + _u, inner.top, inner.width - 2 * _u, _u),
      paint..color = highlight,
    );
  }

  /// [rect] in [color] without its corner pixels.
  void _notched(Canvas canvas, Rect rect, Paint paint, Color color) {
    paint.color = color;
    final bottomCut = openBottom ? 0.0 : _u;
    canvas
      ..drawRect(
        Rect.fromLTRB(rect.left + _u, rect.top, rect.right - _u, rect.bottom),
        paint,
      )
      ..drawRect(
        Rect.fromLTRB(
          rect.left,
          rect.top + _u,
          rect.right,
          rect.bottom - bottomCut,
        ),
        paint,
      );
  }

  @override
  bool shouldRepaint(PixelFramePainter old) =>
      old.face != face ||
      old.highlight != highlight ||
      old.depth != depth ||
      old.pressed != pressed ||
      old.openBottom != openBottom;
}
