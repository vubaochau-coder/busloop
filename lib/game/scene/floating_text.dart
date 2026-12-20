import 'dart:ui';

/// A word that rises and fades: "ĐẦY!", "COMBO x2", "Trạm đầy!".
final class FloatingText {
  FloatingText({
    required this.text,
    required this.position,
    required this.color,
    required this.fontSize,
    required this.startAt,
  });

  static const double seconds = 0.9;

  final String text;
  final Offset position;
  final Color color;
  final double fontSize;
  final double startAt;
}
