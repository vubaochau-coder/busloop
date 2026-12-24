import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/l10n_ext.dart';
import '../../premium/shop_cubit.dart';
import '../../premium/shop_offer_status.dart';
import '../../premium/shop_product.dart';
import '../../premium/shop_state.dart';
import '../../widgets/pixel_button_variant.dart';
import '../../widgets/pixel_button_widget.dart';
import '../../widgets/pixel_palette.dart';
import '../../widgets/pixel_sheet_widget.dart';
import 'shop_purchase.dart';

/// The Premium offer, opened by tapping the VIP bay (roadmap 4.10, 10):
/// what the pack does, a link that lists its benefits, and the buy button.
class PremiumSheetWidget extends StatefulWidget {
  const PremiumSheetWidget({
    super.key,
    required this.shop,
    required this.coins,
  });

  final ShopCubit shop;

  /// Slides the sheet up over [context].
  static void show(BuildContext context, ShopCubit shop, int coins) =>
      PixelSheetWidget.show<void>(
        context,
        (_) => PremiumSheetWidget(shop: shop, coins: coins),
      );

  /// Coins given at once with Premium.
  final int coins;

  @override
  State<PremiumSheetWidget> createState() => _PremiumSheetWidgetState();
}

class _PremiumSheetWidgetState extends State<PremiumSheetWidget> {
  bool _benefits = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<ShopCubit, ShopState>(
      bloc: widget.shop,
      builder: (context, state) => PixelSheetWidget(
        title: l10n.premiumTitle,
        titleColor: const Color(0xFFB7791F),
        leading: const Icon(
          Icons.workspace_premium,
          color: Color(0xFFE0A72E),
          size: 40,
        ),
        children: [
          Text(l10n.shopRemoveAdsDetail),
          const SizedBox(height: 2),
          Text(
            l10n.premiumBody,
            style: const TextStyle(color: PixelPalette.paperMuted),
          ),
          PixelButtonWidget(
            key: const ValueKey('premium-benefits'),
            label: l10n.premiumBenefitsLink,
            variant: PixelButtonVariant.link,
            onPressed: () => setState(() => _benefits = !_benefits),
          ),
          if (_benefits) ..._benefitList(context),
          const SizedBox(height: 8),
          _buy(context, state),
        ],
      ),
    );
  }

  List<Widget> _benefitList(BuildContext context) {
    final l10n = context.l10n;
    return [
      for (final benefit in [
        l10n.premiumBenefitVip,
        l10n.premiumBenefitNoAds,
        l10n.premiumBenefitRewarded,
        l10n.premiumBenefitCoins(widget.coins),
      ])
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Text('• $benefit', textAlign: TextAlign.start),
        ),
    ];
  }

  Widget _buy(BuildContext context, ShopState state) {
    final l10n = context.l10n;
    if (state.premium.adsRemoved) {
      return Text(
        l10n.shopOwned,
        style: const TextStyle(fontWeight: FontWeight.w800),
      );
    }
    if (!state.available) return Text(l10n.shopNotAvailableHere);
    const product = ShopProduct.premium;
    final status = state.statusOf(product);
    return PixelButtonWidget(
      key: const ValueKey('premium-buy'),
      label: switch (status) {
        ShopOfferStatus.notOnSale => l10n.shopComingSoon,
        _ => state.priceOf(product) ?? '…',
      },
      onPressed: status == ShopOfferStatus.forSale
          ? () => ShopPurchase.buy(context, widget.shop, product)
          : null,
    );
  }
}
