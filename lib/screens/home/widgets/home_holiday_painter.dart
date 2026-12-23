import 'dart:ui';

import '../../../game/ambience/ambience.dart';
import '../../../game/ambience/day_phase.dart';
import '../../../game/painters/gift_pile_painter.dart';
import '../../../game/painters/lit_sprite_painter.dart';
import '../../../game/painters/snow_cover_painter.dart';
import '../../../game/sprites/holiday_pixels.dart';
import 'home_passenger_painter.dart';
import 'home_terminal_painter.dart';

/// Christmas on the home scene (roadmap 6.2), from December 1 to January
/// 6 and whenever it snows: a garland of lights along the awning, a
/// wreath on each side of the clock, candy-striped lamp posts and a tree
/// with presents by a door where nobody waits. Drawn
/// after the light of the hour; at night the lights glow and twinkle.
final class HomeHolidayPainter {
  const HomeHolidayPainter({
    required this.terminal,
    required this.roadTop,
    required this.lampXs,
  });

  final HomeTerminalPainter terminal;
  final double roadTop;

  /// Where the lamp posts stand, wound with candy stripes.
  final List<double> lampXs;

  void paint(Canvas canvas, Ambience ambience, double clock) {
    if (!ambience.holiday) return;
    final u = terminal.unit;
    final base = terminal.base;
    final phase = ambience.phase;
    final night = phase == DayPhase.night;
    final middle = terminal.width / 2;
    for (final left in [middle - 17 * u, middle + 8 * u]) {
      LitSpritePainter(
        wreathPixels,
        holidayColors,
        pixel: u,
        phase: phase,
      ).paintAt(canvas, Offset(left, base - 33 * u));
    }
    _garland(canvas, base - 21 * u, phase, clock);
    final tree = Offset(
      terminal.cellLeft(HomePassengerPainter.treeCell) + 8 * u,
      roadTop - u,
    );
    LitSpritePainter(
      christmasTreePixels,
      holidayColors,
      pixel: u,
      phase: phase,
      glow: night ? const {'y', 'r', 'o'} : const {},
    ).paintOn(canvas, tree);
    GiftPilePainter(pixel: u, phase: phase).paint(canvas, tree);
    _candyPoles(canvas, phase);
  }

  /// Red stripes wound round the lamp posts, every third pixel.
  void _candyPoles(Canvas canvas, DayPhase phase) {
    final u = terminal.unit;
    final fill = Paint()
      ..isAntiAlias = false
      ..color = SnowCoverPainter.lit(candyStripe, phase);
    for (final x in lampXs) {
      for (var up = 5; up < 52; up += 3) {
        canvas.drawRect(Rect.fromLTWH(x - u, roadTop - up * u, 2 * u, u), fill);
      }
    }
  }

  /// A green rope along the top of the awning with tufts, and a bulb every
  /// six pixels, colors in turn; at night every other bulb dims in turn.
  void _garland(Canvas canvas, double y, DayPhase phase, double clock) {
    final u = terminal.unit;
    final width = terminal.width;
    final fill = Paint()..isAntiAlias = false;
    fill.color = SnowCoverPainter.lit(holidayColors['g']!, phase);
    canvas.drawRect(Rect.fromLTWH(0, y - u, width, u), fill);
    fill.color = SnowCoverPainter.lit(holidayColors['G']!, phase);
    for (var x = 0.0; x < width; x += 3 * u) {
      canvas.drawRect(Rect.fromLTWH(x, y - 2 * u, u, u), fill);
    }
    final beat = (clock * 1.5).floor();
    var i = 0;
    for (var x = 2 * u; x < width; x += 6 * u, i++) {
      final color = garlandBulbs[i % garlandBulbs.length];
      final dim = phase == DayPhase.night && (i + beat).isEven;
      fill.color = phase == DayPhase.night
          ? color.withValues(alpha: dim ? 0.45 : 1)
          : SnowCoverPainter.lit(color, phase);
      canvas.drawRect(Rect.fromLTWH(x, y, u, u), fill);
    }
  }
}
