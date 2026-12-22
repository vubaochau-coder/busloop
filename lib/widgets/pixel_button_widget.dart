import 'package:flutter/material.dart';

import 'pixel_button_variant.dart';
import 'pixel_click.dart';
import 'pixel_frame_painter.dart';
import 'pixel_palette.dart';

/// The one button of the app (roadmap 6.3): a chunky pixel box with a
/// hard shadow that sinks when pressed, or an underlined [link].
/// [onPressed] null greys it out.
class PixelButtonWidget extends StatefulWidget {
  const PixelButtonWidget({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = PixelButtonVariant.primary,
    this.icon,
    this.trailing,
    this.height = 52,
    this.fontSize = 17,
  });

  final String label;
  final VoidCallback? onPressed;
  final PixelButtonVariant variant;

  /// Shown before the label: an `Icon` or a `PixelIconWidget`.
  final Widget? icon;

  /// Shown after the label, such as a price in coins.
  final Widget? trailing;
  final double height;
  final double fontSize;

  /// Depth of the shadow, in pixel units.
  static const int depth = 2;

  @override
  State<PixelButtonWidget> createState() => _PixelButtonWidgetState();
}

class _PixelButtonWidgetState extends State<PixelButtonWidget> {
  bool _pressed = false;

  bool get _enabled => widget.onPressed != null;

  void _press(bool pressed) {
    if (_enabled && pressed != _pressed) setState(() => _pressed = pressed);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: _enabled,
      child: MouseRegion(
        cursor: _enabled ? SystemMouseCursors.click : MouseCursor.defer,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => _press(true),
          onTapUp: (_) => _press(false),
          onTapCancel: () => _press(false),
          onTap: _enabled
              ? () {
                  PixelClick.play();
                  widget.onPressed!();
                }
              : null,
          child: widget.variant == PixelButtonVariant.link ? _link() : _box(),
        ),
      ),
    );
  }

  Widget _link() {
    final color = _enabled
        ? widget.variant.ink
        : PixelPalette.paperMuted.withValues(alpha: 0.5);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            widget.label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: color.withValues(alpha: _pressed ? 0.6 : 1),
              fontSize: widget.fontSize - 1,
              fontWeight: FontWeight.w700,
              decoration: TextDecoration.underline,
              decorationColor: color,
              decorationThickness: 2,
            ),
          ),
        ),
      ),
    );
  }

  Widget _box() {
    final variant = widget.variant;
    final ink = _enabled ? variant.ink : PixelButtonVariant.disabledInk;
    const drop = PixelButtonWidget.depth * PixelPalette.unit;
    return CustomPaint(
      painter: PixelFramePainter(
        face: _enabled ? variant.face : PixelButtonVariant.disabledFace,
        highlight: _enabled
            ? variant.highlight
            : PixelButtonVariant.disabledHighlight,
        depth: PixelButtonWidget.depth,
        pressed: _pressed,
      ),
      child: SizedBox(
        height: widget.height,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            12,
            _pressed ? drop : 0,
            12,
            _pressed ? 0 : drop,
          ),
          child: Center(child: _content(ink)),
        ),
      ),
    );
  }

  Widget _content(Color ink) {
    final icon = widget.icon;
    final trailing = widget.trailing;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: DefaultTextStyle.merge(
        style: TextStyle(
          color: ink,
          fontSize: widget.fontSize,
          fontWeight: FontWeight.w800,
        ),
        child: IconTheme.merge(
          data: IconThemeData(color: ink, size: widget.fontSize + 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[icon, const SizedBox(width: 6)],
              Text(widget.label),
              if (trailing != null) ...[const SizedBox(width: 8), trailing],
            ],
          ),
        ),
      ),
    );
  }
}
