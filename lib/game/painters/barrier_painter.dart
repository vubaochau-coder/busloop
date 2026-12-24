import 'dart:math' as math;
import 'dart:ui';

import '../../engine/model/barrier.dart';
import '../../engine/model/lock_kind.dart';
import '../layout/scene_layout.dart';
import '../motion/easing.dart';
import '../scene/scene_barriers.dart';
import '../sprites/sprite_sheet.dart';

/// Draws barriers and cards (roadmap 4.12, mockup `barrier-card/`): a
/// post with a reader at one end of the edge a barrier closes and a red
/// and white arm along the edge, lifting once its card arrives; cards
/// floating over the passengers who hold them, and cards in the air.
final class BarrierPainter {
  const BarrierPainter({required this.tile, required this.pixel});

  /// The painter of the lot of [layout].
  BarrierPainter.of(SceneLayout layout)
    : this(tile: layout.tile, pixel: layout.pixel);

  /// Lot tile size, and one sprite pixel.
  final double tile;
  final double pixel;

  static const _outline = Color(0xFF1E2128);
  static const _red = Color(0xFFE0453A);
  static const _white = Color(0xFFF7F4EC);

  /// Sprite pixels of arm left once lifted, seen from above.
  static const double _stub = 2;

  /// Where the post of [barrier] stands: on the corner the edge starts
  /// at (its top end, or its left end on a row edge).
  static Offset postCenter(Barrier barrier, SceneLayout layout) {
    final half = layout.tile / 2;
    final side = barrier.side;
    final mid =
        layout.tileCenter(barrier.x.toDouble(), barrier.y.toDouble()) +
        Offset(side.dx * half, side.dy * half);
    return side.isHorizontal ? mid - Offset(0, half) : mid - Offset(half, 0);
  }

  /// Every barrier of [barriers] in the lot of [layout], shut, lifting or
  /// open, at [now].
  void paint(
    Canvas canvas,
    SceneLayout layout,
    SceneBarriers barriers,
    double now,
  ) {
    for (final barrier in barriers.barriers.values) {
      final lift = barriers.liftOf(barrier.lock, now);
      final nudge = barriers.nudgeOf(barrier.lock, now);
      paintAt(
        canvas,
        postCenter(barrier, layout),
        barrier.lock,
        alongRow: !barrier.side.isHorizontal,
        lift: lift,
        nudge: nudge,
      );
    }
  }

  /// A barrier of [lock] with its post at [post], its arm down the screen
  /// or, [alongRow], to the right; [lift] from 0 (shut) to 1 (open), and
  /// shaking while [nudge] (from 1 down to 0) calls out its card.
  void paintAt(
    Canvas canvas,
    Offset post,
    LockKind lock, {
    bool alongRow = false,
    double lift = 0,
    double nudge = 0,
  }) {
    final px = pixel;
    final full = tile / px - 4;
    final length = full - (full - _stub) * Easing.inOut(lift);
    final shake = math.sin(nudge * math.pi * 10) * nudge * 1.2;
    canvas
      ..save()
      ..translate(post.dx, post.dy)
      // Arms are drawn down the screen; a row edge turns them right.
      ..rotate(alongRow ? -math.pi / 2 : 0)
      ..scale(px)
      ..translate(shake, 0);
    _arm(canvas, length);
    final sheet = SpriteSheet.instance;
    final image = lift > 0
        ? sheet.openBarrierPosts[lock]!
        : sheet.barrierPosts[lock]!;
    canvas
      ..drawImage(
        image,
        Offset(-image.width / 2, -image.height / 2),
        SpriteSheet.paintFor(),
      )
      ..restore();
  }

  /// The arm, [length] sprite pixels from the post down: white and red
  /// bands three pixels long inside a dark outline.
  void _arm(Canvas canvas, double length) {
    const top = 3.0;
    final bottom = top + length;
    canvas.drawRect(
      Rect.fromLTRB(-2.5, top, 2.5, bottom + 1),
      Paint()..color = _outline,
    );
    var band = 0;
    for (var y = top; y < bottom; y += 3, band++) {
      canvas.drawRect(
        Rect.fromLTRB(-1.5, y, 1.5, math.min(y + 3, bottom)),
        Paint()..color = band.isEven ? _white : _red,
      );
    }
  }

  /// The card of [lock] floating over the passenger drawn in [box],
  /// bobbing with [now]; [glow] (0 to 1) rings it while a bus behind its
  /// barrier is tapped.
  void paintCardOver(
    Canvas canvas,
    Rect box,
    LockKind lock,
    double now, {
    double glow = 0,
    double opacity = 1,
  }) {
    final pixel = box.width / 16;
    final bob = (math.sin(now * 4 + box.left) * 0.8).roundToDouble();
    final at = Offset(box.center.dx, box.top + (2.5 + bob) * pixel);
    if (glow > 0 && (glow * 9).floor().isEven) {
      canvas.drawCircle(
        box.center - Offset(0, pixel * 2),
        box.width * 0.7,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = pixel * 1.5
          ..color = const Color(0xFFFFE9A0),
      );
    }
    _card(canvas, lock, at, pixel, opacity);
  }

  /// Cards in the air, flying to their post.
  void paintFlights(Canvas canvas, SceneBarriers barriers, double now) {
    for (final flight in barriers.flights) {
      final at = flight.positionAt(now, tile * 2.5);
      _card(canvas, flight.lock, at, pixel, 1);
    }
  }

  void _card(Canvas canvas, LockKind lock, Offset at, double pixel, double o) {
    final image = SpriteSheet.instance.cards[lock]!;
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..scale(pixel)
      ..drawImage(
        image,
        Offset(-image.width / 2, -image.height / 2),
        SpriteSheet.paintFor(o),
      )
      ..restore();
  }
}
