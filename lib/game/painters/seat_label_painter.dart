import 'package:flutter/painting.dart';

/// Draws "seats/capacity" on a bus roof in Nunito ExtraBold, white with a
/// dark outline so it reads on every bus color (roadmap 6.2). Laid-out
/// texts are kept for reuse, since a level only ever shows a few of them.
final class SeatLabelPainter {
  SeatLabelPainter._();

  static final Map<String, (TextPainter, TextPainter)> _cache = {};
  static double _cachedSize = 0;

  static const _outline = Color(0xFF1B1D22);

  /// Height of Nunito digits, in font sizes.
  static const _digitHeight = 0.705;

  /// Paints "[seats]/[capacity]" centered on [center], [fontSize] high.
  static void paint(
    Canvas canvas,
    Offset center,
    int seats,
    int capacity,
    double fontSize,
  ) {
    if (fontSize != _cachedSize) _clear(fontSize);
    final (stroke, fill) = _cache.putIfAbsent(
      '$seats/$capacity',
      () => _layout('$seats/$capacity', fontSize),
    );
    // Center the digits themselves, not the line box with its room for
    // descenders: the baseline sits half a digit height below [center].
    final baseline = fill.computeDistanceToActualBaseline(
      TextBaseline.alphabetic,
    );
    final at =
        center - Offset(fill.width / 2, baseline - fontSize * _digitHeight / 2);
    stroke.paint(canvas, at);
    fill.paint(canvas, at);
  }

  static (TextPainter, TextPainter) _layout(String text, double fontSize) {
    final style = TextStyle(
      fontFamily: 'Nunito',
      fontWeight: FontWeight.w800,
      fontSize: fontSize,
      height: 1,
      letterSpacing: fontSize * 0.02,
    );
    TextPainter painter(TextStyle style) => TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    return (
      painter(
        style.copyWith(
          foreground: Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = fontSize * 0.28
            ..strokeJoin = StrokeJoin.round
            ..color = _outline,
        ),
      ),
      painter(style.copyWith(color: const Color(0xFFFFFFFF))),
    );
  }

  static void _clear(double fontSize) {
    for (final (stroke, fill) in _cache.values) {
      stroke.dispose();
      fill.dispose();
    }
    _cache.clear();
    _cachedSize = fontSize;
  }
}
