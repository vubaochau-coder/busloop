import 'package:flutter/rendering.dart';

import 'pixel_draw.dart';

/// Paints `PixelToggleWidget`: a pixel box, green with a tick when [on],
/// grey with a cross when off, and a square knob at the matching end.
class PixelTogglePainter extends CustomPainter {
  const PixelTogglePainter({required this.on, required this.pressed});

  final bool on;
  final bool pressed;

  static const double _u = PixelDraw.u;

  /// Size of the toggle, its hard shadow included.
  static const Size size = Size(22 * _u, 12 * _u);

  static const _green = Color(0xFF3BAA50);
  static const _greenLight = Color(0xFF6FD07F);
  static const _greenDark = Color(0xFF2A7E3A);
  static const _grey = Color(0xFF9EA2A8);
  static const _greyLight = Color(0xFFB5B8BD);
  static const _greyDark = Color(0xFF7C8087);
  static const _knob = Color(0xFFFBF8EF);
  static const _knobLine = Color(0xFFCFC6B0);

  static const _tick = ['....w', '...ww', 'w.ww.', 'www..', '.w...'];
  static const _cross = ['w...w', '.w.w.', '..w..', '.w.w.', 'w...w'];

  @override
  void paint(Canvas canvas, Size size) {
    final box = PixelDraw.box(
      canvas,
      Offset.zero & PixelTogglePainter.size,
      face: on ? _green : _grey,
      highlight: on ? _greenLight : _greyLight,
      depth: 2,
      pressed: pressed,
    );
    PixelDraw.fill(
      canvas,
      Rect.fromLTWH(
        box.left + 2 * _u,
        box.top + 8 * _u,
        box.width - 4 * _u,
        _u,
      ),
      on ? _greenDark : _greyDark,
    );
    const knobSide = 8 * _u;
    final knobLeft = on ? box.right - _u - knobSide : box.left + _u;
    _knobAt(canvas, Rect.fromLTWH(knobLeft, box.top + _u, knobSide, knobSide));
    // The free side is 12 units wide; the 5-unit glyph sits in its middle.
    final freeLeft = on ? box.left + _u : box.left + _u + knobSide;
    PixelDraw.glyph(
      canvas,
      on ? _tick : _cross,
      Offset(freeLeft + 3 * _u, box.top + 3 * _u),
      on ? const Color(0xFFFFFFFF) : const Color(0xFFE6E7EA),
    );
  }

  void _knobAt(Canvas canvas, Rect knob) {
    PixelDraw.notched(canvas, knob, const Color(0xFF1E2128));
    final face = knob.deflate(_u);
    PixelDraw.notched(canvas, face, _knob);
    PixelDraw.fill(
      canvas,
      Rect.fromLTWH(face.left + _u, face.top, face.width - 2 * _u, _u),
      const Color(0xFFFFFFFF),
    );
    PixelDraw.fill(
      canvas,
      Rect.fromLTWH(face.left + _u, face.bottom - _u, face.width - 2 * _u, _u),
      _knobLine,
    );
    PixelDraw.fill(
      canvas,
      Rect.fromLTWH(face.left + 2 * _u, face.top + 2 * _u, 2 * _u, 2 * _u),
      _knobLine,
    );
  }

  @override
  bool shouldRepaint(PixelTogglePainter old) =>
      old.on != on || old.pressed != pressed;
}
