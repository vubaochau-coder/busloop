import 'dart:ui';

import 'pixel_noise.dart';

/// Lying snow (roadmap 6.2): uneven layers on roofs, ledges and rails,
/// icicles under eaves and small drifts on the ground. [pixel] is one
/// sprite pixel; [seed] keeps each surface's bumps its own.
final class SnowCoverPainter {
  const SnowCoverPainter({required this.pixel});

  final double pixel;

  static const snow = Color(0xFFF2F5FA);
  static const _shadow = Color(0xFFC5D0DE);
  static const _ice = Color(0xFFDCEBF7);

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
    final fill = Paint()..isAntiAlias = false;
    canvas.drawRect(
      Rect.fromLTRB(left, y - thick * p, right, y),
      fill..color = snow,
    );
    if (thick > 1) {
      canvas.drawRect(
        Rect.fromLTRB(left, y - p, right, y),
        fill..color = _shadow,
      );
    }
    fill.color = snow;
    var i = 0;
    for (var x = left; x < right - 2 * p; x += 3 * p, i++) {
      final r = PixelNoise.unit(i, seed);
      if (r > 0.45) continue;
      final w = (r < 0.2 ? 4 : 2) * p;
      final end = x + w < right ? x + w : right;
      canvas.drawRect(
        Rect.fromLTRB(x, y - (thick + 1) * p, end, y - thick * p),
        fill,
      );
    }
  }

  /// Icicles of one or two pixels hanging from [y], now and then.
  void icicles(Canvas canvas, double left, double right, double y, int seed) {
    final p = pixel;
    final fill = Paint()
      ..isAntiAlias = false
      ..color = _ice;
    var i = 0;
    for (var x = left + p; x < right - p; x += 2 * p, i++) {
      final r = PixelNoise.unit(i, seed + 5);
      if (r > 0.3) continue;
      canvas.drawRect(Rect.fromLTWH(x, y, p, (r < 0.12 ? 2 : 1) * p), fill);
    }
  }

  /// A low drift [width] pixels wide, its bottom row on [foot].
  void drift(Canvas canvas, Offset foot, int width) {
    final p = pixel;
    final left = foot.dx - width / 2 * p;
    final fill = Paint()..isAntiAlias = false;
    canvas
      ..drawRect(
        Rect.fromLTWH(left, foot.dy - p, width * p, p),
        fill..color = _shadow,
      )
      ..drawRect(
        Rect.fromLTWH(left + p, foot.dy - 2 * p, (width - 2) * p, p),
        fill..color = snow,
      )
      ..drawRect(
        Rect.fromLTWH(left + 3 * p, foot.dy - 3 * p, (width - 6) * p, p),
        fill,
      );
  }
}
