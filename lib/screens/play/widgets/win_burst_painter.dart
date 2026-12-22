import 'package:flutter/rendering.dart';

import '../../../widgets/pixel_icon.dart';
import '../../../widgets/pixel_icon_painter.dart';
import '../celebration/win_burst.dart';

/// Paints a [WinBurst]: confetti squares flipping as they fall, then the
/// coins flying to the wallet over them.
class WinBurstPainter extends CustomPainter {
  WinBurstPainter(this.burst, {super.repaint});

  final WinBurst burst;

  /// Side of a flying coin, in logical pixels.
  static const double coinSize = 22;

  static const _coin = PixelIconPainter(PixelIcon.coin);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..isAntiAlias = false;
    for (final piece in burst.confetti) {
      final width = (piece.size * piece.flip).roundToDouble();
      final fade = piece.age < 2 ? 1.0 : (2.6 - piece.age) / 0.6;
      paint.color = piece.color.withValues(alpha: fade.clamp(0.0, 1.0));
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(
            piece.position.dx.roundToDouble(),
            piece.position.dy.roundToDouble(),
          ),
          width: width < 2 ? 2 : width,
          height: piece.size,
        ),
        paint,
      );
    }
    final now = burst.clock;
    for (final coin in burst.coins) {
      if (!coin.flyingAt(now)) continue;
      final side = (coinSize * coin.scaleAt(now)).roundToDouble();
      final at = coin.positionAt(now);
      canvas
        ..save()
        ..translate(
          (at.dx - side / 2).roundToDouble(),
          (at.dy - side / 2).roundToDouble(),
        );
      _coin.paint(canvas, Size.square(side));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(WinBurstPainter old) => old.burst != burst;
}
