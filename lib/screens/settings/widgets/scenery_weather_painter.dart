import 'package:flutter/rendering.dart';

import '../../../game/ambience/ambience.dart';
import '../../../game/painters/ambience_painter.dart';

/// Extra rain or snow over a scenery still: the scene drawn that small
/// has too few drops and flakes to tell the weather at a glance.
class SceneryWeatherPainter extends CustomPainter {
  const SceneryWeatherPainter(this.ambience);

  final Ambience ambience;

  /// Small pixels give more, closer drops and flakes.
  static const _pixel = 0.6;

  @override
  void paint(Canvas canvas, Size size) => AmbiencePainter(
    ambience,
    pixel: _pixel,
  ).paintWeather(canvas, Offset.zero & size, 2);

  @override
  bool shouldRepaint(SceneryWeatherPainter oldDelegate) =>
      oldDelegate.ambience != ambience;
}
