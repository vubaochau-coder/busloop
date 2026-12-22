import 'package:flutter/material.dart';

import 'pixel_click.dart';
import 'pixel_fill_painter.dart';

/// A row that can be tapped (roadmap 6.3), in place of the rounded
/// Material ripple: while pressed a square-cornered pixel box of
/// [pressedColor] lights up behind [child]; [color], when given, stays
/// behind it otherwise, such as the picked language.
class PixelPressableWidget extends StatefulWidget {
  const PixelPressableWidget({
    super.key,
    required this.onTap,
    required this.child,
    this.color,
    this.pressedColor = defaultPressedColor,
  });

  final VoidCallback onTap;
  final Widget child;
  final Color? color;
  final Color pressedColor;

  /// The beige of a pressed row on the paper sheets.
  static const defaultPressedColor = Color(0xFFE9E1CC);

  /// The pale gold of a picked row.
  static const pickedColor = Color(0xFFFFE9A8);

  @override
  State<PixelPressableWidget> createState() => _PixelPressableWidgetState();
}

class _PixelPressableWidgetState extends State<PixelPressableWidget> {
  bool _pressed = false;

  void _press(bool pressed) {
    if (pressed != _pressed) setState(() => _pressed = pressed);
  }

  @override
  Widget build(BuildContext context) {
    final color = _pressed ? widget.pressedColor : widget.color;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _press(true),
        onTapUp: (_) => _press(false),
        onTapCancel: () => _press(false),
        onTap: () {
          PixelClick.play();
          widget.onTap();
        },
        child: CustomPaint(
          painter: color == null ? null : PixelFillPainter(color),
          child: widget.child,
        ),
      ),
    );
  }
}
