import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app_services.dart';
import '../../core/l10n_ext.dart';
import '../../engine/commands/booster_kind.dart';
import '../../premium/shop_cubit.dart';
import '../../premium/shop_offer_status.dart';
import '../../premium/shop_product.dart';
import '../../premium/shop_state.dart';
import '../../widgets/pixel_icon.dart';
import '../../widgets/pixel_icon_widget.dart';
import '../../widgets/pixel_palette.dart';
import '../play/booster_labels.dart';
import 'shop_product_labels.dart';
import 'coin_shop_section_widget.dart';
import 'shop_purchase.dart';
import 'widgets/shop_offer_widget.dart';
import 'widgets/shop_perk_widget.dart';

/// The deals tab of the shop (roadmap 10): one card per [ShopProduct] of
/// the Play Store, Premium first, then the weekly pack for coins.
class ShopDealsTabWidget extends StatelessWidget {
  const ShopDealsTabWidget({
    super.key,
    required this.services,
    required this.onWeekly,
    this.clock,
  });

  final AppServices services;

  /// Told whether the weekly pack can be bought.
  final ValueChanged<bool> onWeekly;

  /// The phone's clock; tests set their own.
  final DateTime Function()? clock;

  @override
  Widget build(BuildContext context) {
    final shop = services.shop;
    if (shop == null) return _offers(context, const ShopState());
    return BlocBuilder<ShopCubit, ShopState>(bloc: shop, builder: _offers);
  }

  Widget _offers(BuildContext context, ShopState state) {
    final statuses = [for (final p in ShopProduct.values) state.statusOf(p)];
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        if (statuses.contains(ShopOfferStatus.unavailable))
          _note(context.l10n.shopNotAvailableHere)
        else if (statuses.contains(ShopOfferStatus.notOnSale))
          _note(context.l10n.shopComingSoonNote),
        for (final product in ShopProduct.values) ...[
          _offer(context, state, product),
          const SizedBox(height: 16),
        ],
        CoinShopSectionWidget(
          services: services,
          items: CoinShopSectionWidget.weekly,
          clock: clock,
          onWeekly: onWeekly,
        ),
      ],
    );
  }

  Widget _note(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 14),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: PixelPalette.paper.withValues(alpha: 0.8),
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _offer(BuildContext context, ShopState state, ShopProduct product) {
    final l10n = context.l10n;
    final shop = services.shop;
    return ShopOfferWidget(
      key: ValueKey('shop-${product.id}'),
      icon: product.icon,
      title: product.titleIn(l10n),
      detail: product.detailIn(l10n, services.economy),
      featured: product.featured,
      contents: _contents(context, product),
      status: state.statusOf(product),
      price: state.priceOf(product),
      onBuy: () {
        if (shop != null) unawaited(ShopPurchase.buy(context, shop, product));
      },
    );
  }

  /// What is inside [product].
  Widget _contents(BuildContext context, ShopProduct product) {
    final l10n = context.l10n;
    final economy = services.economy;
    return switch (product) {
      ShopProduct.premium => Column(
        children: [
          for (final perk in [
            l10n.premiumBenefitVip,
            l10n.premiumBenefitNoAds,
            l10n.premiumBenefitRewarded,
            l10n.premiumBenefitCoins(economy.premiumCoins),
          ])
            ShopPerkWidget(text: perk),
        ],
      ),
      ShopProduct.boosterPack => Wrap(
        spacing: 16,
        runSpacing: 6,
        alignment: WrapAlignment.center,
        children: [
          for (final kind in BoosterKind.values)
            _count(kind.icon, '×${economy.packBoosters}', kind.titleIn(l10n)),
          _count(PixelIcon.coin, '${economy.packCoins}', null),
        ],
      ),
    };
  }

  Widget _count(PixelIcon icon, String count, String? label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        PixelIconWidget(icon, size: 32, semanticLabel: label),
        const SizedBox(width: 4),
        Text(
          count,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
        ),
      ],
    );
  }
}
