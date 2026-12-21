import 'dart:ui';

/// The kinds of pixel button: their face, highlight and text colors.
/// [link] has no face: underlined text for a quiet way out.
enum PixelButtonVariant {
  primary(Color(0xFFF2C94C), Color(0xFFFFE38E), Color(0xFF3A2A00)),
  secondary(Color(0xFF4F8EDB), Color(0xFF86B4EE), Color(0xFFFFFFFF)),
  neutral(Color(0xFF3A4049), Color(0xFF555C66), Color(0xFFF4EFE2)),
  link(Color(0x00000000), Color(0x00000000), Color(0xFF2A2F36));

  const PixelButtonVariant(this.face, this.highlight, this.ink);

  final Color face;
  final Color highlight;
  final Color ink;

  /// Face, highlight and text of a button that cannot be pressed.
  static const disabledFace = Color(0xFF9EA2A8);
  static const disabledHighlight = Color(0xFFB5B8BD);
  static const disabledInk = Color(0xFFE6E6E6);
}
