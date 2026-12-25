import 'dart:ui';

import '../../../economy/passenger_skin.dart';
import '../../../engine/model/bus_color.dart';
import '../../../game/ambience/ambience.dart';
import '../../../game/ambience/weather.dart';
import '../../../game/painters/winter_wear_painter.dart';
import '../../../game/sprites/sprite_sheet.dart';
import 'home_terminal_painter.dart';

/// The passengers waiting at the terminal's doors on the home screen
/// (roadmap 5, 6.2), each hopping now and then, in winter clothes when it
/// snows; the doors beside the snowman stay free then, so that it shows.
final class HomePassengerPainter {
  const HomePassengerPainter({required this.terminal, required this.ambience});

  final HomeTerminalPainter terminal;
  final Ambience ambience;

  /// Passengers at the doors, from the middle out (null: nobody there).
  static const _waiting = [
    BusColor.red,
    BusColor.blue,
    BusColor.yellow,
    null,
    BusColor.green,
    BusColor.purple,
    BusColor.orange,
    null,
  ];

  /// The door the snowman stands at, and the one the Christmas tree
  /// stands at: nobody waits there.
  static const snowmanCell = -2;
  static const treeCell = -3;

  bool get _snow => ambience.weather == Weather.snow;

  /// Draws them with their feet on [feet] at [time] seconds.
  void paint(Canvas canvas, double feet, double time) {
    final unit = terminal.unit;
    final sheet = SpriteSheet.instance;
    final paint = SpriteSheet.paintFor();
    final wear = WinterWearPainter(holiday: ambience.holiday);
    for (final cell in terminal.cells) {
      final turn = cell < 0 ? -cell * 2 - 1 : cell * 2;
      final color = _waiting[turn % _waiting.length];
      if (color == null) continue;
      if (_snow && (cell - snowmanCell).abs() == 1) continue;
      if (ambience.holiday && cell == treeCell) continue;
      final beat = (time * 1.5 + turn * 0.37) % 4;
      final hop = beat < 0.25 ? unit : 0.0;
      final top = feet - 16 * unit - hop;
      final box = Offset(terminal.cellLeft(cell), top) & Size.square(16 * unit);
      canvas.drawImageRect(
        sheet.passengers[PassengerSkin.classic]![color]!,
        const Rect.fromLTWH(0, 0, 16, 16),
        box,
        paint,
      );
      if (_snow) wear.paint(canvas, turn, box);
    }
  }
}
