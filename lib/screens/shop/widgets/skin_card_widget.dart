import 'package:flutter/material.dart';

import '../../../core/l10n_ext.dart';
import '../../../widgets/pixel_click.dart';
import '../../../widgets/pixel_frame_painter.dart';
import '../../../widgets/pixel_icon.dart';
import '../../../widgets/pixel_icon_widget.dart';
import '../../../widgets/pixel_palette.dart';

/// One skin of a skin tab (roadmap 10): the skin ([preview]), its name,
/// then "In use", "Owned" or its price. Tapping it tries the skin on the
/// stage; the card of the skin on the stage is gold.
class SkinCardWidget extends StatelessWidget {
  const SkinCardWidget({
    super.key,
    required this.preview,
    required this.title,
    required this.price,
    required this.owned,
    required this.worn,
    required this.picked,
    required this.onPick,
  });

  final CustomPainter preview;
  final String title;
  final int price;
  final bool owned;
  final bool worn;

  /// Whether this skin is the one on the stage.
  final bool picked;
  final VoidCallback onPick;

  static const double height = 156;
  static const _gold = Color(0xFFFFE9A8);
  static const _ring = Color(0xFFF2A900);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: picked,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          PixelClick.play();
          onPick();
        },
        child: CustomPaint(
          painter: PixelFramePainter(
            face: picked ? _gold : PixelPalette.paper,
            highlight: picked ? _ring : const Color(0xFFFFFFFF),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 10, 8, 9),
            child: Column(
              children: [
                Expanded(
                  child: SizedBox(
                    width: double.infinity,
                    child: CustomPaint(painter: preview),
                  ),
                ),
                const SizedBox(height: 6),
                _line(title, 14, PixelPalette.paperInk),
                const SizedBox(height: 3),
                SizedBox(height: 20, child: _state(context)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _line(String text, double size, Color color) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        text,
        maxLines: 1,
        style: TextStyle(
          color: color,
          fontSize: size,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _state(BuildContext context) {
    final l10n = context.l10n;
    final icon = worn ? PixelIcon.check : (owned ? null : PixelIcon.coin);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          PixelIconWidget(icon, size: 16),
          const SizedBox(width: 4),
        ],
        Flexible(
          child: owned
              ? _line(
                  worn ? l10n.shopSkinWorn : l10n.shopSkinOwned,
                  12,
                  PixelPalette.paperMuted,
                )
              : _line('$price', 14, PixelPalette.paperInk),
        ),
      ],
    );
  }
}
