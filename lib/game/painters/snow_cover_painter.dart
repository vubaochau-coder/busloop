import 'dart:ui';

import '../ambience/day_phase.dart';
import 'pixel_noise.dart';

/// Lying snow (roadmap 6.2): uneven layers on roofs, ledges and rails,
/// icicles under eaves and small drifts on the ground. Drawn after the
/// light of the hour, in its own light for [phase], so it stays bright: a
/// cool white by day, rosy at dusk, moonlit blue at night. [pixel] is one
/// sprite pixel; a [seed] keeps each surface's bumps its own.
final class SnowCoverPainter {
  const SnowCoverPainter({required this.pixel, this.phase = DayPhase.day});

  final double pixel;
  final DayPhase phase;

  static const _snow = Color(0xFFF6F9FC);
  static const _shadow = Color(0xFFD3DDEA);
  static const _ice = Color(0xFFDCEBF7);

  /// [color] in the light of [phase].
  static Color lit(Color color, DayPhase phase) {
    final light = switch (phase) {
      DayPhase.day => const Color(0xFFFFFFFF),
      DayPhase.dusk => const Color(0xFFFAE6D8),
      DayPhase.night => const Color(0xFFAEBBE0),
    };
    return Color.from(
      alpha: color.a,
      red: color.r * light.r,
      green: color.g * light.g,
      blue: color.b * light.b,
    );
  }

  Paint _paint(Color color) => Paint()
    ..isAntiAlias = false
    ..color = lit(color, phase);

  /// A layer [thick] pixels deep lying on [y] from [left] to [right],
  /// heaped a pixel higher here and there, its underside in shadow.
  void layer(
    Canvas canvas,
    double left,
    double right,
    double y, {
    int thick = 1,
    int seed = 0,
  }) {
    if (right <= left) return;
    final p = pixel;
    final snow = _paint(_snow);
    canvas.drawRect(Rect.fromLTRB(left, y - thick * p, right, y), snow);
    if (thick > 1) {
      canvas.drawRect(Rect.fromLTRB(left, y - p, right, y), _paint(_shadow));
    }
    var i = 0;
    for (var x = left; x < right - 2 * p; x += 3 * p, i++) {
      final r = PixelNoise.unit(i, seed);
      if (r > 0.45) continue;
      final w = (r < 0.2 ? 4 : 2) * p;
      final end = x + w < right ? x + w : right;
      canvas.drawRect(
        Rect.fromLTRB(x, y - (thick + 1) * p, end, y - thick * p),
        snow,
      );
    }
  }

  /// Icicles of one or two pixels hanging from [y], now and then.
  void icicles(Canvas canvas, double left, double right, double y, int seed) {
    final p = pixel;
    final ice = _paint(_ice);
    var i = 0;
    for (var x = left + p; x < right - p; x += 2 * p, i++) {
      final r = PixelNoise.unit(i, seed + 5);
      if (r > 0.3) continue;
      canvas.drawRect(Rect.fromLTWH(x, y, p, (r < 0.12 ? 2 : 1) * p), ice);
    }
  }

  /// A low drift [width] pixels wide, its bottom row on [foot].
  void drift(Canvas canvas, Offset foot, int width) {
    final p = pixel;
    final left = foot.dx - width / 2 * p;
    final snow = _paint(_snow);
    canvas
      ..drawRect(
        Rect.fromLTWH(left, foot.dy - p, width * p, p),
        _paint(_shadow),
      )
      ..drawRect(
        Rect.fromLTWH(left + p, foot.dy - 2 * p, (width - 2) * p, p),
        snow,
      )
      ..drawRect(
        Rect.fromLTWH(left + 3 * p, foot.dy - 3 * p, (width - 6) * p, p),
        snow,
      );
  }
}
