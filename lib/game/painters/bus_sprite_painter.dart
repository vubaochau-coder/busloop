import 'dart:math' as math;
import 'dart:ui';

import '../../engine/model/bus_color.dart';
import '../motion/pose.dart';
import '../sprites/bus_pixels.dart';
import '../sprites/sprite_sheet.dart';
import 'seat_label_painter.dart';

/// Draws a bus at a pose, with the seats it still has free on its roof,
/// upright whichever way the bus turns, and hidden once it is full
/// (roadmap 6.2). Buses still in the lot also show their arrow. A [squash]
/// above 0 draws it wider and shorter, below 0 longer and thinner. A
/// [hidden] bus is gray with a `?` for its seats (roadmap 4.11).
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
    int seatsLeft, {
    bool arrow = false,
    Color? outline,
    double squash = 0,
    bool hidden = false,
  }) {
    final pixel = tile / 16 * pose.scale;
    final long = busPixelLength(length).toDouble();
    final body = Rect.fromLTWH(
      -busPixelWidth / 2,
      -long / 2,
      busPixelWidth.toDouble(),
      long,
    );
    canvas
      ..save()
      ..translate(pose.center.dx, pose.center.dy)
      ..rotate(pose.angle)
      ..scale(pixel * (1 + squash), pixel * (1 - squash));
    final lift = 1 + (pose.scale - 1) * 12;
    canvas.drawRect(
      body.shift(Offset(lift, lift * 1.5)),
      Paint()..color = _shadow,
    );
    if (outline != null) {
      canvas.drawRect(body.inflate(1), Paint()..color = outline);
    }
    final sheet = SpriteSheet.instance;
    canvas.drawImage(
      hidden
          ? sheet.hiddenBuses[length]!
          : (arrow ? sheet.lotBuses : sheet.buses)[color]![length]!,
      body.topLeft,
      SpriteSheet.paintFor(),
    );
    canvas.restore();
    final label = hidden ? '?' : (seatsLeft > 0 ? '$seatsLeft' : null);
    if (label != null) _label(canvas, pose, length, long, pixel, label);
  }

  void _label(
    Canvas canvas,
    Pose pose,
    int length,
    double long,
    double pixel,
    String label,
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
    SeatLabelPainter.paint(canvas, center, label, tile * 6.5 / 16);
  }
}
