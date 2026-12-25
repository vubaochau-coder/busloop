import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app_services.dart';
import '../../core/l10n_ext.dart';
import '../../core/title_font.dart';
import '../../engine/commands/booster_kind.dart';
import '../../premium/shop_cubit.dart';
import '../../premium/shop_offer_status.dart';
import '../../premium/shop_product.dart';
import '../../premium/shop_state.dart';
import '../../widgets/pixel_icon.dart';
import '../../widgets/pixel_icon_button_widget.dart';
import '../../widgets/pixel_icon_widget.dart';
import '../../widgets/pixel_palette.dart';
import '../play/booster_labels.dart';
import 'shop_product_labels.dart';
import 'coin_shop_section_widget.dart';
import 'skin_shelf.dart';
import 'skin_shop_section_widget.dart';
import 'shop_purchase.dart';
import 'shop_rewards.dart';
import 'widgets/shop_offer_widget.dart';
import 'widgets/shop_wallet_widget.dart';
import 'widgets/shop_perk_widget.dart';

/// The shop (roadmap 10), a screen of its own so that it can grow: one
/// card per [ShopProduct], Premium first, then boosters for coins
/// ([CoinShopSectionWidget]), then bus skins and passenger skins
/// ([SkinShopSectionWidget]). Opened from the home screen and
/// from the coins on the HUD; asks the store for prices again on opening.
class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key, required this.services, this.clock});

  final AppServices services;

  /// The phone's clock for the weekly deals; tests set their own.
  final DateTime Function()? clock;

  static Future<void> open(BuildContext context, AppServices services) =>
      Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => ShopScreen(services: services)),
      );

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  static const _background = Color(0xFF2A2F36);

  ShopCubit? get _shop => widget.services.shop;

  /// The player's coins on the app bar, as the wallet has them.
  late final ValueNotifier<int?> _coins = ValueNotifier(
    widget.services.wallet.inventory.coins,
  );
  StreamSubscription<void>? _walletChanges;

  /// Adds a pack (or the Premium coins) as soon as it is paid for.
  StreamSubscription<ShopState>? _shopChanges;

  @override
  void dispose() {
    unawaited(_walletChanges?.cancel());
    unawaited(_shopChanges?.cancel());
    _coins.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    final wallet = widget.services.wallet;
    _walletChanges = wallet.changes.listen((i) => _coins.value = i.coins);
    unawaited(wallet.load().then((i) => mounted ? _coins.value = i.coins : 0));
    final shop = _shop;
    if (shop == null) return;
    _shopChanges = shop.stream.listen(
      (_) => ShopRewards.claim(widget.services),
    );
    unawaited(ShopRewards.claim(widget.services));
    unawaited(shop.refresh());
  }

  @override
  Widget build(BuildContext context) {
    final shop = _shop;
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _header(context),
            Expanded(
              child: shop == null
                  ? _offers(context, const ShopState())
                  : BlocBuilder<ShopCubit, ShopState>(
                      bloc: shop,
                      builder: _offers,
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 16, 4),
      child: Row(
        children: [
          const SizedBox(width: 8),
          PixelIconButtonWidget(
            key: const ValueKey('shop-back'),
            icon: PixelIcon.back,
            tooltip: l10n.shopBack,
            onPressed: () => Navigator.maybePop(context),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              l10n.shopTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TitleFont.of(context, size: 40, color: PixelPalette.paper),
            ),
          ),
          ValueListenableBuilder<int?>(
            valueListenable: _coins,
            builder: (context, coins, _) => coins == null
                ? const SizedBox.shrink()
                : ShopWalletWidget(
                    key: const ValueKey('shop-wallet'),
                    coins: coins,
                  ),
          ),
        ],
      ),
    );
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
        const SizedBox(height: 8),
        CoinShopSectionWidget(services: widget.services, clock: widget.clock),
        const SizedBox(height: 8),
        SkinShopSectionWidget(
          services: widget.services,
          shelf: SkinShelf.buses,
        ),
        const SizedBox(height: 8),
        SkinShopSectionWidget(
          services: widget.services,
          shelf: SkinShelf.passengers,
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
    final shop = _shop;
    return ShopOfferWidget(
      key: ValueKey('shop-${product.id}'),
      icon: product.icon,
      title: product.titleIn(l10n),
      detail: product.detailIn(l10n, widget.services.economy),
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
    final economy = widget.services.economy;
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
