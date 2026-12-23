import 'dart:ui';

import '../../../engine/model/bus_color.dart';
import '../../../game/bus_palette.dart';
import '../../../game/sprites/pixel_baker.dart';
import '../../../game/sprites/sprite_colors.dart';
import 'bus_side_pixels.dart';

/// The home screen's buses seen from the side ([busSidePixels]), baked once
/// per color, length and light: at night the windows glow warm.
abstract final class HomeBusSprites {
  static final _baked = <(BusColor, int, bool), Image>{};

  static const _tire = Color(0xFF2A2D34);
  static const _hub = Color(0xFF9AA0A8);
  static const _litGlass = Color(0xFFFFD27A);
  static const _litShine = Color(0xFFFFF0C4);

  /// The sprite of a [color] bus [length] tiles long, front to the right,
  /// windows lit when [lit].
  static Image of(BusColor color, int length, {bool lit = false}) =>
      _baked[(color, length, lit)] ??= bakePixels(
        busSidePixels(length),
        _colors(color, lit),
      );

  static Map<String, Color> _colors(BusColor color, bool lit) => {
    'k': spriteOutline,
    'c': color.fill,
    'd': color.dark,
    'l': Color.lerp(color.fill, spriteWhite, 0.35)!,
    'g': lit ? _litGlass : spriteGlass,
    'w': lit ? _litShine : spriteGlassShine,
    'y': spriteHeadlight,
    'r': spriteTailLight,
    'b': _tire,
    'm': _hub,
    'h': spriteHair,
    's': spriteSkin,
  };
}
