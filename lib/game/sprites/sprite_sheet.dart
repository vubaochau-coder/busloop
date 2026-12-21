import 'dart:ui';

import '../../engine/model/bus_color.dart';
import '../bus_palette.dart';
import 'bus_pixels.dart';
import 'passenger_pixels.dart';
import 'pixel_baker.dart';
import 'sprite_colors.dart';

/// Every sprite of the scene, baked once from the pixel maps. Drawn with
/// [paintFor], which keeps the pixels sharp at any zoom.
final class SpriteSheet {
  SpriteSheet._({
    required this.passengers,
    required this.buses,
    required this.lotBuses,
  });

  /// The sheet, baked on first use.
  static SpriteSheet get instance => _instance ??= _bake();
  static SpriteSheet? _instance;

  final Map<BusColor, Image> passengers;

  /// Bus bodies by color, then length (2 or 3).
  final Map<BusColor, Map<int, Image>> buses;

  /// The same with the arrow on the roof, for buses still in the lot.
  final Map<BusColor, Map<int, Image>> lotBuses;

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
        color: {
          for (final length in const [2, 3])
            length: bakePixels(busPixels(length), _colors(color)),
        },
    },
    lotBuses: {
      for (final color in BusColor.values)
        color: {
          for (final length in const [2, 3])
            length: bakePixels(busPixels(length, arrow: true), _colors(color)),
        },
    },
  );

  static Map<String, Color> _colors(BusColor color) => {
    'k': spriteOutline,
    'h': spriteHair,
    's': spriteSkin,
    'c': color.fill,
    'd': color.dark,
    'w': spriteGlassShine,
    'a': spriteWhite,
    'g': spriteGlass,
    'y': spriteHeadlight,
    'r': spriteTailLight,
  };
}
