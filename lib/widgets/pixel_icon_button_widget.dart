import 'package:flutter/material.dart';

import 'pixel_button_variant.dart';
import 'pixel_click.dart';
import 'pixel_frame_painter.dart';
import 'pixel_icon.dart';
import 'pixel_icon_widget.dart';
import 'pixel_palette.dart';

/// A square pixel button holding one icon (roadmap 6.3), for the HUD and
/// the shop header in place of the round Material `IconButton`: same
/// frame and hard shadow as `PixelButtonWidget`, sinking when pressed.
class PixelIconButtonWidget extends StatefulWidget {
  const PixelIconButtonWidget({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.variant = PixelButtonVariant.neutral,
    this.size = 44,
  });

  final PixelIcon icon;
  final String tooltip;
  final VoidCallback onPressed;
  final PixelButtonVariant variant;

  /// Width of the button; its height adds the shadow.
  final double size;

  /// Depth of the shadow, in pixel units.
  static const int depth = 2;

  @override
  State<PixelIconButtonWidget> createState() => _PixelIconButtonWidgetState();
}

class _PixelIconButtonWidgetState extends State<PixelIconButtonWidget> {
  bool _pressed = false;

  void _press(bool pressed) {
    if (pressed != _pressed) setState(() => _pressed = pressed);
  }

  @override
  Widget build(BuildContext context) {
    final variant = widget.variant;
    const drop = PixelIconButtonWidget.depth * PixelPalette.unit;
    final side = widget.size;
    return Tooltip(
      message: widget.tooltip,
      child: Semantics(
        button: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => _press(true),
          onTapUp: (_) => _press(false),
          onTapCancel: () => _press(false),
          onTap: () {
            PixelClick.play();
            widget.onPressed();
          },
          child: CustomPaint(
            painter: PixelFramePainter(
              face: variant.face,
              highlight: variant.highlight,
              depth: PixelIconButtonWidget.depth,
              pressed: _pressed,
            ),
            child: SizedBox(
              width: side,
              height: side + drop,
              child: Padding(
                padding: EdgeInsets.only(
                  top: _pressed ? drop : 0,
                  bottom: _pressed ? 0 : drop,
                ),
                child: Center(child: PixelIconWidget(widget.icon, size: 32)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
