import 'dart:ui';

/// The lights of the buses driving by on the home screen at night
/// (roadmap 6.2): two ovals of light on the road a fixed distance ahead
/// of each bus, one per headlamp, and a red glow behind it, drawn before the buses, then two bright headlamps on
/// the nose, drawn after. [unit] is one sprite pixel.
final class HomeHeadlightPainter {
  const HomeHeadlightPainter(this.unit);

  final double unit;

  static const _beam = Color(0xFFFFF3C8);
  static const _tail = Color(0xFFFF4B3E);
  static const _lamp = Color(0xFFFFFBEA);

  /// Pixels ahead of the nose where the headlamps light the road.
  static const double reach = 24;

  /// The rows of the two headlamps, from the middle of the bus.
  static const _rows = [-5.0, 5.0];

  /// Light and tail glow of a bus at [center], [long] pixels long, driving
  /// east when [east]: each headlamp casts a widening beam to its own
  /// oval of light on the road, [reach] pixels ahead; the two beams and
  /// ovals meet in front of the bus.
  void paintBeams(Canvas canvas, Offset center, double long, bool east) {
    final dir = east ? 1.0 : -1.0;
    final nose = center.dx + dir * long / 2 * unit;
    final spot = nose + dir * reach * unit;
    for (final row in _rows) {
      final y = center.dy + row * unit;
      final beam = Path()
        ..moveTo(nose, y - unit)
        ..lineTo(spot, y - 7 * unit)
        ..lineTo(spot, y + 7 * unit)
        ..lineTo(nose, y + unit)
        ..close();
      canvas.drawPath(
        beam,
        Paint()
          ..shader = Gradient.linear(Offset(nose, y), Offset(spot, y), [
            _beam.withValues(alpha: 0.3),
            _beam.withValues(alpha: 0),
          ]),
      );
      _oval(canvas, Offset(spot, y), 13 * unit);
    }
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

  /// An oval of light [radius] long, flattened across the lane.
  void _oval(Canvas canvas, Offset at, double radius) {
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..scale(1, 0.6)
      ..drawCircle(
        Offset.zero,
        radius,
        Paint()
          ..shader = Gradient.radial(
            Offset.zero,
            radius,
            [
              _beam.withValues(alpha: 0.5),
              _beam.withValues(alpha: 0.25),
              _beam.withValues(alpha: 0),
            ],
            [0, 0.6, 1],
          ),
      )
      ..restore();
  }

  /// The two lit headlamps on the nose.
  void paintLamps(Canvas canvas, Offset center, double long, bool east) {
    final dir = east ? 1.0 : -1.0;
    final x = center.dx + dir * (long / 2 - 1) * unit - unit;
    final paint = Paint()
      ..isAntiAlias = false
      ..color = _lamp;
    for (final row in _rows) {
      final dy = row - 1;
      canvas.drawRect(
        Rect.fromLTWH(x, center.dy + dy * unit, 2 * unit, 2 * unit),
        paint,
      );
    }
  }
}
