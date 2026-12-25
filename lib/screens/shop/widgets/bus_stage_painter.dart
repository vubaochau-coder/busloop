import 'package:flutter/rendering.dart';

import '../../../game/painters/bus_sprite_painter.dart';
import '../../../game/painters/skin_light_painter.dart';
import '../../../game/painters/skin_trail_painter.dart';
import '../../../game/scene/stage_drive.dart';

/// The bus skin tried on the stage of the shop (roadmap 10): two buses
/// driving round a ring road with the lights, flames, dust and tire marks
/// they have in the lot.
class BusStagePainter extends CustomPainter {
  BusStagePainter(this.drive, {super.repaint});

  final StageDrive drive;

  static const _grass = Color(0xFF6FAE4E);
  static const _grassDark = Color(0xFF5C9A40);
  static const _curb = Color(0xFFD9D4C6);
  static const _road = Color(0xFF4A505A);
  static const _line = Color(0xFFF4EFE2);

  @override
  void paint(Canvas canvas, Size size) {
    drive.resize(size);
    canvas
      ..save()
      ..clipRect(Offset.zero & size);
    _ground(canvas, size);
    const pixel = StageDrive.pixel;
    const trails = SkinTrailPainter(pixel);
    trails
      ..paintMarks(canvas, drive.trails, drive.clock)
      ..paintDust(canvas, drive.trails);
    const lights = SkinLightPainter(pixel);
    final buses = BusSpritePainter(pixel * 16, skin: drive.skin);
    const length = StageDrive.length;
    for (var i = 0; i < StageDrive.colors.length; i++) {
      final pose = drive.poseOf(i);
      if (drive.effects) {
        lights.paint(canvas, pose, length, drive.skin, drive.clock, seed: i);
      }
      buses.paint(
        canvas,
        pose,
        StageDrive.colors[i],
        length,
        length,
        arrow: true,
      );
    }
    canvas.restore();
  }

  void _ground(Canvas canvas, Size size) {
    final fill = Paint()..color = _grass;
    canvas.drawRect(Offset.zero & size, fill);
    fill.color = _grassDark;
    for (var i = 0; i < 40; i++) {
      final x = (i * 71 % size.width.toInt()).toDouble();
      final y = (i * 47 % size.height.toInt()).toDouble();
      canvas.drawRect(Rect.fromLTWH(x, y, 6, 3), fill);
    }
    final ring = StageDrive.ringOn(size);
    final stroke = Paint()..style = PaintingStyle.stroke;
    canvas
      ..drawRRect(
        ring,
        stroke
          ..color = _curb
          ..strokeWidth = StageDrive.roadWidth + 6,
      )
      ..drawRRect(
        ring,
        stroke
          ..color = _road
          ..strokeWidth = StageDrive.roadWidth,
      );
    _dashes(canvas, ring);
  }

  /// The line in the middle of the two long straights.
  void _dashes(Canvas canvas, RRect ring) {
    final paint = Paint()..color = _line.withValues(alpha: 0.35);
    final from = ring.left + ring.tlRadiusX;
    final to = ring.right - ring.trRadiusX;
    for (var x = from; x + 12 <= to; x += 24) {
      for (final y in [ring.top, ring.bottom]) {
        canvas.drawRect(Rect.fromLTWH(x, y - 1.5, 12, 3), paint);
      }
    }
  }

  @override
  bool shouldRepaint(BusStagePainter oldDelegate) => oldDelegate.drive != drive;
}
