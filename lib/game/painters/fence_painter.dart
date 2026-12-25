import 'dart:ui';

import '../layout/scene_layout.dart';

/// The fence between the road Đ and the ring around the lot (roadmap 4.8,
/// 6.2): posts and a rail across the screen, open only around the top of
/// the ring's L lane, the one way from the lot to the station.
final class FencePainter {
  const FencePainter(this.layout);

  final SceneLayout layout;

  static const _wood = Color(0xFF6B5A3E);
  static const _rail = Color(0xFFD9C9A0);
  static const _shade = Color(0x66000000);

  /// Sprite pixels between two posts.
  static const int postEvery = 8;

  /// Width of the opening, in L lanes: buses turn while they drive through,
  /// and their corners swing half a lane past the L lane.
  static const double openingLanes = 2;

  /// The opening, left and right, centered on the L lane; on a narrow
  /// screen it reaches past the left edge, leaving no fence there.
  (double, double) get opening {
    final half = layout.ring * openingLanes / 2;
    return (layout.ringLeftX - half, layout.ringLeftX + half);
  }

  void paint(Canvas canvas) {
    final (left, right) = opening;
    _run(canvas, 0, left);
    _run(canvas, right, layout.size.width);
  }

  /// A stretch of fence from [left] to [right], with a post at both ends.
  void _run(Canvas canvas, double left, double right) {
    if (right - left < 1) return;
    final px = layout.pixel;
    final y = layout.roadBottom;
    final paint = Paint()..color = _shade;
    canvas.drawRect(Rect.fromLTRB(left, y + px, right, y + 2 * px), paint);
    paint.color = _rail;
    canvas.drawRect(Rect.fromLTRB(left, y - px, right, y + px), paint);
    final step = postEvery * px;
    final count = ((right - left - 2 * px) / step).floor();
    final spacing = count > 0 ? (right - left - 2 * px) / count : 0.0;
    for (var i = 0; i <= count; i++) {
      _paintPost(canvas, left + i * spacing, y, px, paint);
    }
  }

  void _paintPost(Canvas canvas, double x, double y, double px, Paint paint) {
    canvas
      ..drawRect(
        Rect.fromLTWH(x, y + 2 * px, 2 * px, px),
        paint..color = _shade,
      )
      ..drawRect(
        Rect.fromLTWH(x, y - 2 * px, 2 * px, 4 * px),
        paint..color = _wood,
      );
  }
}
