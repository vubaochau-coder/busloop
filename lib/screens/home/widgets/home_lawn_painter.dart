import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

import '../../../game/ambience/ambience.dart';
import '../../../game/painters/ambience_painter.dart';
import '../../../game/scene/scenery_kind.dart';
import '../../../game/sprites/sprite_sheet.dart';

/// The lawn under the home screen's road, behind the buttons: grass with
/// a few tufts and flowers from the game, swaying with [clock], below a
/// wooden fence along the road, in the light and weather of [ambience].
/// [unit] is one sprite pixel.
class HomeLawnPainter extends CustomPainter {
  HomeLawnPainter({
    required this.unit,
    required this.clock,
    this.ambience = Ambience.clearDay,
  }) : super(repaint: clock);

  final double unit;
  final ValueListenable<double> clock;
  final Ambience ambience;

  static const _grass = Color(0xFF3D6B4F);
  static const _lawn = Color(0xFF2F5640);
  static const _wood = Color(0xFF6B5A3E);
  static const _rail = Color(0xFFD9C9A0);
  static const _shade = Color(0x66000000);

  /// Plants: kind, across (share of the width), down (share of the height).
  static const _plants = [
    (SceneryKind.tuft, 0.06, 0.22),
    (SceneryKind.redFlower, 0.93, 0.3),
    (SceneryKind.tuft, 0.88, 0.62),
    (SceneryKind.yellowFlower, 0.04, 0.7),
    (SceneryKind.whiteFlower, 0.5, 0.96),
    (SceneryKind.tuft, 0.2, 0.97),
    (SceneryKind.tuft, 0.78, 0.97),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()..isAntiAlias = false;
    canvas
      ..drawRect(Offset.zero & size, fill..color = _grass)
      ..drawRect(
        Rect.fromLTWH(0, 3 * unit, size.width, 3 * unit),
        fill..color = _lawn,
      );
    _plantsAt(canvas, size, clock.value);
    _fence(canvas, size, fill);
    AmbiencePainter(ambience, pixel: unit)
      ..paintLight(canvas, Offset.zero & size)
      ..paintWeather(canvas, Offset.zero & size, clock.value);
  }

  void _plantsAt(Canvas canvas, Size size, double time) {
    final sheet = SpriteSheet.instance;
    final paint = SpriteSheet.paintFor();
    for (var i = 0; i < _plants.length; i++) {
      final (kind, across, down) = _plants[i];
      final frames = sheet.scenery[kind]!;
      final image =
          frames[(time / kind.frameSeconds + i * 0.4).floor() % frames.length];
      final w = image.width * unit;
      final h = image.height * unit;
      final foot = Offset(
        size.width * across,
        8 * unit + (size.height - 10 * unit) * down,
      );
      canvas.drawImageRect(
        image,
        Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
        Rect.fromLTWH(foot.dx - w / 2, foot.dy - h, w, h),
        paint,
      );
    }
  }

  /// A rail along the top edge with a post every 8 pixels.
  void _fence(Canvas canvas, Size size, Paint fill) {
    final y = 2 * unit;
    canvas
      ..drawRect(
        Rect.fromLTWH(0, y + unit, size.width, unit),
        fill..color = _shade,
      )
      ..drawRect(
        Rect.fromLTWH(0, y - unit, size.width, 2 * unit),
        fill..color = _rail,
      );
    for (var x = 3 * unit; x < size.width; x += 8 * unit) {
      canvas
        ..drawRect(
          Rect.fromLTWH(x, y + 2 * unit, 2 * unit, unit),
          fill..color = _shade,
        )
        ..drawRect(
          Rect.fromLTWH(x, y - 2 * unit, 2 * unit, 4 * unit),
          fill..color = _wood,
        );
    }
  }

  @override
  bool shouldRepaint(HomeLawnPainter old) =>
      old.unit != unit || old.clock != clock || old.ambience != ambience;
}
