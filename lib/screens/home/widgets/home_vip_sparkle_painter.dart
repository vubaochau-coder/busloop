import 'package:flutter/rendering.dart';

/// Two small white pixel sparkles on the corners of the VIP badge: a plus
/// sign 4 units across near the top right and the bottom left.
class HomeVipSparklePainter extends CustomPainter {
  const HomeVipSparklePainter();

  static const _color = Color(0xFFFFFFFF);

  /// One pixel of a sparkle, in logical pixels.
  static const double _u = 2;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = _color
      ..isAntiAlias = false;
    void sparkle(Offset center) {
      canvas
        ..drawRect(
          Rect.fromCenter(center: center, width: _u, height: 4 * _u),
          paint,
        )
        ..drawRect(
          Rect.fromCenter(center: center, width: 4 * _u, height: _u),
          paint,
        );
    }

    sparkle(Offset(size.width - 3 * _u, 4 * _u));
    sparkle(Offset(3 * _u, size.height - 5 * _u));
  }

  @override
  bool shouldRepaint(HomeVipSparklePainter old) => false;
}
