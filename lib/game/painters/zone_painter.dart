import 'dart:ui';

import '../../engine/legacy/math/fixed_point.dart';
import '../../engine/legacy/simulation/world.dart';
import '../sprites/sprite_sheet.dart';

/// Draws the passengers of every column: the curb row at the bottom of the
/// zone, deeper rows above, the top rows fading out (roadmap 5). Curb
/// passengers bob one pixel, column by column.
final class ZonePainter {
  const ZonePainter();

  static const _fadeRows = 3;
  static const _pixel = 1 / 16;

  /// The middle of the curb passenger of column [c], in tiles.
  static Offset curbCenter(World world, int c) =>
      Offset(2.5 + c, 1.5 + world.layout.visibleRows);

  void paint(Canvas canvas, World world, int Function(int column) bobOf) {
    final w = world.layout.columnCount.toDouble();
    final h = world.layout.visibleRows;
    final sheet = SpriteSheet.instance;
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(2, 2, w, h.toDouble()));
    for (var c = 0; c < world.columns.length; c++) {
      final column = world.columns[c];
      final fall = column.fallOffset / unitsPerTile;
      for (var k = 0; k < column.passengers.length && k <= h; k++) {
        final bob = k == 0 && fall == 0 ? bobOf(c) * _pixel : 0.0;
        final y = 2 + h - 1 - k - fall - bob;
        final fade = (h - k).clamp(0, _fadeRows) / _fadeRows;
        final image = sheet.passengers[column.passengers[k].color]!;
        canvas.drawImageRect(
          image,
          const Rect.fromLTWH(0, 0, 16, 16),
          Rect.fromLTWH(2.0 + c, y, 1, 1),
          SpriteSheet.paintFor(0.15 + 0.85 * fade),
        );
      }
    }
    canvas.restore();
  }
}
