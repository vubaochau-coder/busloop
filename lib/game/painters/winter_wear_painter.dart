import 'dart:ui';

import '../sprites/sprite_sheet.dart';
import 'pixel_noise.dart';

/// Winter clothes over passengers when it snows (roadmap 6.2): everyone
/// wears a buttoned coat; each passenger, known by a seed that stays
/// theirs while they wait, wears a hat about half the time and a scarf
/// about a third of the time; at Christmas ([holiday]) about a third of
/// the hats are Santa hats. Passengers in a helmet ([hats] false: roadmap
/// 10) wear no hat.
final class WinterWearPainter {
  const WinterWearPainter({this.holiday = false, this.hats = true});

  final bool holiday;

  /// Whether hats may be drawn: not over a helmet.
  final bool hats;

  /// Draws [seed]'s clothes over the passenger drawn in [box].
  void paint(Canvas canvas, int seed, Rect box, [double opacity = 1]) {
    final knits = SpriteSheet.instance.winterWear;
    final paint = SpriteSheet.paintFor(opacity);
    const source = Rect.fromLTWH(0, 0, 16, 16);
    canvas.drawImageRect(knits[3], source, box, paint);
    if (PixelNoise.unit(seed, 31) < 0.35) {
      canvas.drawImageRect(knits[2], source, box, paint);
    }
    final hat = PixelNoise.unit(seed, 37);
    if (!hats || hat >= 0.6) return;
    final pick = holiday && hat < 0.2 ? 4 : (hat < 0.4 ? 0 : 1);
    canvas.drawImageRect(knits[pick], source, box, paint);
  }
}
