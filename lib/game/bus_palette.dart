import 'dart:ui';

import '../engine/model/bus_color.dart';

/// Placeholder colors for the prototype; the pixel-art palette comes in
/// stage 6 (roadmap 6.3).
extension BusPalette on BusColor {
  Color get paint => switch (this) {
    BusColor.red => const Color(0xFFE53935),
    BusColor.blue => const Color(0xFF1E88E5),
    BusColor.yellow => const Color(0xFFFDD835),
    BusColor.green => const Color(0xFF43A047),
    BusColor.purple => const Color(0xFF8E24AA),
    BusColor.orange => const Color(0xFFFB8C00),
  };
}
