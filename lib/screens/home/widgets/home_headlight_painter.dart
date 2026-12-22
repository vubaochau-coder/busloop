import 'dart:ui';

/// The lights of the buses driving by on the home screen at night
/// (roadmap 6.2): a widening beam on the road ahead of each bus and a red
/// glow behind it, drawn before the buses, then two bright headlamps on
/// the nose, drawn after. [unit] is one sprite pixel.
final class HomeHeadlightPainter {
  const HomeHeadlightPainter(this.unit);

  final double unit;

  static const _beam = Color(0xFFFFF3C8);
  static const _tail = Color(0xFFFF4B3E);
  static const _lamp = Color(0xFFFFFBEA);

  /// Beam and tail glow of a bus at [center], [long] pixels long, driving
  /// east when [east].
  void paintBeams(Canvas canvas, Offset center, double long, bool east) {
    final dir = east ? 1.0 : -1.0;
    final nose = center.dx + dir * long / 2 * unit;
    final reach = nose + dir * 44 * unit;
    final beam = Path()
      ..moveTo(nose, center.dy - 5 * unit)
      ..lineTo(reach, center.dy - 11 * unit)
      ..lineTo(reach, center.dy + 11 * unit)
      ..lineTo(nose, center.dy + 5 * unit)
      ..close();
    canvas.drawPath(
      beam,
      Paint()
        ..shader = Gradient.linear(
          Offset(nose, center.dy),
          Offset(reach, center.dy),
          [_beam.withValues(alpha: 0.5), _beam.withValues(alpha: 0)],
        ),
    );
    final tail = Offset(center.dx - dir * long / 2 * unit, center.dy);
    canvas.drawCircle(
      tail,
      8 * unit,
      Paint()
        ..shader = Gradient.radial(tail, 8 * unit, [
          _tail.withValues(alpha: 0.45),
          _tail.withValues(alpha: 0),
        ]),
    );
  }

  /// The two lit headlamps on the nose.
  void paintLamps(Canvas canvas, Offset center, double long, bool east) {
    final dir = east ? 1.0 : -1.0;
    final x = center.dx + dir * (long / 2 - 1) * unit - unit;
    final paint = Paint()
      ..isAntiAlias = false
      ..color = _lamp;
    for (final dy in [-6.0, 4.0]) {
      canvas.drawRect(
        Rect.fromLTWH(x, center.dy + dy * unit, 2 * unit, 2 * unit),
        paint,
      );
    }
  }
}
