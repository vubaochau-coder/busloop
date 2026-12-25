import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/rendering.dart';

import '../../../economy/passenger_skin.dart';
import '../../../engine/model/bus_color.dart';
import '../../../game/sprites/sprite_sheet.dart';

/// One passenger in [skin], as they look in the passenger zone, for a
/// card or a tab of the shop (roadmap 10).
class PassengerSkinPreviewPainter extends CustomPainter {
  const PassengerSkinPreviewPainter(this.skin, {this.color = BusColor.blue});

  final PassengerSkin skin;
  final BusColor color;

  @override
  void paint(Canvas canvas, Size size) {
    // Whole device pixels per sprite pixel, so the art stays sharp.
    final ratio = PlatformDispatcher.instance.implicitView?.devicePixelRatio;
    final dpr = ratio ?? 1;
    final pixel =
        (size.shortestSide * dpr / 16).floorToDouble().clamp(dpr, 4 * dpr) /
        dpr;
    paintAt(canvas, skin, color, size.center(Offset.zero), pixel, dpr: dpr);
  }

  /// A passenger around [center], [pixel] logical pixels a sprite pixel,
  /// on whole device pixels.
  static void paintAt(
    Canvas canvas,
    PassengerSkin skin,
    BusColor color,
    Offset center,
    double pixel, {
    double dpr = 1,
  }) {
    final side = pixel * 16;
    double snap(double at) => ((at - side / 2) * dpr).roundToDouble() / dpr;
    canvas.drawImageRect(
      SpriteSheet.instance.passengers[skin]![color]!,
      const Rect.fromLTWH(0, 0, 16, 16),
      Rect.fromLTWH(snap(center.dx), snap(center.dy), side, side),
      SpriteSheet.paintFor(),
    );
  }

  @override
  bool shouldRepaint(PassengerSkinPreviewPainter oldDelegate) =>
      oldDelegate.skin != skin || oldDelegate.color != color;
}
