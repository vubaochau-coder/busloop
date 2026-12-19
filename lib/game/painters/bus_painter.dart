import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../../engine/math/fixed_point.dart';
import '../../engine/model/bus.dart';
import '../../engine/model/bus_state.dart';
import '../../engine/simulation/world.dart';
import '../bus_palette.dart';
import '../rect_road_geometry.dart';
import '../road_pose.dart';

/// Draws buses: on the entry road, the loop or the exit road, and in the
/// depot. The number on a bus counts its free seats.
final class BusPainter {
  BusPainter(this.geometry);

  final RectRoadGeometry geometry;

  void paintActive(Canvas canvas, World world) {
    final length = world.config.busLength;
    for (final bus in world.active) {
      final front = _pose(bus, bus.s);
      final middle = _pose(bus, bus.s - length ~/ 2);
      final rear = _pose(bus, bus.s - length);
      if (front == null || middle == null || rear == null) continue;
      final axis = front.position - rear.position;
      paintBus(canvas, bus, middle.position, math.atan2(axis.dy, axis.dx));
    }
  }

  /// Where the point [s] units along the bus's current road is drawn; points
  /// before the start of the entry or exit road continue backwards (the
  /// rear of a bus that just turned).
  RoadPose? _pose(Bus bus, int s) {
    final layout = geometry.layout;
    switch (bus.state) {
      case BusState.toEntry || BusState.merging:
        if (s >= 0) return geometry.onEntry(s);
        final start = geometry.onEntry(0);
        final back = Offset.fromDirection(start.angle, s / unitsPerTile);
        return RoadPose(start.position + back, start.angle);
      case BusState.looping || BusState.leaving:
        return geometry.onLoop(s % layout.perimeter);
      case BusState.exiting:
        if (s >= 0) return geometry.onExit(s);
        return geometry.onLoop((layout.exitS + s) % layout.perimeter);
      case BusState.waiting || BusState.gone:
        return null;
    }
  }

  /// A bus centered on [center] (a point of the road's centerline), heading
  /// [angle]. Drawn smaller than the 2-tile road and its 3-tile length on
  /// the engine side, so it stays on the road in corners.
  void paintBus(Canvas canvas, Bus bus, Offset center, double angle) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);
    final body = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-1.15, -0.55, 2.3, 1.1),
      const Radius.circular(0.25),
    );
    canvas.drawRRect(body, Paint()..color = bus.color.paint);
    canvas.drawRRect(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = bus.state == BusState.leaving ? 0.22 : 0.1
        ..color = bus.state == BusState.leaving
            ? const Color(0xFFFFFFFF)
            : const Color(0x99000000),
    );
    canvas.drawRect(
      const Rect.fromLTWH(0.78, -0.4, 0.2, 0.8),
      Paint()..color = const Color(0xCCFFFFFF),
    );
    canvas.restore();
    _label(canvas, center, '${bus.capacity - bus.passengerCount}');
  }

  static const _labelScale = 0.062;

  static void _label(Canvas canvas, Offset center, String text) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          fontFamily: 'Nunito',
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: Color(0xFFFFFFFF),
          shadows: [Shadow(color: Color(0xAA000000), blurRadius: 1.5)],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    // Laid out at a normal size and scaled down: text metrics at a font
    // size under one unit are rounded and push the label off center.
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(_labelScale);
    painter.paint(canvas, Offset(-painter.width / 2, -painter.height / 2));
    canvas.restore();
  }
}
