import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../../engine/legacy/simulation/world.dart';
import '../arena_layout.dart';
import 'bus_painter.dart';

/// Draws the depot lanes with their waiting buses, front at the top, down
/// to the bottom of the screen.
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
            ArenaLayout.laneWidth + 0.2,
            arena.depotHeight + 1,
          ),
          const Radius.circular(0.3),
        ),
        Paint()..color = const Color(0x22000000),
      );
      final waiting = world.depot.lanes[lane];
      for (var i = 0; i < waiting.length; i++) {
        final top = arena.depotTop + i * ArenaLayout.busPitch;
        if (top > arena.depotTop + arena.depotHeight) break;
        final center = Offset(left + 1, top + 1.4);
        buses.paintBus(canvas, waiting[i], center, -math.pi / 2);
      }
    }
  }
}
