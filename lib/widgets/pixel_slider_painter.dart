import 'package:flutter/rendering.dart';

import '../core/title_font.dart';
import 'pixel_draw.dart';
import 'pixel_palette.dart';

/// Paints `PixelSliderWidget`: a pixel groove filled in gold up to a
/// square knob with a hard shadow; while [dragging] the knob sinks and a
/// dark bubble above it shows the [value] in percent.
class PixelSliderPainter extends CustomPainter {
  const PixelSliderPainter({required this.value, required this.dragging});

  /// `0` to `100`.
  final int value;
  final bool dragging;

  static const double _u = PixelDraw.u;

  /// Knob width and height (shadow included).
  static const double knobWidth = 8 * _u;
  static const double knobHeight = 13 * _u;
  static const double _trackHeight = 6 * _u;

  static const _gold = Color(0xFFE0A800);
  static const _goldLight = Color(0xFFFFD24A);
  static const _goldDark = Color(0xFFB88A12);
  static const _groove = Color(0xFFD8CFBA);
  static const _grooveDark = Color(0xFFBFB49C);
  static const _knob = Color(0xFFFBF8EF);
  static const _knobLine = Color(0xFFCFC6B0);
  static const _bubble = Color(0xFF2B2F38);
  static const _bubbleInk = Color(0xFFFFE38E);

  /// Center of the knob for [value] on a slider [width] wide.
  static double knobCenter(double width, int value) =>
      knobWidth / 2 + (width - knobWidth) * value / 100;

  @override
  void paint(Canvas canvas, Size size) {
    final mid = size.height / 2;
    final center = PixelDraw.snap(knobCenter(size.width, value));
    _track(canvas, size.width, PixelDraw.snap(mid - _trackHeight / 2), center);
    final knob = PixelDraw.box(
      canvas,
      Rect.fromLTWH(
        center - knobWidth / 2,
        PixelDraw.snap(mid - knobHeight / 2 + _u),
        knobWidth,
        knobHeight,
      ),
      face: _knob,
      highlight: const Color(0xFFFFFFFF),
      depth: 2,
      pressed: dragging,
    );
    for (final x in [2, 5]) {
      PixelDraw.fill(
        canvas,
        Rect.fromLTWH(knob.left + x * _u, knob.top + 3 * _u, _u, 4 * _u),
        _knobLine,
      );
    }
    if (dragging) _valueBubble(canvas, center, knob.top);
  }

  void _track(Canvas canvas, double width, double top, double fillTo) {
    final outer = Rect.fromLTWH(0, top, width, _trackHeight);
    PixelDraw.notched(canvas, outer, PixelPalette.outline);
    final inner = outer.deflate(_u);
    PixelDraw.fill(canvas, inner, _groove);
    PixelDraw.fill(
      canvas,
      Rect.fromLTWH(inner.left, inner.top, inner.width, _u),
      _grooveDark,
    );
    for (final tick in [25, 50, 75]) {
      final x = PixelDraw.snap(knobCenter(width, tick));
      PixelDraw.fill(
        canvas,
        Rect.fromLTWH(x, inner.bottom - _u, _u, _u),
        _grooveDark,
      );
    }
    final filled = Rect.fromLTRB(inner.left, inner.top, fillTo, inner.bottom);
    if (filled.width <= 0) return;
    PixelDraw.fill(canvas, filled, _gold);
    PixelDraw.fill(
      canvas,
      Rect.fromLTWH(filled.left, filled.top, filled.width, _u),
      _goldLight,
    );
    PixelDraw.fill(
      canvas,
      Rect.fromLTWH(filled.left, filled.bottom - _u, filled.width, _u),
      _goldDark,
    );
  }

  /// The value in a dark box with a pointer, over the knob.
  void _valueBubble(Canvas canvas, double center, double knobTop) {
    const width = 17 * _u;
    const height = 9 * _u;
    final left = PixelDraw.snap(center - width / 2);
    final top = knobTop - height - 3 * _u;
    final box = Rect.fromLTWH(left, top, width, height);
    PixelDraw.notched(canvas, box, PixelPalette.outline);
    PixelDraw.notched(canvas, box.deflate(_u), _bubble);
    final tip = PixelDraw.snap(center - _u);
    PixelDraw.fill(
      canvas,
      Rect.fromLTWH(tip - _u, box.bottom, 4 * _u, _u),
      PixelPalette.outline,
    );
    PixelDraw.fill(
      canvas,
      Rect.fromLTWH(tip, box.bottom - _u, 2 * _u, 2 * _u),
      _bubble,
    );
    PixelDraw.fill(
      canvas,
      Rect.fromLTWH(tip, box.bottom + _u, 2 * _u, _u),
      PixelPalette.outline,
    );
    final text = TextPainter(
      text: TextSpan(
        text: '$value%',
        style: const TextStyle(
          fontFamily: TitleFont.family,
          fontSize: 15,
          color: _bubbleInk,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    text.paint(canvas, box.center - Offset(text.width / 2, text.height / 2));
    text.dispose();
  }

  @override
  bool shouldRepaint(PixelSliderPainter old) =>
      old.value != value || old.dragging != dragging;
}
