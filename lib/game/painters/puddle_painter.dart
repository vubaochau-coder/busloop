import 'dart:ui';

import 'pixel_noise.dart';

/// Rain puddles (roadmap 6.2): flat pixel pools that catch the sky, with
/// rings spreading where drops fall. [pixel] is one sprite pixel; [dark]
/// pools lie on the road, light ones on paving and grass.
final class PuddlePainter {
  const PuddlePainter({required this.pixel, this.dark = false});

  final double pixel;
  final bool dark;

  static const _water = Color(0xFF7EA4CC);
  static const _waterShine = Color(0xFFF2F8FF);
  static const _roadWater = Color(0xFF4F6A8A);
  static const _roadShine = Color(0xFFC4D8EE);

  /// A pool [width] pixels wide (at least 6), centered on [center], the
  /// middle of its middle row; [seed] sets when its drops fall.
  void paint(Canvas canvas, Offset center, int width, double clock, int seed) {
    final p = pixel;
    final half = width / 2 * p;
    final fill = Paint()..isAntiAlias = false;
    final water = dark ? _roadWater : _water;
    final shine = dark ? _roadShine : _waterShine;
    final left = (center.dx - half).roundToDouble();
    final top = center.dy - 1.5 * p;
    canvas
      ..drawRect(
        Rect.fromLTWH(left + 2 * p, top, (width - 4) * p, p),
        fill..color = water,
      )
      ..drawRect(Rect.fromLTWH(left, top + p, width * p, p), fill)
      ..drawRect(
        Rect.fromLTWH(left + 2 * p, top + 2 * p, (width - 4) * p, p),
        fill,
      )
      ..drawRect(
        Rect.fromLTWH(left + 3 * p, top, 2 * p, p),
        fill..color = shine,
      )
      ..drawRect(
        Rect.fromLTWH(left + (width - 5) * p, top + 2 * p, p, p),
        fill,
      );
    _ripple(canvas, left, top + p, width, clock, seed, shine);
  }

  /// A ring spreading from a spot of the pool, two pixels moving apart.
  void _ripple(
    Canvas canvas,
    double left,
    double y,
    int width,
    double clock,
    int seed,
    Color shine,
  ) {
    const period = 1.4;
    final k = (clock / period + PixelNoise.unit(seed, 7)) % 1;
    final round = ((clock / period + PixelNoise.unit(seed, 7)) ~/ 1) + seed;
    final spot = 2 + (PixelNoise.unit(round, 11) * (width - 4)).floor();
    final reach = (k * 3).floor();
    final fill = Paint()
      ..isAntiAlias = false
      ..color = shine.withValues(alpha: 1 - k);
    for (final side in [-1, 1]) {
      final x = (spot + side * reach).clamp(0, width - 1);
      canvas.drawRect(Rect.fromLTWH(left + x * pixel, y, pixel, pixel), fill);
    }
  }
}
