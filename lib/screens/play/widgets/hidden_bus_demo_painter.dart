import 'dart:math' as math;

import 'package:flutter/rendering.dart';

import '../../../engine/model/bus_color.dart';
import '../../../game/motion/pose.dart';
import '../../../game/painters/bus_sprite_painter.dart';
import '../../../widgets/pixel_palette.dart';

/// How a hidden bus works (roadmap 4.11), for its mechanic card: on the
/// left a gray `?` bus with a bus across its way, an arrow, and on the
/// right the same bus, its way clear, in its color.
class HiddenBusDemoPainter extends CustomPainter {
  const HiddenBusDemoPainter();

  static const _ground = Color(0xFF353A43);

  @override
  void paint(Canvas canvas, Size size) {
    final tile = size.height / 4.3;
    final buses = BusSpritePainter(tile);
    final middle = size.height / 2;
    final left = size.width * 0.22;
    final right = size.width * 0.78;
    for (final x in [left, right]) {
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(x, middle),
          width: tile * 3.2,
          height: tile * 4.3,
        ),
        Paint()..color = _ground,
      );
    }
    final below = Offset(0, tile * 0.5);
    buses
      ..paint(
        canvas,
        Pose(Offset(left, middle) + below, 0),
        BusColor.blue,
        3,
        6,
        arrow: true,
        hidden: true,
      )
      ..paint(
        canvas,
        Pose(Offset(left, middle - tile * 1.5), math.pi / 2),
        BusColor.red,
        2,
        4,
        arrow: true,
      )
      ..paint(
        canvas,
        Pose(Offset(right, middle) + below, 0),
        BusColor.blue,
        3,
        6,
        arrow: true,
      );
    _arrow(canvas, Offset(size.width / 2, middle), tile * 0.5);
  }

  void _arrow(Canvas canvas, Offset at, double unit) {
    final path = Path()
      ..moveTo(at.dx - unit, at.dy - unit * 0.4)
      ..lineTo(at.dx, at.dy - unit * 0.4)
      ..lineTo(at.dx, at.dy - unit)
      ..lineTo(at.dx + unit, at.dy)
      ..lineTo(at.dx, at.dy + unit)
      ..lineTo(at.dx, at.dy + unit * 0.4)
      ..lineTo(at.dx - unit, at.dy + unit * 0.4)
      ..close();
    canvas.drawPath(path, Paint()..color = PixelPalette.paperInk);
  }

  @override
  bool shouldRepaint(HiddenBusDemoPainter oldDelegate) => false;
}
