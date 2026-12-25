import 'package:flutter/painting.dart';

import 'pixel_palette.dart';

/// Colors of the icon letters: `k` outline, `w` white, `y`/`Y`/`l` gold
/// and its shade and shine, `r`/`R` red, `b`/`B` blue, `g`/`G` green, `s`/`a`/`A`
/// light, mid and dark grey, `c` wall, `n`/`N` wood, `v` window glass,
/// `o`/`O`/`p` bronze and its shade and shine; the tiles of the settings
/// icons, each with its shine and shade: `m`/`h`/`M` purple, `t`/`i`/`T`
/// red, `u`/`q`/`U` blue, `e`/`j`/`E` teal, `f`/`z`/`F` green, `d`/`x`/`D`
/// gray. The game colors match
/// `bus_palette.dart`.
const pixelIconColors = <String, Color>{
  'k': PixelPalette.outline,
  'w': Color(0xFFFFFFFF),
  'y': Color(0xFFF6C531),
  'Y': Color(0xFFB88A12),
  'l': Color(0xFFFFF3B0),
  'r': Color(0xFFE33C32),
  'R': Color(0xFFA02822),
  'b': Color(0xFF548EE7),
  'B': Color(0xFF2758B0),
  'g': Color(0xFF3BAA50),
  'G': Color(0xFF2A7F3B),
  's': Color(0xFFD7DBE0),
  'a': Color(0xFF9AA0A8),
  'A': Color(0xFF5C6370),
  'c': PixelPalette.paper,
  'n': Color(0xFF8A5A32),
  'N': Color(0xFF5A3A22),
  'v': Color(0xFFCFE8F5),
  'o': Color(0xFFD08A45),
  'O': Color(0xFF8C5523),
  'p': Color(0xFFF2C08A),
  'm': Color(0xFF8E4FD0),
  'h': Color(0xFFB07CE6),
  'M': Color(0xFF6A36A3),
  't': Color(0xFFE0563F),
  'i': Color(0xFFF08570),
  'T': Color(0xFFAE3A28),
  'u': Color(0xFF3F7FDD),
  'q': Color(0xFF72A5EE),
  'U': Color(0xFF2A5CAB),
  'e': Color(0xFF2C9FB0),
  'j': Color(0xFF5CC3D1),
  'E': Color(0xFF1D7382),
  'f': Color(0xFF3BA355),
  'z': Color(0xFF6CC782),
  'F': Color(0xFF27763B),
  'd': Color(0xFF9AA0A8),
  'x': Color(0xFFBCC1C8),
  'D': Color(0xFF727880),
};
