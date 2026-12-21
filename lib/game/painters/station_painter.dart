import 'dart:ui';

import '../../engine/model/station.dart';
import '../layout/scene_layout.dart';

/// The bay frames of the station (roadmap 4.10): all [Station.maxBays]
/// places are drawn, open ones as dashed frames in the warning color of
/// the station, the rest dimmed with a lock.
final class StationPainter {
  const StationPainter(this.layout);

  final SceneLayout layout;

  static const _lockedFill = Color(0xFF3F434B);
  static const _lockedLine = Color(0xFF7E848E);
  static const _lock = Color(0xFFB4BAC4);

  /// A lock, 7 × 7 sprite pixels.
  static const _lockPixels = [
    '..xxx..',
    '.x...x.',
    '.x...x.',
    'xxxxxxx',
    'xxx.xxx',
    'xxx.xxx',
    'xxxxxxx',
  ];

  void paint(Canvas canvas, int openBays, Color line) {
    for (var bay = 0; bay < Station.maxBays; bay++) {
      final frame = layout.bayFrame(bay);
      if (bay < openBays) {
        _dashed(canvas, frame, line);
      } else {
        canvas.drawRect(frame, Paint()..color = _lockedFill);
        _dashed(canvas, frame, _lockedLine);
        _paintLock(canvas, frame.center);
      }
    }
  }

  /// A frame of dashes 3 sprite pixels long, 2 apart, 1 pixel thick.
  void _dashed(Canvas canvas, Rect frame, Color color) {
    final pixel = layout.tile / 16;
    final paint = Paint()..color = color;
    final thick = pixel < 1.5 ? 1.5 : pixel;
    void run(Offset from, Offset step, double length) {
      for (var at = 0.0; at < length; at += 5 * pixel) {
        final dash = (length - at).clamp(0.0, 3 * pixel);
        final start = from + step * at;
        final end = start + step * dash;
        canvas.drawRect(
          Rect.fromPoints(start, end + Offset(thick, thick)),
          paint,
        );
      }
    }

    final w = frame.width - thick;
    final h = frame.height - thick;
    run(frame.topLeft, const Offset(1, 0), w);
    run(frame.topLeft + Offset(0, h), const Offset(1, 0), w);
    run(frame.topLeft, const Offset(0, 1), h);
    run(frame.topLeft + Offset(w, 0), const Offset(0, 1), h);
  }

  void _paintLock(Canvas canvas, Offset center) {
    final pixel = layout.tile / 16;
    final paint = Paint()..color = _lock;
    final size = _lockPixels.length;
    final origin = center - Offset(size * pixel / 2, size * pixel / 2);
    for (var y = 0; y < size; y++) {
      for (var x = 0; x < size; x++) {
        if (_lockPixels[y][x] != 'x') continue;
        canvas.drawRect(
          Rect.fromLTWH(
            origin.dx + x * pixel,
            origin.dy + y * pixel,
            pixel,
            pixel,
          ),
          paint,
        );
      }
    }
  }
}
