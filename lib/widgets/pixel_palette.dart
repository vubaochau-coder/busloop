import 'dart:ui';

/// Colors shared by the pixel buttons and sheets (roadmap 6.3).
abstract final class PixelPalette {
  /// Outline of every button and sheet.
  static const outline = Color(0xFF1E2128);

  /// The hard shadow under a button.
  static const shadow = Color(0xFF14171C);

  /// Face of a sheet and its text.
  static const paper = Color(0xFFF4EFE2);
  static const paperInk = Color(0xFF2A2F36);

  /// Muted text on a sheet.
  static const paperMuted = Color(0xFF6B6F76);

  /// Size of one pixel of the frames, in logical pixels.
  static const double unit = 3;
}
