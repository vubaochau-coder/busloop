import 'package:flutter/material.dart';

import '../../app_services.dart';
import '../../audio/game_sound.dart';
import '../../audio/sound_player.dart';
import '../../core/l10n_ext.dart';
import '../../economy/coin_buy_result.dart';
import '../../economy/coin_item.dart';
import '../../economy/coin_shop.dart';
import '../../widgets/pixel_toast_widget.dart';
import '../play/booster_labels.dart';
import 'coin_item_labels.dart';
import 'widgets/coin_item_row_widget.dart';

/// The coin part of the shop (roadmap 10): one row per [CoinItem], the
/// weekly pack first. The player's coins go to [coins] (shown on the app
/// bar), read on opening and after every purchase.
class CoinShopSectionWidget extends StatefulWidget {
  const CoinShopSectionWidget({
    super.key,
    required this.services,
    required this.coins,
    this.clock,
  });

  final AppServices services;
  final ValueNotifier<int?> coins;

  /// The phone's clock; tests set their own.
  final DateTime Function()? clock;

  /// The order of the rows.
  static const items = [
    CoinItem.weeklyPack,
    CoinItem.crane,
    CoinItem.recolor,
    CoinItem.craneCombo,
    CoinItem.recolorCombo,
  ];

  @override
  State<CoinShopSectionWidget> createState() => _CoinShopSectionState();
}

class _CoinShopSectionState extends State<CoinShopSectionWidget> {
  late final CoinShop _shop = CoinShop(
    store: widget.services.store,
    economy: widget.services.economy,
    clock: widget.clock,
  );
  late final SoundPlayer _sounds = SoundPlayer(
    volume: () => widget.services.settings.state.soundLevel,
    engine: widget.services.sound,
  );

  bool _weeklyOwned = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final coins = (await widget.services.store.inventory()).coins;
    final owned = !await _shop.weeklyOpen();
    if (!mounted) return;
    widget.coins.value = coins;
    setState(() => _weeklyOwned = owned);
  }

  Future<void> _buy(CoinItem item) async {
    if (_busy) return;
    _busy = true;
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final economy = widget.services.economy;
    final result = await _shop.buy(item);
    _busy = false;
    if (!mounted) return;
    if (result == CoinBuyResult.bought) {
      final price = item.priceIn(economy);
      _sounds.play(GameSound.coin);
      widget.services.analytics.coinShopBuy(item.name, price: price);
      final got = [
        for (final e in item.boostersIn(economy).entries)
          '+${e.value} ${e.key.titleIn(l10n)}',
      ].join('  ');
      PixelToastWidget.show(messenger, got, icon: item.icon);
    } else {
      _sounds.play(GameSound.refused);
      if (result == CoinBuyResult.notEnoughCoins) {
        PixelToastWidget.show(messenger, l10n.notEnoughCoins);
      }
    }
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final economy = widget.services.economy;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final item in CoinShopSectionWidget.items) ...[
          CoinItemRowWidget(
            key: ValueKey('coin-${item.name}'),
            icon: item.icon,
            title: item.titleIn(l10n, economy),
            contents: item.contentsIn(l10n, economy),
            price: item.priceIn(economy),
            discount: item.discountIn(economy),
            featured: item.weekly,
            owned: item.weekly && _weeklyOwned,
            onBuy: () => _buy(item),
          ),
          const SizedBox(height: 16),
        ],
      ],
    );
  }
}
