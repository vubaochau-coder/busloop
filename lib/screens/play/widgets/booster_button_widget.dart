import 'package:flutter/material.dart';

import '../../../widgets/pixel_button_variant.dart';
import '../../../widgets/pixel_frame_painter.dart';
import '../../../widgets/pixel_icon.dart';
import '../../../widgets/pixel_icon_widget.dart';
import '../../../widgets/pixel_palette.dart';
import 'booster_help_badge_widget.dart';

/// One booster of the bar (roadmap 5), a pixel button like the others:
/// paper face with its [icon] and [label], then [badge] (count, price or
/// the level that unlocks it) at the end. Grey and not pressable while
/// locked ([onPressed] null), gold while [active] (Crane waiting for a
/// bus, a tap cancels). The "!" on its corner runs [onHelp].
class BoosterButtonWidget extends StatefulWidget {
  const BoosterButtonWidget({
    super.key,
    required this.icon,
    required this.label,
    required this.badge,
    required this.onPressed,
    required this.onHelp,
    this.active = false,
  });

  final PixelIcon icon;
  final String label;
  final Widget badge;
  final VoidCallback? onPressed;
  final VoidCallback onHelp;
  final bool active;

  /// Height of the button, its hard shadow included.
  static const double height = 58;

  static const _face = PixelPalette.paper;
  static const _faceLight = Color(0xFFFFFFFF);

  @override
  State<BoosterButtonWidget> createState() => _BoosterButtonWidgetState();
}

class _BoosterButtonWidgetState extends State<BoosterButtonWidget> {
  bool _pressed = false;

  bool get _enabled => widget.onPressed != null;

  void _press(bool pressed) {
    if (_enabled && pressed != _pressed) setState(() => _pressed = pressed);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Semantics(
          button: true,
          enabled: _enabled,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (_) => _press(true),
            onTapUp: (_) => _press(false),
            onTapCancel: () => _press(false),
            onTap: widget.onPressed,
            child: _box(),
          ),
        ),
        Positioned(
          top: -14,
          right: -10,
          child: BoosterHelpBadgeWidget(onTap: widget.onHelp),
        ),
      ],
    );
  }

  Widget _box() {
    const drop = 2 * PixelPalette.unit;
    final gold = PixelButtonVariant.primary;
    final (face, light) = !_enabled
        ? (
            PixelButtonVariant.disabledFace,
            PixelButtonVariant.disabledHighlight,
          )
        : widget.active
        ? (gold.face, gold.highlight)
        : (BoosterButtonWidget._face, BoosterButtonWidget._faceLight);
    return CustomPaint(
      painter: PixelFramePainter(
        face: face,
        highlight: light,
        depth: 2,
        pressed: _pressed,
      ),
      child: SizedBox(
        height: BoosterButtonWidget.height,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            10,
            _pressed ? drop : 0,
            10,
            _pressed ? 0 : drop,
          ),
          child: _content(),
        ),
      ),
    );
  }

  Widget _content() {
    final ink = !_enabled
        ? PixelButtonVariant.disabledInk
        : widget.active
        ? PixelButtonVariant.primary.ink
        : PixelPalette.paperInk;
    return Row(
      children: [
        PixelIconWidget(_enabled ? widget.icon : PixelIcon.lock, size: 32),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            widget.label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: ink,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 4),
        widget.badge,
      ],
    );
  }
}
