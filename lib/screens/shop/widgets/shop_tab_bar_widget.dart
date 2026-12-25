import 'package:flutter/material.dart';

import '../../../core/l10n_ext.dart';
import '../../../economy/bus_skin.dart';
import '../../../economy/passenger_skin.dart';
import '../../../engine/model/bus_color.dart';
import '../../../widgets/pixel_badge_dot_widget.dart';
import '../../../widgets/pixel_button_variant.dart';
import '../../../widgets/pixel_click.dart';
import '../../../widgets/pixel_frame_painter.dart';
import '../../../widgets/pixel_icon.dart';
import '../../../widgets/pixel_icon_widget.dart';
import '../../../widgets/pixel_palette.dart';
import '../shop_tab.dart';
import 'passenger_skin_preview_painter.dart';
import 'skin_preview_painter.dart';

/// The tabs at the bottom of the shop (roadmap 10): an icon over a name,
/// the [selected] one on a gold box; a red dot on the deals while the
/// weekly pack can be bought ([weeklyOpen]).
class ShopTabBarWidget extends StatelessWidget {
  const ShopTabBarWidget({
    super.key,
    required this.selected,
    required this.weeklyOpen,
    required this.onSelect,
  });

  final ShopTab selected;
  final bool weeklyOpen;
  final ValueChanged<ShopTab> onSelect;

  static const double height = 76;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: PixelPalette.outline,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: height,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final tab in ShopTab.values)
                  Expanded(child: _tab(context, tab)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tab(BuildContext context, ShopTab tab) {
    const gold = PixelButtonVariant.primary;
    final on = tab == selected;
    return Semantics(
      button: true,
      selected: on,
      child: GestureDetector(
        key: ValueKey('shop-tab-${tab.name}'),
        behavior: HitTestBehavior.opaque,
        onTap: () {
          PixelClick.play();
          onSelect(tab);
        },
        child: CustomPaint(
          painter: on
              ? PixelFramePainter(face: gold.face, highlight: gold.highlight)
              : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _badged(tab),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    tab.titleIn(context.l10n),
                    maxLines: 1,
                    style: TextStyle(
                      color: on ? gold.ink : PixelPalette.paper,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _badged(ShopTab tab) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        SizedBox.square(dimension: 32, child: _icon(tab)),
        if (tab == ShopTab.deals && weeklyOpen)
          const Positioned(
            top: -2,
            right: -10,
            child: PixelBadgeDotWidget(key: ValueKey('shop-deals-badge')),
          ),
      ],
    );
  }

  Widget _icon(ShopTab tab) => switch (tab) {
    ShopTab.deals => const PixelIconWidget(PixelIcon.gift, size: 32),
    ShopTab.boosters => const PixelIconWidget(PixelIcon.crane, size: 32),
    ShopTab.buses => const CustomPaint(
      painter: SkinPreviewPainter(
        BusSkin.city,
        color: BusColor.red,
        length: 2,
        sideways: true,
      ),
    ),
    ShopTab.passengers => const CustomPaint(
      painter: PassengerSkinPreviewPainter(PassengerSkin.classic),
    ),
  };
}
