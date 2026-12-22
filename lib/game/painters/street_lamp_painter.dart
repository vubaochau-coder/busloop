import 'dart:ui';

/// Street lamps seen from above (roadmap 6.2): a dark round post with a
/// glass top, grey by day; at night the glass glows and casts a warm pool
/// of light on the ground. [paintPosts] goes before the light of the hour,
/// [paintGlow] after it and before buses and passengers, which keep their
/// colors.
final class StreetLampPainter {
  const StreetLampPainter(this.lamps);

  final List<({Offset at, double pixel})> lamps;

  static const _post = Color(0xFF2C3036);
  static const _rim = Color(0xFF5B616B);
  static const _glass = Color(0xFFAEB6C2);
  static const _shadow = Color(0x59000000);
  static const lit = Color(0xFFFFE7A0);
  static const _core = Color(0xFFFFFBEA);
  static const _pool = Color(0xFFFFD98A);

  void paintPosts(Canvas canvas) {
    final paint = Paint()..isAntiAlias = false;
    for (final lamp in lamps) {
      final p = lamp.pixel;
      _octagon(canvas, lamp.at + Offset(p, p), 7 * p, paint..color = _shadow);
      _octagon(canvas, lamp.at, 7 * p, paint..color = _post);
      _octagon(canvas, lamp.at, 5 * p, paint..color = _rim);
      _octagon(canvas, lamp.at, 3 * p, paint..color = _glass);
    }
  }

  /// The warm pools of light, then the lit glass.
  void paintGlow(Canvas canvas) {
    for (final lamp in lamps) {
      final radius = 40 * lamp.pixel;
      canvas.drawCircle(
        lamp.at,
        radius,
        Paint()
          ..shader = Gradient.radial(
            lamp.at,
            radius,
            [
              _pool.withValues(alpha: 0.5),
              _pool.withValues(alpha: 0.18),
              _pool.withValues(alpha: 0),
            ],
            [0, 0.45, 1],
          ),
      );
    }
    final paint = Paint()..isAntiAlias = false;
    for (final lamp in lamps) {
      final p = lamp.pixel;
      _octagon(canvas, lamp.at, 5 * p, paint..color = lit);
      _octagon(canvas, lamp.at, 3 * p, paint..color = _core);
    }
  }

  /// A pixel disc [side] wide: a square with its corners cut.
  static void _octagon(Canvas canvas, Offset at, double side, Paint paint) {
    final cut = side < 4 ? 0.0 : side / (side < 6 ? 5 : 7);
    canvas
      ..drawRect(
        Rect.fromCenter(center: at, width: side - 2 * cut, height: side),
        paint,
      )
      ..drawRect(
        Rect.fromCenter(center: at, width: side, height: side - 2 * cut),
        paint,
      );
  }
}
