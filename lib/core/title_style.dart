import 'package:flutter/widgets.dart';

/// The two sizes of big titles (roadmap 6.2), in the app font (Nunito).
abstract final class TitleStyle {
  /// The title in the top bar of a screen (shop, challenge, cups).
  static TextStyle screen({Color? color}) => _of(22, color);

  /// The title of a sheet sliding up from the bottom.
  static TextStyle sheet({Color? color}) => _of(28, color);

  static TextStyle _of(double size, Color? color) => TextStyle(
    fontSize: size,
    fontWeight: FontWeight.w800,
    color: color,
    height: 1.2,
  );
}
