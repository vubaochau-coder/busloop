import 'dart:math' as math;
import 'dart:ui';

import '../../engine/model/bus_color.dart';
import '../bus_palette.dart';
import '../motion/pose.dart';
import '../sprites/bus_pixels.dart';
import '../sprites/sprite_colors.dart';
import '../sprites/sprite_sheet.dart';

/// Draws a bus at a pose, with its seats and its symbol, which stays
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
    _seats(canvas, body.topLeft, color, length, seats);
    canvas.restore();
    _symbol(canvas, pose, color, long, pixel);
  }

  void _seats(
    Canvas canvas,
    Offset origin,
    BusColor color,
    int length,
    int seats,
  ) {
    final paint = Paint();
    for (var seat = 0; seat < 2 * length; seat++) {
      final (left, top) = busSeatRect(length, seat);
      final at = origin + Offset(left.toDouble(), top.toDouble());
      final taken = seat < seats;
      paint.color = taken ? spriteSeat : color.dark;
      canvas.drawRect(at & const Size(4, 5), paint);
      if (!taken) continue;
      paint.color = spriteHair;
      canvas.drawRect((at + const Offset(1, 1)) & const Size(2, 2), paint);
    }
  }

  void _symbol(
    Canvas canvas,
    Pose pose,
    BusColor color,
    double long,
    double pixel,
  ) {
    final (sx, sy) = busSymbolCenter;
    final local = Offset(sx - busPixelWidth / 2, sy - long / 2) * pixel;
    final cos = math.cos(pose.angle);
    final sin = math.sin(pose.angle);
    final turned = Offset(
      local.dx * cos - local.dy * sin,
      local.dx * sin + local.dy * cos,
    );
    final center = pose.center + turned;
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..scale(pixel)
      ..drawImage(
        SpriteSheet.instance.symbols[color]!,
        const Offset(-2.5, -2.5),
        SpriteSheet.paintFor(),
      )
      ..restore();
  }
}
