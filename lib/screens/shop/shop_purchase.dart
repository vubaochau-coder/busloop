import 'package:flutter/material.dart';

import '../../core/l10n_ext.dart';
import '../../premium/purchase_outcome.dart';
import '../../premium/shop_cubit.dart';

/// Buys a product of the shop and tells the player how it went.
abstract final class ShopPurchase {
  static Future<void> buy(
    BuildContext context,
    ShopCubit shop,
    String productId,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final outcome = await shop.buy(productId);
    final text = switch (outcome) {
      PurchaseOutcome.purchased => l10n.shopThanks,
      PurchaseOutcome.pending => l10n.shopPending,
      PurchaseOutcome.cancelled => null,
      PurchaseOutcome.failed => l10n.shopFailed,
      PurchaseOutcome.unavailable => l10n.shopNotReady,
    };
    if (text != null) messenger.showSnackBar(SnackBar(content: Text(text)));
  }
}
