import 'dart:ui';

import '../../../game/ambience/ambience.dart';
import '../../../game/ambience/day_phase.dart';
import '../../../game/painters/garland_painter.dart';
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
    GarlandPainter(
      pixel: u,
      phase: phase,
    ).paint(canvas, 0, terminal.width, base - 21 * u, clock);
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
  }

  /// Red stripes wound round the lamp posts, every third pixel; drawn
  /// after the posts, which stand in front of the rest.
  void paintCandyPoles(Canvas canvas, Ambience ambience) {
    if (!ambience.holiday) return;
    final phase = ambience.phase;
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
}
