import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/rendering.dart';

import '../../../economy/passenger_skin.dart';
import '../../../engine/model/bus_color.dart';
import '../../../game/sprites/sprite_sheet.dart';

/// Three passengers in [skin] side by side (red, blue, yellow), as they
/// look in the passenger zone, for a card of the shop (roadmap 10).
class PassengerSkinPreviewPainter extends CustomPainter {
  const PassengerSkinPreviewPainter(this.skin);

  final PassengerSkin skin;

  static const _colors = [BusColor.red, BusColor.blue, BusColor.yellow];

  /// Sprite pixels across the three passengers and the gaps between them.
  static const _across = 3 * 17;

  @override
  void paint(Canvas canvas, Size size) {
    // Whole device pixels per sprite pixel, so the art stays sharp.
    final ratio = PlatformDispatcher.instance.implicitView?.devicePixelRatio;
    final dpr = ratio ?? 1;
    final pixel =
        (size.width * dpr / _across).floorToDouble().clamp(dpr, 6 * dpr) / dpr;
    final side = pixel * 16;
    final sprites = SpriteSheet.instance.passengers[skin]!;
    final paint = SpriteSheet.paintFor();
    for (var i = 0; i < _colors.length; i++) {
      final center = Offset(
        ((size.width / 2 + (i - 1) * pixel * 17) * dpr).roundToDouble() / dpr,
        (size.height / 2 * dpr).roundToDouble() / dpr,
      );
      canvas.drawImageRect(
        sprites[_colors[i]]!,
        const Rect.fromLTWH(0, 0, 16, 16),
        Rect.fromCenter(center: center, width: side, height: side),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(PassengerSkinPreviewPainter oldDelegate) =>
      oldDelegate.skin != skin;
}
