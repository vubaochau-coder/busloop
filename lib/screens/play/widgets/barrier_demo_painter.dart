import 'package:flutter/rendering.dart';

import '../../../economy/passenger_skin.dart';
import '../../../engine/model/bus_color.dart';
import '../../../engine/model/lock_kind.dart';
import '../../../game/motion/pose.dart';
import '../../../game/painters/barrier_painter.dart';
import '../../../game/painters/bus_sprite_painter.dart';
import '../../../game/sprites/sprite_sheet.dart';
import '../../../widgets/pixel_palette.dart';

/// How a barrier works (roadmap 4.12), for its mechanic card: on the left
/// a passenger with a gold card over their head and a bus stopped by a
/// shut barrier, an arrow, and on the right the barrier lifted.
class BarrierDemoPainter extends CustomPainter {
  const BarrierDemoPainter();

  static const _ground = Color(0xFF353A43);

  @override
  void paint(Canvas canvas, Size size) {
    final tile = size.height / 4.3;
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
    final barriers = BarrierPainter(tile: tile * 18 / 16, pixel: tile / 16);
    final buses = BusSpritePainter(tile);
    for (final (x, lift) in [(left, 0.0), (right, 1.0)]) {
      final bus = Pose(Offset(x + tile * 0.55, middle + tile * 0.6), 0);
      buses.paint(canvas, bus, BusColor.red, 2, 4, arrow: true);
      barriers.paintAt(
        canvas,
        Offset(x + tile * 0.55 - tile * 9 / 16, middle - tile * 0.55),
        LockKind.gold,
        alongRow: true,
        lift: lift,
      );
    }
    final passenger = Rect.fromCenter(
      center: Offset(left - tile * 0.9, middle + tile * 0.2),
      width: tile,
      height: tile,
    );
    canvas.drawImageRect(
      SpriteSheet.instance.passengers[PassengerSkin.classic]![BusColor.green]!,
      const Rect.fromLTWH(0, 0, 16, 16),
      passenger,
      SpriteSheet.paintFor(),
    );
    barriers.paintCardOver(canvas, passenger, LockKind.gold, 0);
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
  bool shouldRepaint(BarrierDemoPainter oldDelegate) => false;
}
