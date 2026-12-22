import 'package:flutter/material.dart';

import '../../core/l10n_ext.dart';
import '../../premium/purchase_outcome.dart';
import '../../premium/shop_cubit.dart';
import '../../premium/shop_product.dart';
import '../../widgets/pixel_icon.dart';
import '../../widgets/pixel_toast_widget.dart';

/// Buys a product of the shop and tells the player how it went.
abstract final class ShopPurchase {
  static Future<void> buy(
    BuildContext context,
    ShopCubit shop,
    ShopProduct product,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final outcome = await shop.buy(product);
    final text = switch (outcome) {
      PurchaseOutcome.purchased => l10n.shopThanks,
      PurchaseOutcome.pending => l10n.shopPending,
      PurchaseOutcome.cancelled => null,
      PurchaseOutcome.failed => l10n.shopFailed,
      PurchaseOutcome.unavailable => l10n.shopNotReady,
    };
    if (text == null) return;
    PixelToastWidget.show(
      messenger,
      text,
      icon: outcome == PurchaseOutcome.purchased ? PixelIcon.check : null,
      duration: const Duration(seconds: 4),
    );
  }
}
