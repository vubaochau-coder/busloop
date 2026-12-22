import 'dart:math' as math;
import 'dart:ui';

import '../scene/scenery_kind.dart';
import '../scene/scenery_spot.dart';
import '../sprites/sprite_sheet.dart';

/// Draws the scenery spots at [clock] seconds (roadmap 6.2): plants sway
/// frame by frame, each on its own beat; butterflies flap and wander, only
/// when [butterflies] (a clear day).
final class SceneryPainter {
  const SceneryPainter(this.spots, {this.butterflies = true});

  final List<ScenerySpot> spots;
  final bool butterflies;

  void paint(Canvas canvas, double clock) {
    final sheet = SpriteSheet.instance;
    final paint = SpriteSheet.paintFor();
    for (final spot in spots) {
      if (!butterflies && spot.kind == SceneryKind.butterfly) continue;
      final frames = sheet.scenery[spot.kind]!;
      final beat = clock / spot.kind.frameSeconds + spot.phase * frames.length;
      final image = frames[beat.floor() % frames.length];
      final w = image.width * spot.pixel;
      final h = image.height * spot.pixel;
      final foot = _footAt(spot, clock);
      canvas.drawImageRect(
        image,
        Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
        Rect.fromLTWH(foot.dx - w / 2, foot.dy - h, w, h),
        paint,
      );
    }
  }

  /// Where [spot] stands: plants stay; a butterfly loops around its roam.
  static Offset _footAt(ScenerySpot spot, double clock) {
    final roam = spot.roam;
    if (spot.kind != SceneryKind.butterfly || roam == null) return spot.foot;
    final t = clock * 0.6 + spot.phase;
    return roam.center +
        Offset(
          math.sin(t) * roam.width / 2,
          math.sin(t * 1.7 + 1) * roam.height / 2,
        );
  }
}
