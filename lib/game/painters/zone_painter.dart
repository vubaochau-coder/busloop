import 'dart:ui';

import '../../engine/math/fixed_point.dart';
import '../../engine/simulation/world.dart';
import '../bus_palette.dart';

/// Draws the passengers of every column: the curb row at the bottom of the
/// zone, deeper rows above, the top rows fading out (roadmap 5).
final class ZonePainter {
  const ZonePainter();

  static const _fadeRows = 3;
  static const _outline = Color(0xFF1E2128);

  void paint(Canvas canvas, World world) {
    final w = world.layout.columnCount.toDouble();
    final h = world.layout.visibleRows;
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(2, 2, w, h.toDouble()));
    for (var c = 0; c < world.columns.length; c++) {
      final column = world.columns[c];
      final fall = column.fallOffset / unitsPerTile;
      for (var k = 0; k < column.passengers.length && k <= h; k++) {
        final y = 2 + h - 0.5 - k - fall;
        final fade = (h - k).clamp(0, _fadeRows) / _fadeRows;
        final alpha = 0.15 + 0.85 * fade;
        final color = column.passengers[k].color.paint;
        final center = Offset(2.5 + c, y);
        canvas.drawCircle(
          center,
          0.4,
          Paint()..color = _outline.withValues(alpha: alpha),
        );
        canvas.drawCircle(
          center,
          0.32,
          Paint()..color = color.withValues(alpha: alpha),
        );
      }
    }
    canvas.restore();
  }
}
