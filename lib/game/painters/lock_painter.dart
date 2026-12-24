import 'dart:math' as math;
import 'dart:ui';

import '../../engine/model/lock_kind.dart';
import '../motion/pose.dart';
import '../scene/lock_burst.dart';
import '../scene/scene_locks.dart';
import '../sprites/bus_pixels.dart';
import '../sprites/sprite_sheet.dart';

/// Draws locks and keys (roadmap 4.12, mockup `locked-bus/`): a chain
/// across a locked bus with its padlock over the seats, keys floating over
/// the passengers who hold them, keys flying to their lock and locks
/// springing open. One sprite pixel is `tile / 16` ([tile] is the size
/// of 16 sprite pixels, `SceneLayout.busTile` in the lot).
final class LockPainter {
  const LockPainter(this.tile);

  /// Lot tile size.
  final double tile;

  double get _pixel => tile / 16;

  /// Where the padlock of a bus of [length] at [pose] hangs: over its
  /// seats, where the seats left are written on other buses.
  static Offset lockCenter(Pose pose, int length, double tile) {
    final pixel = tile / 16 * pose.scale;
    final (lx, ly) = busLabelCenter(length);
    final long = busPixelLength(length);
    final local = Offset(lx - busPixelWidth / 2, ly - long / 2) * pixel;
    final cos = math.cos(pose.angle);
    final sin = math.sin(pose.angle);
    return pose.center +
        Offset(
          local.dx * cos - local.dy * sin,
          local.dx * sin + local.dy * cos,
        );
  }

  /// The chain across the bus of [length] at [pose] and its [lock], which
  /// shakes while [nudge] (from 1 down to 0) calls out its key.
  void paintOnBus(
    Canvas canvas,
    Pose pose,
    int length,
    LockKind lock,
    double nudge,
  ) {
    final sheet = SpriteSheet.instance;
    final center = lockCenter(pose, length, tile);
    final pixel = _pixel * pose.scale;
    _shade(canvas, pose, length, pixel);
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..rotate(pose.angle)
      ..scale(pixel);
    final chain = sheet.chain;
    canvas
      ..drawImage(
        chain,
        Offset(-chain.width / 2, -chain.height / 2),
        SpriteSheet.paintFor(),
      )
      ..restore();
    final swing = math.sin(nudge * math.pi * 8) * nudge * 0.35;
    _upright(canvas, sheet.padlocks[lock]!, center, pixel, angle: swing);
  }

  /// A locked bus is shaded dark and ringed in pink, a color no bus has,
  /// so it stands out among buses of every color (roadmap 4.12): square
  /// corners, two sprite pixels thick, just outside the body.
  void _shade(Canvas canvas, Pose pose, int length, double pixel) {
    final w = busPixelWidth / 2;
    final h = busPixelLength(length) / 2;
    canvas
      ..save()
      ..translate(pose.center.dx, pose.center.dy)
      ..rotate(pose.angle)
      ..scale(pixel)
      ..drawRect(Rect.fromLTRB(-w + 1, -h + 1, w - 1, h - 1), _dark);
    for (final side in [
      Rect.fromLTRB(-w - 2, -h - 2, w + 2, -h),
      Rect.fromLTRB(-w - 2, h, w + 2, h + 2),
      Rect.fromLTRB(-w - 2, -h, -w, h),
      Rect.fromLTRB(w, -h, w + 2, h),
    ]) {
      canvas.drawRect(side, _ring);
    }
    canvas.restore();
  }

  static final Paint _dark = Paint()..color = const Color(0x9E10131A);
  static final Paint _ring = Paint()..color = const Color(0xFFFF3FD0);

  /// The key of [lock] floating over the passenger drawn in [box], bobbing
  /// with [now]; [glow] (0 to 1) rings it while its locked bus is tapped.
  void paintKeyOver(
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
    _upright(
      canvas,
      SpriteSheet.instance.keys[lock]!,
      at,
      pixel,
      opacity: opacity,
    );
  }

  /// Keys in the air and locks springing open.
  void paintMoving(Canvas canvas, SceneLocks locks, double now) {
    final sheet = SpriteSheet.instance;
    for (final flight in locks.flights) {
      final at = flight.positionAt(now, tile * 2.5);
      final spin = flight.progressAt(now).clamp(0.0, 1.0) * math.pi * 2;
      _upright(canvas, sheet.keys[flight.lock]!, at, _pixel, angle: spin);
    }
    for (final burst in locks.bursts) {
      _burst(canvas, sheet, burst, now);
    }
  }

  /// The open padlock pops up over the bus and fades.
  void _burst(Canvas canvas, SpriteSheet sheet, LockBurst burst, double now) {
    final k = burst.progressAt(now).clamp(0.0, 1.0);
    final rise = (1 - (1 - k) * (1 - k)) * tile * 1.2;
    _upright(
      canvas,
      sheet.openPadlocks[burst.lock]!,
      burst.at - Offset(0, rise),
      _pixel * (1 + k * 0.4),
      opacity: 1 - k * k,
    );
  }

  /// [image] centered on [at], [pixel] wide per sprite pixel, turned by
  /// [angle].
  void _upright(
    Canvas canvas,
    Image image,
    Offset at,
    double pixel, {
    double angle = 0,
    double opacity = 1,
  }) {
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..rotate(angle)
      ..scale(pixel)
      ..drawImage(
        image,
        Offset(-image.width / 2, -image.height / 2),
        SpriteSheet.paintFor(opacity),
      )
      ..restore();
  }
}
