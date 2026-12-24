import 'dart:math' as math;

import 'package:flutter/rendering.dart';

/// Eight square sparks flying out of a day as it turns into a star,
/// fading as they go; [progress] from 0 to 1.
class ChallengeSparksPainter extends CustomPainter {
  const ChallengeSparksPainter(this.progress);

  final double progress;

  static const _gold = Color(0xFFF6C531);
  static const _white = Color(0xFFFFFFFF);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final reach = size.shortestSide * 0.9 * progress;
    final alpha = 1 - progress;
    final paint = Paint();
    for (var i = 0; i < 8; i++) {
      final angle = i * math.pi / 4;
      final at = center + Offset(math.cos(angle), math.sin(angle)) * reach;
      paint.color = (i.isEven ? _gold : _white).withValues(alpha: alpha);
      canvas.drawRect(Rect.fromCenter(center: at, width: 6, height: 6), paint);
    }
  }

  @override
  bool shouldRepaint(ChallengeSparksPainter old) => old.progress != progress;
}
