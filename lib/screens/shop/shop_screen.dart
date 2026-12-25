import 'dart:async';

import 'package:flutter/material.dart';

import '../../app_services.dart';
import '../../core/l10n_ext.dart';
import '../../core/title_style.dart';
import '../../premium/shop_cubit.dart';
import '../../premium/shop_state.dart';
import '../../widgets/pixel_icon.dart';
import '../../widgets/pixel_icon_button_widget.dart';
import '../../widgets/pixel_palette.dart';
import 'coin_shop_section_widget.dart';
import 'skin_shelf.dart';
import 'skin_tab_widget.dart';
import 'shop_tab.dart';
import 'shop_deals_tab_widget.dart';
import 'widgets/shop_tab_bar_widget.dart';
import '../../economy/coin_shop.dart';
import 'shop_rewards.dart';
import 'widgets/shop_wallet_widget.dart';

/// The shop (roadmap 10), a screen of its own with one tab per kind of
/// thing sold ([ShopTab]): the tabs are at the bottom, near the thumb, so
/// that the shop can grow. Opened from the home screen and from the coins
/// on the HUD; asks the store for prices again on opening.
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

  ShopTab _tab = ShopTab.deals;
  bool _weeklyOpen = false;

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
    unawaited(_loadWeekly());
    final shop = _shop;
    if (shop == null) return;
    _shopChanges = shop.stream.listen(
      (_) => ShopRewards.claim(widget.services),
    );
    unawaited(ShopRewards.claim(widget.services));
    unawaited(shop.refresh());
  }

  /// The red dot on the deals tab, known at once whatever the tab.
  Future<void> _loadWeekly() async {
    final services = widget.services;
    final open = await CoinShop(
      store: services.store,
      wallet: services.wallet,
      economy: services.economy,
      clock: widget.clock,
    ).weeklyOpen();
    _setWeekly(open);
  }

  void _setWeekly(bool open) {
    if (mounted && open != _weeklyOpen) setState(() => _weeklyOpen = open);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      bottomNavigationBar: ShopTabBarWidget(
        selected: _tab,
        weeklyOpen: _weeklyOpen,
        onSelect: (tab) => setState(() => _tab = tab),
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _header(context),
            Expanded(child: _body()),
          ],
        ),
      ),
    );
  }

  Widget _body() {
    final services = widget.services;
    return switch (_tab) {
      ShopTab.deals => ShopDealsTabWidget(
        services: services,
        clock: widget.clock,
        onWeekly: _setWeekly,
      ),
      ShopTab.boosters => ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          CoinShopSectionWidget(
            services: services,
            items: CoinShopSectionWidget.boosters,
          ),
        ],
      ),
      ShopTab.buses => SkinTabWidget(
        key: const ValueKey('shop-buses'),
        services: services,
        shelf: SkinShelf.buses,
      ),
      ShopTab.passengers => SkinTabWidget(
        key: const ValueKey('shop-passengers'),
        services: services,
        shelf: SkinShelf.passengers,
      ),
    };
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
              style: TitleStyle.screen(color: PixelPalette.paper),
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
}
