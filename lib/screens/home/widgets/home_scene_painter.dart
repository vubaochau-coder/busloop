import 'dart:math' as math;

import 'package:flutter/rendering.dart';

import '../../../engine/model/bus_color.dart';
import '../../../game/motion/pose.dart';
import '../../../game/painters/bus_sprite_painter.dart';
import '../../../game/sprites/sprite_sheet.dart';

/// A small still picture of a jammed lot for the home screen: passengers at
/// the curb on top, buses parked every which way below. Drawn on a grid of
/// [columns] × [rows] tiles, with the same sprites as the game.
class HomeScenePainter extends CustomPainter {
  const HomeScenePainter();

  static const columns = 6;
  static const rows = 6;

  static const _asphalt = Color(0xFF3A4048);
  static const _curb = Color(0xFFB8B2A3);
  static const _line = Color(0xFF5B626B);

  /// Buses: column, row of the top-left tile, length, faces right, color.
  static const _buses = [
    (0, 2, 3, false, BusColor.red),
    (1, 2, 2, false, BusColor.blue),
    (2, 2, 3, true, BusColor.yellow),
    (2, 3, 2, true, BusColor.green),
    (4, 3, 3, false, BusColor.purple),
    (5, 3, 2, false, BusColor.orange),
    (1, 4, 3, true, BusColor.blue),
    (0, 5, 3, true, BusColor.yellow),
  ];

  static const _passengers = [
    BusColor.red,
    BusColor.yellow,
    BusColor.blue,
    BusColor.purple,
    BusColor.green,
    BusColor.orange,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final tile = math.min(size.width / columns, size.height / rows);
    final origin = Offset(
      (size.width - tile * columns) / 2,
      (size.height - tile * rows) / 2,
    );
    canvas
      ..save()
      ..translate(origin.dx, origin.dy);
    _ground(canvas, tile);
    _curbRow(canvas, tile);
    final painter = BusSpritePainter(tile);
    for (final (column, row, length, right, color) in _buses) {
      final across = right ? length : 1;
      final down = right ? 1 : length;
      final center = Offset(
        (column + across / 2) * tile,
        (row + down / 2) * tile,
      );
      final angle = right ? math.pi / 2 : 0.0;
      painter.paint(
        canvas,
        Pose(center, angle),
        color,
        length,
        2 * length,
        arrow: true,
      );
    }
    canvas.restore();
  }

  void _ground(Canvas canvas, double tile) {
    final lot = Rect.fromLTWH(0, tile * 2, tile * columns, tile * (rows - 2));
    canvas.drawRRect(
      RRect.fromRectAndRadius(lot, Radius.circular(tile / 4)),
      Paint()..color = _asphalt,
    );
    final road = Rect.fromLTWH(0, tile * 1.2, tile * columns, tile * 0.6);
    canvas.drawRect(road, Paint()..color = _asphalt);
    final dash = Paint()
      ..color = _line
      ..strokeWidth = tile / 16;
    for (var x = tile / 4; x < tile * columns; x += tile / 2) {
      canvas.drawLine(
        Offset(x, tile * 1.5),
        Offset(x + tile / 4, tile * 1.5),
        dash,
      );
    }
  }

  void _curbRow(Canvas canvas, double tile) {
    canvas.drawRect(
      Rect.fromLTWH(0, tile * 1.05, tile * columns, tile * 0.15),
      Paint()..color = _curb,
    );
    final sheet = SpriteSheet.instance;
    for (var i = 0; i < _passengers.length; i++) {
      canvas.drawImageRect(
        sheet.passengers[_passengers[i]]!,
        const Rect.fromLTWH(0, 0, 16, 16),
        Rect.fromLTWH(
          i * tile + tile * 0.1,
          tile * 0.25,
          tile * 0.8,
          tile * 0.8,
        ),
        SpriteSheet.paintFor(),
      );
    }
  }

  @override
  bool shouldRepaint(HomeScenePainter oldDelegate) => false;
}
