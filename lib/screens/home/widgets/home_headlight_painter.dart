import 'dart:math' as math;
import 'dart:ui';

/// The lights of the buses driving by on the home screen at night
/// (roadmap 6.2): from each headlamp a fan of warm light, brightest at the
/// bulb and fading out at a rounded far edge, the two fans meeting just
/// past the nose, kept in the bus's lane; then lit headlamps and a small
/// red glow on each tail lamp. [unit] is one sprite pixel.
final class HomeHeadlightPainter {
  const HomeHeadlightPainter(this.unit);

  final double unit;

  static const _beam = Color(0xFFFFC964);
  static const _tail = Color(0xFFFF4B3E);
  static const _lamp = Color(0xFFFFFBEA);

  /// Length of a fan, in pixels: about 1.5 times the width of a bus.
  static const double reach = 22;

  /// Half the opening of a fan, in radians (about 64° in all, so the two fans meet
  /// about 8 pixels past the nose).
  static const double _halfAngle = 32 * math.pi / 180;

  /// Half the height of a lane, in pixels: fans stay inside it.
  static const double _laneHalf = 8.5;

  /// The rows of the two lamps, from the middle of the bus.
  static const _rows = [-5.0, 5.0];

  /// The two fans of a bus at [center], [long] pixels long, driving east
  /// when [east]. Drawn before the bus, added to the road.
  void paintBeams(Canvas canvas, Offset center, double long, bool east) {
    final dir = east ? 1.0 : -1.0;
    final nose = center.dx + dir * (long / 2 - 1) * unit;
    final radius = reach * unit;
    final ahead = east ? 0.0 : math.pi;
    canvas
      ..save()
      ..clipRect(
        Rect.fromLTRB(
          nose - radius - unit,
          center.dy - _laneHalf * unit,
          nose + radius + unit,
          center.dy + _laneHalf * unit,
        ),
      );
    for (final row in _rows) {
      final bulb = Offset(nose, center.dy + row * unit);
      final fan = Path()
        ..moveTo(bulb.dx, bulb.dy)
        ..arcTo(
          Rect.fromCircle(center: bulb, radius: radius),
          ahead - _halfAngle,
          2 * _halfAngle,
          false,
        )
        ..close();
      canvas.drawPath(
        fan,
        Paint()
          ..blendMode = BlendMode.plus
          ..shader = Gradient.radial(
            bulb,
            radius,
            [
              _beam.withValues(alpha: 0.65),
              _beam.withValues(alpha: 0.3),
              _beam.withValues(alpha: 0),
            ],
            [0, 0.5, 1],
          ),
      );
    }
    canvas.restore();
  }

  /// The lit headlamps on the nose and a soft red glow on each tail lamp,
  /// drawn over the bus.
  void paintLamps(Canvas canvas, Offset center, double long, bool east) {
    final dir = east ? 1.0 : -1.0;
    final x = center.dx + dir * (long / 2 - 1) * unit - unit;
    final tailX = center.dx - dir * (long / 2 - 1) * unit;
    final paint = Paint()
      ..isAntiAlias = false
      ..color = _lamp;
    for (final row in _rows) {
      canvas.drawRect(
        Rect.fromLTWH(x, center.dy + (row - 1) * unit, 2 * unit, 2 * unit),
        paint,
      );
      final tail = Offset(tailX, center.dy + row * unit);
      canvas.drawCircle(
        tail,
        3.5 * unit,
        Paint()
          ..shader = Gradient.radial(tail, 3.5 * unit, [
            _tail.withValues(alpha: 0.55),
            _tail.withValues(alpha: 0),
          ]),
      );
    }
  }
}
