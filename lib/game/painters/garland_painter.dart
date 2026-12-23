import 'dart:ui';

import '../ambience/day_phase.dart';
import '../sprites/holiday_pixels.dart';
import 'snow_cover_painter.dart';

/// A Christmas garland (roadmap 6.2): a green rope with tufts and a bulb
/// every six pixels, colors in turn; at night the bulbs glow and every
/// other one dims in turn. [pixel] is one sprite pixel.
final class GarlandPainter {
  const GarlandPainter({required this.pixel, required this.phase});

  final double pixel;
  final DayPhase phase;

  /// Strung from [left] to [right], the rope's bottom on [y], the bulbs
  /// hanging under it.
  void paint(Canvas canvas, double left, double right, double y, double clock) {
    if (right <= left) return;
    final u = pixel;
    final night = phase == DayPhase.night;
    final fill = Paint()..isAntiAlias = false;
    fill.color = SnowCoverPainter.lit(holidayColors['g']!, phase);
    canvas.drawRect(Rect.fromLTRB(left, y - u, right, y), fill);
    fill.color = SnowCoverPainter.lit(holidayColors['G']!, phase);
    for (var x = left; x < right; x += 3 * u) {
      canvas.drawRect(Rect.fromLTWH(x, y - 2 * u, u, u), fill);
    }
    final beat = (clock * 1.5).floor();
    var i = 0;
    for (var x = left + 2 * u; x < right - u; x += 6 * u, i++) {
      final color = garlandBulbs[i % garlandBulbs.length];
      final dim = night && (i + beat).isEven;
      fill.color = night
          ? color.withValues(alpha: dim ? 0.45 : 1)
          : SnowCoverPainter.lit(color, phase);
      canvas.drawRect(Rect.fromLTWH(x, y, u, u), fill);
    }
  }
}
