import 'package:flutter/material.dart';

import 'pixel_click.dart';
import 'pixel_toggle_painter.dart';

/// The on / off switch of the app (roadmap 6.3), drawn in pixels: a
/// square knob that slides to the green side with a tick when [value] is
/// on, and sinks while pressed.
class PixelToggleWidget extends StatefulWidget {
  const PixelToggleWidget({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  State<PixelToggleWidget> createState() => _PixelToggleWidgetState();
}

class _PixelToggleWidgetState extends State<PixelToggleWidget> {
  bool _pressed = false;

  void _toggle() {
    PixelClick.play();
    widget.onChanged(!widget.value);
  }

  void _press(bool pressed) {
    if (pressed != _pressed) setState(() => _pressed = pressed);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: widget.value,
      onTap: () => widget.onChanged(!widget.value),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _press(true),
        onTapUp: (_) => _press(false),
        onTapCancel: () => _press(false),
        onTap: _toggle,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: CustomPaint(
            size: PixelTogglePainter.size,
            painter: PixelTogglePainter(on: widget.value, pressed: _pressed),
          ),
        ),
      ),
    );
  }
}
