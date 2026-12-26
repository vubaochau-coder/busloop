import 'package:flutter/rendering.dart';

import '../../../economy/bus_skin.dart';
import '../../../game/motion/pose.dart';
import '../../../game/painters/bus_sprite_painter.dart';
import '../../../game/painters/signal_lamp_painter.dart';
import '../../../game/painters/skin_light_painter.dart';
import '../../../game/painters/skin_trail_painter.dart';
import '../../../game/scene/stage_bus.dart';
import '../../../game/scene/stage_drive.dart';
import 'skin_preview_painter.dart';

/// The bus skin tried on the stage of the shop (roadmap 10): three buses
/// parked in a small lot, one of them driving off with the lights, flames,
/// dust and tire marks it has in the game ([StageDrive]).
class BusStagePainter extends CustomPainter {
  BusStagePainter(this.drive, {super.repaint});

  final StageDrive drive;

  // The colors of the ground in the game (`GroundPainter`).
  static const _lawn = Color(0xFF2F5640);
  static const _lawnLight = Color(0xFF3D6B4F);
  static const _curb = Color(0xFFC9B98F);
  static const _road = Color(0xFF30343B);
  static const _dash = Color(0x8CE8E2CF);
  static const _lot = Color(0xFF3A3F47);
  static const _grid = Color(0x14FFFFFF);

  /// Ground around the tiles of the lot, so that its edge runs on into
  /// the edge of the wider road.
  static const double _verge = (StageDrive.roadWidth - StageDrive.tile) / 2;

  @override
  void paint(Canvas canvas, Size size) {
    drive.resize(size);
    canvas
      ..save()
      ..clipRect(Offset.zero & size);
    _ground(canvas, size);
    const pixel = StageDrive.pixel;
    const SkinTrailPainter(pixel)
      ..paintMarks(canvas, drive.trails, drive.clock)
      ..paintDust(canvas, drive.trails);
    const mover = StageDrive.mover;
    if (drive.started && drive.effects) {
      const SkinLightPainter(pixel).paint(
        canvas,
        drive.body,
        mover.length,
        drive.skin,
        drive.clock,
        idle: !drive.driving,
        turn: drive.turn,
      );
    }
    final buses = BusSpritePainter(StageDrive.tile, skin: drive.skin);
    for (final bus in StageDrive.parked) {
      _bus(canvas, buses, bus, bus.poseIn(StageDrive.lot, StageDrive.tile));
    }
    _bus(
      canvas,
      buses,
      mover,
      drive.body,
      arrow: !drive.driving && SkinPreviewPainter.arrowOn(drive.skin),
      squash: drive.squash,
    );
    if (drive.effects && drive.skin == BusSkin.city) {
      const SignalLampPainter(pixel).paint(
        canvas,
        drive.body,
        mover.length,
        drive.clock,
        side: drive.signal,
      );
    }
    canvas.restore();
  }

  void _bus(
    Canvas canvas,
    BusSpritePainter buses,
    StageBus bus,
    Pose pose, {
    bool arrow = true,
    double squash = 0,
  }) {
    buses.paint(
      canvas,
      pose,
      bus.color,
      bus.length,
      bus.capacity,
      arrow: arrow,
      squash: squash,
    );
  }

  void _ground(Canvas canvas, Size size) {
    final fill = Paint()..color = _lawn;
    canvas.drawRect(Offset.zero & size, fill);
    fill.color = _lawnLight;
    for (var i = 0; i < 40; i++) {
      final x = (i * 71 % size.width.toInt()).toDouble();
      final y = (i * 47 % size.height.toInt()).toDouble();
      canvas.drawRect(Rect.fromLTWH(x, y, 6, 3), fill);
    }
    final road = StageDrive.roadOn(size);
    final stroke = Paint()..style = PaintingStyle.stroke;
    canvas
      ..drawPath(
        road,
        stroke
          ..color = _curb
          ..strokeWidth = StageDrive.roadWidth + 6,
      )
      ..drawRect(StageDrive.lot.inflate(_verge + 3), fill..color = _curb)
      ..drawPath(
        road,
        stroke
          ..color = _road
          ..strokeWidth = StageDrive.roadWidth,
      );
    _dashes(canvas, road);
    _lotGrid(canvas);
  }

  void _dashes(Canvas canvas, Path road) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = _dash;
    for (final way in road.computeMetrics()) {
      for (var at = 0.0; at < way.length; at += 22) {
        canvas.drawPath(way.extractPath(at, at + 10), paint);
      }
    }
  }

  void _lotGrid(Canvas canvas) {
    const lot = StageDrive.lot;
    const tile = StageDrive.tile;
    final paint = Paint()..color = _lot;
    canvas.drawRect(lot.inflate(_verge), paint);
    paint.color = _grid;
    for (var x = lot.left + tile; x < lot.right; x += tile) {
      canvas.drawRect(Rect.fromLTWH(x, lot.top, 1, lot.height), paint);
    }
    for (var y = lot.top + tile; y < lot.bottom; y += tile) {
      canvas.drawRect(Rect.fromLTWH(lot.left, y, lot.width, 1), paint);
    }
  }

  @override
  bool shouldRepaint(BusStagePainter oldDelegate) => oldDelegate.drive != drive;
}
