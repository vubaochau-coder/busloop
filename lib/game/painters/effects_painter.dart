import 'package:flutter/animation.dart';
import 'package:flutter/painting.dart';

import '../scene/floating_text.dart';
import '../scene/pop.dart';
import '../scene/scene_effects.dart';

/// Draws bursts of pixels, pops and floating words (roadmap 4.8).
final class EffectsPainter {
  const EffectsPainter();

  void paint(Canvas canvas, SceneEffects effects, double now) {
    final paint = Paint();
    for (final particle in effects.particles) {
      paint.color = particle.color.withValues(
        alpha: particle.life.clamp(0.0, 1.0),
      );
      canvas.drawRect(
        Rect.fromCenter(
          center: particle.position,
          width: particle.size,
          height: particle.size,
        ),
        paint,
      );
    }
    for (final pop in effects.pops) {
      _pop(canvas, pop, now);
    }
    for (final text in effects.texts) {
      _text(canvas, text, now);
    }
  }

  /// A square ring of pixels growing out of the landing point, thinner
  /// as it fades.
  void _pop(Canvas canvas, Pop pop, double now) {
    final k = pop.progressAt(now).clamp(0.0, 1.0);
    final half = pop.size * (0.35 + 0.65 * Curves.easeOut.transform(k));
    final width = (3 * (1 - k)).ceilToDouble().clamp(1.0, 3.0);
    canvas.drawRect(
      Rect.fromCenter(center: pop.position, width: half * 2, height: half * 2),
      Paint()
        ..isAntiAlias = false
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..color = pop.color.withValues(alpha: 1 - k * k),
    );
  }

  void _text(Canvas canvas, FloatingText text, double now) {
    final k = ((now - text.startAt) / FloatingText.seconds).clamp(0.0, 1.0);
    final style = TextStyle(
      fontFamily: 'Nunito',
      fontWeight: FontWeight.w800,
      fontSize: text.fontSize,
    );
    final at = text.position - Offset(0, k * 30);
    for (final stroke in [true, false]) {
      final painter = TextPainter(
        text: TextSpan(
          text: text.text,
          style: stroke
              ? style.copyWith(
                  foreground: Paint()
                    ..style = PaintingStyle.stroke
                    ..strokeWidth = 4
                    ..color = Color.fromRGBO(27, 29, 34, 1 - k),
                )
              : style.copyWith(color: text.color.withValues(alpha: 1 - k)),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.paint(canvas, at - Offset(painter.width / 2, painter.height / 2));
      painter.dispose();
    }
  }
}
