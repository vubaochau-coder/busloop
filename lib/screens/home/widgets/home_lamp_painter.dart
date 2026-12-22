import 'dart:ui';

import '../../../game/painters/street_lamp_painter.dart';

/// Street lamps on the home screen's sidewalk, seen from the front
/// (roadmap 6.2): a dark pole and a lantern, grey by day. At night the
/// lantern glows, with a halo and a pool of light on the sidewalk and
/// road. [paintPosts] goes before the light of the hour, [paintGlow] after
/// it and before passengers and buses. [unit] is one sprite pixel; each
/// lamp stands with its foot at y = [foot].
final class HomeLampPainter {
  const HomeLampPainter({
    required this.xs,
    required this.foot,
    required this.unit,
  });

  final List<double> xs;
  final double foot;
  final double unit;

  static const _pole = Color(0xFF3E434B);
  static const _poleLight = Color(0xFF5B616B);
  static const _frame = Color(0xFF2C3036);
  static const _glass = Color(0xFFAEB6C2);
  static const _pool = Color(0xFFFFD98A);

  /// Pixels from the foot to the top of the cap.
  static const double height = 40;

  Rect _box(double x, double left, double up, double w, double h) =>
      Rect.fromLTWH(x + left * unit, foot - up * unit, w * unit, h * unit);

  void paintPosts(Canvas canvas) {
    final fill = Paint()..isAntiAlias = false;
    for (final x in xs) {
      canvas
        ..drawRect(_box(x, -2, 3, 4, 3), fill..color = _frame)
        ..drawRect(_box(x, -1, 33, 2, 31), fill..color = _pole)
        ..drawRect(_box(x, -1, 33, 1, 31), fill..color = _poleLight)
        ..drawRect(_box(x, -3, 38, 6, 6), fill..color = _frame)
        ..drawRect(_box(x, -4, 39, 8, 1), fill)
        ..drawRect(_box(x, -1, 40, 2, 1), fill)
        ..drawRect(_box(x, -2, 37, 4, 4), fill..color = _glass);
    }
  }

  void paintGlow(Canvas canvas) {
    for (final x in xs) {
      final head = _box(x, 0, 35, 0, 0).topLeft;
      _glow(canvas, head, 20 * unit, 0.45, 1);
      final ground = Offset(x, foot + 6 * unit);
      _glow(canvas, ground, 26 * unit, 0.3, 0.35);
      canvas.drawRect(
        _box(x, -2, 37, 4, 4),
        Paint()
          ..isAntiAlias = false
          ..color = StreetLampPainter.lit,
      );
    }
  }

  /// A warm oval of light [radius] wide, [squash] as tall as wide.
  void _glow(
    Canvas canvas,
    Offset at,
    double radius,
    double alpha,
    double squash,
  ) {
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..scale(1, squash)
      ..drawCircle(
        Offset.zero,
        radius,
        Paint()
          ..shader = Gradient.radial(Offset.zero, radius, [
            _pool.withValues(alpha: alpha),
            _pool.withValues(alpha: 0),
          ]),
      )
      ..restore();
  }
}
