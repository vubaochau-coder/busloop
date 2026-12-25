import 'package:flutter/rendering.dart';

import '../../../economy/bus_skin.dart';
import '../../../engine/model/bus_color.dart';
import '../../../game/motion/pose.dart';
import '../../../game/painters/bus_sprite_painter.dart';

/// Three buses of [skin] side by side (red, blue, yellow, three tiles
/// long), as they look in the lot, for a card of the shop (roadmap 10).
class SkinPreviewPainter extends CustomPainter {
  const SkinPreviewPainter(this.skin);

  final BusSkin skin;

  static const _colors = [BusColor.red, BusColor.blue, BusColor.yellow];

  /// Sprite pixels across the three buses and the gaps between them.
  static const _across = 3 * 16;

  @override
  void paint(Canvas canvas, Size size) {
    // Whole logical pixels per sprite pixel, so the art stays sharp.
    final pixel = (size.width / _across).floorToDouble().clamp(1.0, 8.0);
    final tile = pixel * 16;
    final buses = BusSpritePainter(tile, skin: skin);
    for (var i = 0; i < _colors.length; i++) {
      final center = Offset(size.width / 2 + (i - 1) * tile, size.height / 2);
      buses.paint(canvas, Pose(center, 0), _colors[i], 3, 3, arrow: true);
    }
  }

  @override
  bool shouldRepaint(SkinPreviewPainter oldDelegate) =>
      oldDelegate.skin != skin;
}
