import 'package:flutter/painting.dart';

import '../../engine/legacy/simulation/world.dart';
import '../arena_layout.dart';

/// `3/5` with a small bus: buses taking a place on the loop, drawn just
/// above the depot where the player looks before tapping. Red when the loop
/// is full.
final class LoopBadgePainter {
  const LoopBadgePainter(this.arena);

  final ArenaLayout arena;

  static const _width = 3.6;
  static const _height = 1.5;
  static const _textScale = 0.08;
  static const _ink = Color(0xFF263238);
  static const _full = Color(0xFFE53935);
  static const _white = Color(0xFFFFFFFF);

  /// Draws the badge moved [shake] tiles sideways (a refused tap).
  void paint(Canvas canvas, World world, [double shake = 0]) {
    final full = world.loopOccupancy >= world.maxLoopBuses;
    final center = arena.badgeCenter + Offset(shake, 0);
    final box = Rect.fromCenter(center: center, width: _width, height: _height);
    canvas.drawRRect(
      RRect.fromRectAndRadius(box, const Radius.circular(0.45)),
      Paint()..color = full ? _full : _white,
    );
    final ink = full ? _white : _ink;
    _text(
      canvas,
      Offset(box.left + 1.35, center.dy),
      '${world.loopOccupancy}/${world.maxLoopBuses}',
      ink,
    );
    _bus(canvas, Offset(box.right - 0.85, center.dy), ink);
  }

  static void _text(Canvas canvas, Offset center, String text, Color ink) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: 'Nunito',
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: ink,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(_textScale);
    painter.paint(canvas, Offset(-painter.width / 2, -painter.height / 2));
    canvas.restore();
  }

  /// A front view of a bus, 0.8 tiles tall.
  static void _bus(Canvas canvas, Offset center, Color ink) {
    final body = Rect.fromCenter(center: center, width: 0.7, height: 0.8);
    canvas.drawRRect(
      RRect.fromRectAndRadius(body, const Radius.circular(0.15)),
      Paint()..color = ink,
    );
    final glass = Paint()..color = ink == _white ? _full : _white;
    canvas.drawRect(
      Rect.fromLTWH(body.left + 0.1, body.top + 0.12, 0.5, 0.3),
      glass,
    );
    for (final dx in [0.18, 0.52]) {
      canvas.drawCircle(
        Offset(body.left + dx, body.bottom - 0.16),
        0.07,
        glass,
      );
    }
  }
}
