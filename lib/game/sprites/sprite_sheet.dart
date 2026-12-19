import 'dart:ui';

import '../../engine/model/bus_color.dart';
import '../bus_palette.dart';
import 'bus_pixels.dart';
import 'digit_pixels.dart';
import 'passenger_pixels.dart';
import 'pixel_baker.dart';
import 'sprite_colors.dart';

/// Every sprite of the arena, baked once from the pixel maps. Drawn with
/// [paintFor], which keeps the pixels sharp at any zoom.
final class SpriteSheet {
  SpriteSheet._({
    required this.passengers,
    required this.buses,
    required this.squashedBuses,
    required this.digits,
  });

  /// The sheet, baked on first use.
  static SpriteSheet get instance => _instance ??= _bake();
  static SpriteSheet? _instance;

  final Map<BusColor, Image> passengers;
  final Map<BusColor, Image> buses;

  /// The squash frame of each bus, right after a passenger boards.
  final Map<BusColor, Image> squashedBuses;

  /// White digits 0–9, 3×5 pixels each.
  final List<Image> digits;

  /// A paint for drawing sprites at [opacity], without smoothing.
  static Paint paintFor([double opacity = 1]) => Paint()
    ..filterQuality = FilterQuality.none
    ..isAntiAlias = false
    ..color = Color.from(alpha: opacity, red: 0, green: 0, blue: 0);

  static SpriteSheet _bake() => SpriteSheet._(
    passengers: {
      for (final color in BusColor.values)
        color: bakePixels(passengerPixels(color), _colors(color)),
    },
    buses: {
      for (final color in BusColor.values)
        color: bakePixels(busPixels(color), _colors(color)),
    },
    squashedBuses: {
      for (final color in BusColor.values)
        color: bakePixels(busSquashPixels(color), _colors(color)),
    },
    digits: [
      for (final digit in digitPixels)
        bakePixels(digit, const {'w': spriteWhite}),
    ],
  );

  static Map<String, Color> _colors(BusColor color) => {
    'k': spriteOutline,
    'h': spriteHair,
    's': spriteSkin,
    'c': color.fill,
    'd': color.dark,
    'w': spriteWhite,
    'g': spriteGlass,
    'y': spriteHeadlight,
  };
}
