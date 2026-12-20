import 'dart:math' as math;
import 'dart:ui';

import '../../engine/model/bus_color.dart';
import '../motion/pose.dart';
import '../sprites/bus_pixels.dart';
import '../sprites/sprite_sheet.dart';

/// Draws a bus at a pose, with "seats/capacity" on its roof, which stays
/// upright whichever way the bus turns (roadmap 6.2).
final class BusSpritePainter {
  const BusSpritePainter(this.tile);

  /// Lot tile size: one sprite pixel is `tile / 16`.
  final double tile;

  static const _shadow = Color(0x4D000000);

  void paint(
    Canvas canvas,
    Pose pose,
    BusColor color,
    int length,
    int seats, {
    Color? outline,
  }) {
    final pixel = tile / 16 * pose.scale;
    final long = busPixelLength(length).toDouble();
    final body = Rect.fromLTWH(-busPixelWidth / 2, -long / 2, 14, long);
    canvas
      ..save()
      ..translate(pose.center.dx, pose.center.dy)
      ..rotate(pose.angle)
      ..scale(pixel);
    final lift = 1 + (pose.scale - 1) * 12;
    canvas.drawRect(
      body.shift(Offset(lift, lift * 1.5)),
      Paint()..color = _shadow,
    );
    if (outline != null) {
      canvas.drawRect(body.inflate(1), Paint()..color = outline);
    }
    canvas.drawImage(
      SpriteSheet.instance.buses[color]![length]!,
      body.topLeft,
      SpriteSheet.paintFor(),
    );
    canvas.restore();
    _label(canvas, pose, length, long, pixel, seats);
  }

  void _label(
    Canvas canvas,
    Pose pose,
    int length,
    double long,
    double pixel,
    int seats,
  ) {
    final (lx, ly) = busLabelCenter(length);
    final local = Offset(lx - busPixelWidth / 2, ly - long / 2) * pixel;
    final cos = math.cos(pose.angle);
    final sin = math.sin(pose.angle);
    final turned = Offset(
      local.dx * cos - local.dy * sin,
      local.dx * sin + local.dy * cos,
    );
    final center = pose.center + turned;
    final image = SpriteSheet.instance.seatLabel(seats, 2 * length);
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..scale(pixel)
      ..drawImage(
        image,
        Offset(-(image.width ~/ 2).toDouble(), -3),
        SpriteSheet.paintFor(),
      )
      ..restore();
  }
}
