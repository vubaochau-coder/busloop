import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../../engine/legacy/math/fixed_point.dart';
import '../../engine/legacy/model/bus.dart';
import '../../engine/legacy/model/bus_state.dart';
import '../../engine/legacy/simulation/world.dart';
import '../rect_road_geometry.dart';
import '../road_pose.dart';
import '../sprites/bus_pixels.dart';
import '../sprites/sprite_colors.dart';
import '../sprites/sprite_sheet.dart';

/// Draws buses: on the entry road, the loop or the exit road, and in the
/// depot. The pixel number on a bus counts its free seats.
final class BusPainter {
  BusPainter(this.geometry);

  final RectRoadGeometry geometry;

  /// Tiles per sprite pixel: 16 pixels per tile, like the passengers.
  static const pixel = 1 / 16;
  static const _width = busPixelWidth * pixel;
  static const _length = busPixelLength * pixel;
  static const _squashWidth = busSquashPixelWidth * pixel;
  static const _squashLength = busSquashPixelLength * pixel;

  /// The free-seat plate sits this far behind the bus center, clear of the
  /// roof symbol.
  static const _plateBack = 9 * pixel;

  /// Draws the buses on the roads; [squashOf] gives each bus's squash, 0 to
  /// 1, right after a passenger boards.
  void paintActive(
    Canvas canvas,
    World world,
    double Function(int busId) squashOf,
  ) {
    for (final bus in world.active) {
      final front = _pose(bus, bus.s);
      final middle = _pose(bus, bus.s - world.config.busLength ~/ 2);
      final rear = _pose(bus, bus.s - world.config.busLength);
      if (front == null || middle == null || rear == null) continue;
      final axis = front.position - rear.position;
      final angle = math.atan2(axis.dy, axis.dx);
      paintBus(canvas, bus, middle.position, angle, squashOf(bus.id));
    }
  }

  /// Where the middle of [bus] is drawn, or `null` off the roads.
  Offset? centerOf(World world, Bus bus) =>
      _pose(bus, bus.s - world.config.busLength ~/ 2)?.position;

  /// Where the back of [bus] is drawn, or `null` off the roads.
  Offset? rearOf(World world, Bus bus) =>
      _pose(bus, bus.s - world.config.busLength)?.position;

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
  /// [angle]. Drawn narrower than the 2-tile road and shorter than its
  /// 3-tile length on the engine side, so it stays on the road in corners.
  void paintBus(
    Canvas canvas,
    Bus bus,
    Offset center,
    double angle, [
    double squash = 0,
  ]) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    // The sprite's front is at the top; heading 0 points right.
    canvas.rotate(angle + math.pi / 2);
    final squashed = squash > 0.4;
    final body = Rect.fromCenter(
      center: Offset.zero,
      width: squashed ? _squashWidth : _width,
      height: squashed ? _squashLength : _length,
    );
    if (bus.state == BusState.leaving) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(body.inflate(0.12), const Radius.circular(0.3)),
        Paint()..color = spriteWhite,
      );
    }
    final sheet = SpriteSheet.instance;
    final image = (squashed ? sheet.squashedBuses : sheet.buses)[bus.color]!;
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      body,
      SpriteSheet.paintFor(),
    );
    canvas.restore();
    final back = Offset.fromDirection(angle, -_plateBack);
    _plate(canvas, center + back, bus.capacity - bus.passengerCount);
  }

  /// The free seats in white pixel digits at twice their size on a dark
  /// plate, upright whatever the heading.
  static void _plate(Canvas canvas, Offset center, int seats) {
    final text = '$seats';
    const digitWidth = 6 * pixel;
    const gap = 2 * pixel;
    final width = text.length * digitWidth + (text.length - 1) * gap;
    final plate = Rect.fromCenter(
      center: center,
      width: width + 4 * pixel,
      height: 14 * pixel,
    );
    canvas.drawRect(plate, Paint()..color = const Color(0xD91E2128));
    final sheet = SpriteSheet.instance;
    var left = plate.left + 2 * pixel;
    for (final unit in text.codeUnits) {
      final digit = sheet.digits[unit - 0x30];
      canvas.drawImageRect(
        digit,
        const Rect.fromLTWH(0, 0, 3, 5),
        Rect.fromLTWH(left, plate.top + 2 * pixel, digitWidth, 10 * pixel),
        SpriteSheet.paintFor(),
      );
      left += digitWidth + gap;
    }
  }
}
