import 'dart:ui';

import '../../engine/model/bus_color.dart';
import '../bus_palette.dart';
import 'bus_pixels.dart';
import 'passenger_pixels.dart';
import 'pixel_baker.dart';
import 'sprite_colors.dart';
import 'symbol_pixels.dart';

/// Every sprite of the scene, baked once from the pixel maps. Drawn with
/// [paintFor], which keeps the pixels sharp at any zoom.
final class SpriteSheet {
  SpriteSheet._({
    required this.passengers,
    required this.buses,
    required this.symbols,
  });

  /// The sheet, baked on first use.
  static SpriteSheet get instance => _instance ??= _bake();
  static SpriteSheet? _instance;

  final Map<BusColor, Image> passengers;

  /// Bus bodies by color, then length (2 or 3).
  final Map<BusColor, Map<int, Image>> buses;

  /// The white 5 × 5 symbols, with a one-pixel shadow (6 × 6).
  final Map<BusColor, Image> symbols;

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
    symbols: {
      for (final color in BusColor.values)
        color: bakePixels(_shadowed(symbolPixels[color]!), _colors(color)),
    },
  );

  /// [symbol] in white over its dark shadow, one pixel down and right.
  static List<String> _shadowed(List<String> symbol) => [
    for (var y = 0; y < 6; y++)
      [
        for (var x = 0; x < 6; x++)
          if (y < 5 && x < 5 && symbol[y][x] == 'w')
            'w'
          else if (y > 0 && x > 0 && symbol[y - 1][x - 1] == 'w')
            'd'
          else
            '.',
      ].join(),
  ];

  static Map<String, Color> _colors(BusColor color) => {
    'k': spriteOutline,
    'h': spriteHair,
    's': spriteSkin,
    'c': color.fill,
    'd': color.dark,
    'w': spriteWhite,
    'g': spriteGlass,
    'y': spriteHeadlight,
    'r': spriteTailLight,
  };
}
