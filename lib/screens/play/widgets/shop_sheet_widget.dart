import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../ads/ad_service.dart';
import '../../../economy/economy_config.dart';
import '../../../premium/purchase_outcome.dart';
import '../../../premium/shop_cubit.dart';
import '../../../premium/shop_state.dart';
import '../../../core/l10n_ext.dart';

/// The shop (roadmap 10): the booster pack, the "no ads" pack and, where
/// consent rules apply, the ad privacy choices.
class ShopSheetWidget extends StatelessWidget {
  const ShopSheetWidget({
    super.key,
    required this.shop,
    required this.ads,
    required this.economy,
  });

  final ShopCubit shop;
  final AdService ads;
  final EconomyConfig economy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: BlocBuilder<ShopCubit, ShopState>(
          bloc: shop,
          builder: (context, state) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.shopTitle,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              if (!state.available) Text(l10n.shopNotAvailableHere),
              _offer(
                context,
                state,
                title: l10n.shopBoosterPack,
                detail: l10n.shopBoosterPackDetail(
                  economy.packBoosters,
                  economy.packCoins,
                ),
                price: state.boosterPackPrice,
                productId: ShopCubit.boosterPackId,
              ),
              _offer(
                context,
                state,
                title: l10n.shopRemoveAds,
                detail: l10n.shopRemoveAdsDetail,
                price: state.premium.adsRemoved ? null : state.removeAdsPrice,
                productId: ShopCubit.removeAdsId,
                owned: state.premium.adsRemoved,
              ),
              _privacy(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _offer(
    BuildContext context,
    ShopState state, {
    required String title,
    required String detail,
    required String? price,
    required String productId,
    bool owned = false,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      subtitle: Text(detail),
      trailing: owned
          ? Text(context.l10n.shopOwned)
          : FilledButton(
              onPressed: price == null || state.busy
                  ? null
                  : () => _buy(context, productId),
              child: Text(price ?? '…'),
            ),
    );
  }

  Widget _privacy() {
    return ValueListenableBuilder(
      valueListenable: ads.privacyOptionsRequired,
      builder: (context, required, _) => required
          ? TextButton(
              onPressed: ads.showPrivacyOptions,
              child: Text(context.l10n.shopAdPrivacy),
            )
          : const SizedBox.shrink(),
    );
  }

  Future<void> _buy(BuildContext context, String productId) async {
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
