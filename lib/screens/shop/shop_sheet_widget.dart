import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../ads/ad_service.dart';
import '../../../economy/economy_config.dart';
import '../../../premium/purchase_outcome.dart';
import '../../../premium/shop_cubit.dart';
import '../../../premium/shop_state.dart';
import '../../../core/l10n_ext.dart';
import '../../../widgets/pixel_button_variant.dart';
import '../../../widgets/pixel_button_widget.dart';
import '../../../widgets/pixel_palette.dart';
import '../../../widgets/pixel_sheet_widget.dart';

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
    return BlocBuilder<ShopCubit, ShopState>(
      bloc: shop,
      builder: (context, state) => PixelSheetWidget(
        title: l10n.shopTitle,
        children: [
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
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  textAlign: TextAlign.start,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  detail,
                  textAlign: TextAlign.start,
                  style: const TextStyle(color: PixelPalette.paperMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          owned
              ? Text(context.l10n.shopOwned)
              : PixelButtonWidget(
                  label: price ?? '…',
                  height: 44,
                  fontSize: 15,
                  onPressed: price == null || state.busy
                      ? null
                      : () => _buy(context, productId),
                ),
        ],
      ),
    );
  }

  Widget _privacy() {
    return ValueListenableBuilder(
      valueListenable: ads.privacyOptionsRequired,
      builder: (context, required, _) => required
          ? PixelButtonWidget(
              label: context.l10n.shopAdPrivacy,
              variant: PixelButtonVariant.link,
              onPressed: ads.showPrivacyOptions,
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
