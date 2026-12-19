import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../../engine/simulation/world.dart';
import '../arena_layout.dart';
import 'bus_painter.dart';

/// Draws the depot lanes with their first buses, front at the top, and how
/// many more buses wait behind.
final class DepotPainter {
  DepotPainter(this.arena, this.buses);

  final ArenaLayout arena;
  final BusPainter buses;

  void paint(Canvas canvas, World world) {
    for (var lane = 0; lane < world.depot.lanes.length; lane++) {
      final left = arena.laneLeft(lane);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            left - 0.1,
            arena.depotTop - 0.2,
            2.2,
            arena.depotHeight + 0.4,
          ),
          const Radius.circular(0.3),
        ),
        Paint()..color = const Color(0x22000000),
      );
      final waiting = world.depot.lanes[lane];
      final shown = math.min(waiting.length, ArenaLayout.visibleBuses);
      for (var i = 0; i < shown; i++) {
        final center = Offset(left + 1, arena.depotTop + 1.5 + i * 3.5);
        buses.paintBus(canvas, waiting[i], center, -math.pi / 2);
      }
      if (waiting.length > shown) {
        _more(
          canvas,
          Offset(left + 1, arena.depotTop + arena.depotHeight),
          waiting.length - shown,
        );
      }
    }
  }

  static void _more(Canvas canvas, Offset at, int count) {
    final painter = TextPainter(
      text: TextSpan(
        text: '+$count',
        style: const TextStyle(
          fontFamily: 'Nunito',
          fontSize: 0.6,
          fontWeight: FontWeight.w700,
          color: Color(0xFF555555),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, at - Offset(painter.width / 2, 0));
  }
}
