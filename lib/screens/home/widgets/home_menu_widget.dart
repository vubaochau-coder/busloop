import 'package:flutter/material.dart';

import '../../../core/l10n_ext.dart';
import '../../../widgets/pixel_badge_dot_widget.dart';
import '../../../widgets/pixel_button_variant.dart';
import '../../../widgets/pixel_button_widget.dart';
import '../../../widgets/pixel_icon.dart';
import '../../../widgets/pixel_icon_widget.dart';

/// The Shop and Settings buttons under Play on the home screen; the shop
/// carries a red dot while a weekly deal is still to buy.
class HomeMenuWidget extends StatelessWidget {
  const HomeMenuWidget({
    super.key,
    required this.onShop,
    required this.onSettings,
    this.shopBadge = false,
  });

  final VoidCallback onShop;
  final VoidCallback onSettings;

  /// A weekly deal of the coin shop is open.
  final bool shopBadge;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              _button(PixelIcon.shop, l10n.shopTitle, onShop),
              if (shopBadge)
                const Positioned(
                  key: ValueKey('home-shop-badge'),
                  top: -4,
                  right: -4,
                  child: PixelBadgeDotWidget(size: 14),
                ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _button(PixelIcon.settings, l10n.settingsTitle, onSettings),
        ),
      ],
    );
  }

  Widget _button(PixelIcon icon, String label, VoidCallback onPressed) {
    return PixelButtonWidget(
      variant: PixelButtonVariant.neutral,
      icon: PixelIconWidget(icon),
      label: label,
      onPressed: onPressed,
    );
  }
}
