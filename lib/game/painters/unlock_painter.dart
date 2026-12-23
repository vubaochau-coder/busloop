import 'dart:math' as math;

import 'package:flutter/animation.dart';
import 'package:flutter/painting.dart';

import '../../widgets/pixel_icon.dart';
import '../../widgets/pixel_icon_painter.dart';
import '../scene/scene_effects.dart';
import '../scene/unlock.dart';

/// Draws bay places breaking open (roadmap 4.10): the locked plate shakes
/// with its padlock swelling, then flashes white and is gone while the
/// padlock flies up and fades (the pieces are particles of
/// [SceneEffects]).
final class UnlockPainter {
  const UnlockPainter(this.tile);

  final double tile;

  double get _pixel => tile / 16;

  void paint(Canvas canvas, SceneEffects effects, double now) {
    for (final unlock in effects.unlocks) {
      final k = unlock.progressAt(now).clamp(0.0, 1.0);
      if (k < Unlock.burstShare) {
        _shaking(canvas, unlock, k / Unlock.burstShare);
      } else {
        final s = (k - Unlock.burstShare) / (1 - Unlock.burstShare);
        _bursting(canvas, unlock, s);
      }
    }
  }

  /// The plate still there, [s] of the way to bursting.
  void _shaking(Canvas canvas, Unlock unlock, double s) {
    final shake = math.sin(s * math.pi * 10) * _pixel * (0.5 + 1.5 * s);
    final frame = unlock.frame.shift(Offset(shake, 0));
    canvas.drawRect(frame, Paint()..color = SceneEffects.plate);
    _lock(canvas, frame, 11 * (1 + 0.35 * s), 0, 1);
  }

  /// The plate gone, [s] of the way after the burst.
  void _bursting(Canvas canvas, Unlock unlock, double s) {
    final frame = unlock.frame;
    final flash = (1 - s * 4).clamp(0.0, 1.0);
    if (flash > 0) {
      canvas.drawRect(
        frame,
        Paint()..color = Color.fromRGBO(255, 255, 255, 0.85 * flash),
      );
    }
    final rise = Curves.easeOut.transform(s) * 2 * tile;
    _lock(canvas, frame, 11 * (1.35 + 0.4 * s), rise, 1 - s);
  }

  /// The padlock, [size] sprite pixels square, where the paid plate shows
  /// it, [rise] logical pixels higher, at [alpha].
  void _lock(Canvas canvas, Rect frame, double size, double rise, double a) {
    final side = size * _pixel;
    final center = Offset(frame.center.dx, frame.top + 14 * _pixel - rise);
    canvas
      ..saveLayer(
        Rect.fromCenter(center: center, width: side, height: side),
        Paint()..color = Color.fromRGBO(0, 0, 0, a.clamp(0.0, 1.0)),
      )
      ..translate(center.dx - side / 2, center.dy - side / 2);
    PixelIconPainter(PixelIcon.lock).paint(canvas, Size(side, side));
    canvas.restore();
  }
}
