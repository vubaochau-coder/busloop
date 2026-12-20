import 'dart:ui';

import '../engine/model/bus_color.dart';

/// The six colors of the pixel art (roadmap 6.3), lightness tuned so every
/// pair stays apart under protan, deutan and tritan simulation: color alone
/// tells buses and passengers apart. [fill] for shirts and bus bodies,
/// [dark] for their shaded parts.
extension BusPalette on BusColor {
  Color get fill => switch (this) {
    BusColor.red => const Color(0xFFE33C32),
    BusColor.blue => const Color(0xFF548EE7),
    BusColor.yellow => const Color(0xFFF6C531),
    BusColor.green => const Color(0xFF3BAA50),
    BusColor.purple => const Color(0xFF8630CB),
    BusColor.orange => const Color(0xFFE0760D),
  };

  Color get dark => switch (this) {
    BusColor.red => const Color(0xFFA02822),
    BusColor.blue => const Color(0xFF2758B0),
    BusColor.yellow => const Color(0xFFB88A12),
    BusColor.green => const Color(0xFF22702F),
    BusColor.purple => const Color(0xFF532383),
    BusColor.orange => const Color(0xFF984C0C),
  };
}
