import 'dart:ui';

import '../../../engine/model/bus_color.dart';
import '../../../game/bus_palette.dart';
import '../../../game/sprites/pixel_baker.dart';
import '../../../game/sprites/sprite_colors.dart';
import 'bus_side_pixels.dart';

/// The home screen's buses seen from the side ([busSidePixels]), baked once
/// per color, length and light: at night the windows glow warm. Their
/// wheels ([busSideWheelPixels]) are baked apart, one picture per turn.
abstract final class HomeBusSprites {
  static final _baked = <(BusColor, int, bool), Image>{};
  static final _wheels = <int, Image>{};

  static const _tire = Color(0xFF2A2D34);
  static const _hub = Color(0xFF9AA0A8);
  static const _litGlass = Color(0xFFFFD27A);
  static const _litShine = Color(0xFFFFF0C4);
  static const _litShade = Color(0xFFE0A850);
  static const _glassShade = Color(0xFF16181E);
  static const _black = Color(0xFF000000);

  /// The sprite of a [color] bus [length] tiles long, front to the right,
  /// windows lit when [lit].
  static Image of(BusColor color, int length, {bool lit = false}) =>
      _baked[(color, length, lit)] ??= bakePixels(
        busSidePixels(length),
        _colors(color, lit),
      );

  /// A wheel, its spokes at [turn] (0 or 1).
  static Image wheel(int turn) => _wheels[turn] ??= bakePixels(
    busSideWheelPixels(turn),
    const {'k': spriteOutline, 'b': _tire, 'm': _hub},
  );

  static Map<String, Color> _colors(BusColor color, bool lit) => {
    'k': spriteOutline,
    'c': color.fill,
    'd': color.dark,
    't': Color.lerp(color.fill, spriteWhite, 0.55)!,
    'l': Color.lerp(color.fill, spriteWhite, 0.35)!,
    'D': Color.lerp(color.dark, _black, 0.35)!,
    'G': lit ? _litShade : _glassShade,
    'g': lit ? _litGlass : spriteGlass,
    'w': lit ? _litShine : spriteGlassShine,
    'y': spriteHeadlight,
    'r': spriteTailLight,
    'm': _hub,
    'h': spriteHair,
    's': spriteSkin,
  };
}
