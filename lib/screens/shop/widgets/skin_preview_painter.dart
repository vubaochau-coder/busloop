import 'dart:math' as math;

import 'package:flutter/rendering.dart';

import '../../../economy/bus_skin.dart';
import '../../../engine/model/bus_color.dart';
import '../../../game/motion/pose.dart';
import '../../../game/painters/bus_sprite_painter.dart';

/// One bus of [skin], facing up or [sideways], for a card or a tab of the
/// shop (roadmap 10).
class SkinPreviewPainter extends CustomPainter {
  const SkinPreviewPainter(
    this.skin, {
    this.color = BusColor.blue,
    this.length = 3,
    this.sideways = false,
  });

  final BusSkin skin;
  final BusColor color;

  /// Tiles long.
  final int length;
  final bool sideways;

  /// Whether the shop shows [skin] with the arrow it has in the lot. The
  /// arrow hides the driver and the engine cover of the race car, so the
  /// shop shows that one as it looks on the road.
  static bool arrowOn(BusSkin skin) => skin != BusSkin.raceCar;

  @override
  void paint(Canvas canvas, Size size) {
    final along = sideways ? size.width : size.height;
    // Quarters of a logical pixel, so the art stays sharp on most phones.
    final pixel = ((along / (length * 16) * 4).floor() / 4).clamp(0.5, 4.0);
    BusSpritePainter(pixel * 16, skin: skin).paint(
      canvas,
      Pose(size.center(Offset.zero), sideways ? math.pi / 2 : 0),
      color,
      length,
      2 * length,
      arrow: arrowOn(skin),
    );
  }

  @override
  bool shouldRepaint(SkinPreviewPainter oldDelegate) =>
      oldDelegate.skin != skin ||
      oldDelegate.color != color ||
      oldDelegate.length != length ||
      oldDelegate.sideways != sideways;
}
