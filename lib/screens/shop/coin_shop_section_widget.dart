import 'package:flutter/material.dart';

import '../../app_services.dart';
import '../../audio/game_sound.dart';
import '../../audio/sound_player.dart';
import '../../core/l10n_ext.dart';
import '../../economy/coin_buy_result.dart';
import '../../economy/coin_offer.dart';
import '../../economy/coin_shop.dart';
import '../../engine/commands/booster_kind.dart';
import '../../widgets/pixel_palette.dart';
import '../../widgets/pixel_toast_widget.dart';
import '../play/booster_labels.dart';
import '../play/widgets/coin_label_widget.dart';
import 'coin_offer_labels.dart';
import 'widgets/coin_offer_card_widget.dart';
import 'widgets/coin_offer_tile_widget.dart';

/// The coin part of the shop (roadmap 10): the player's coins, then one
/// card per [CoinOffer] (single boosters, combos, the weekly deal), each
/// with a tile per booster kind.
class CoinShopSectionWidget extends StatefulWidget {
  const CoinShopSectionWidget({super.key, required this.services, this.clock});

  final AppServices services;

  /// The phone's clock; tests set their own.
  final DateTime Function()? clock;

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

  int? _coins;
  Map<BoosterKind, int> _waits = const {};
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final coins = (await widget.services.store.inventory()).coins;
    final waits = {
      for (final kind in BoosterKind.values) kind: await _shop.weeklyWait(kind),
    };
    if (!mounted) return;
    setState(() {
      _coins = coins;
      _waits = waits;
    });
  }

  Future<void> _buy(CoinOffer offer, BoosterKind kind) async {
    if (_busy) return;
    _busy = true;
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final result = await _shop.buy(offer, kind);
    _busy = false;
    if (!mounted) return;
    if (result == CoinBuyResult.bought) {
      final count = offer.countIn(widget.services.economy);
      final price = offer.priceIn(widget.services.economy);
      _sounds.play(GameSound.coin);
      widget.services.analytics.coinShopBuy(offer.name, kind, price: price);
      PixelToastWidget.show(
        messenger,
        '+$count ${kind.titleIn(l10n)}',
        icon: kind.icon,
      );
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _heading(context),
        const SizedBox(height: 12),
        for (final offer in CoinOffer.values) ...[
          _card(context, offer),
          const SizedBox(height: 16),
        ],
      ],
    );
  }

  Widget _heading(BuildContext context) {
    final coins = _coins;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: PixelPalette.paper),
        child: Row(
          children: [
            Expanded(
              child: Text(
                context.l10n.shopCoinSection,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            if (coins != null)
              CoinLabelWidget(
                key: const ValueKey('coin-shop-wallet'),
                coins: coins,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }

  Widget _card(BuildContext context, CoinOffer offer) {
    final l10n = context.l10n;
    final economy = widget.services.economy;
    final weekly = offer == CoinOffer.weekly;
    return CoinOfferCardWidget(
      key: ValueKey('coin-offer-${offer.name}'),
      title: offer.titleIn(l10n),
      detail: offer.detailIn(l10n, economy),
      discount: offer.discountIn(economy),
      featured: weekly,
      tiles: [
        for (final kind in BoosterKind.values)
          CoinOfferTileWidget(
            key: ValueKey('coin-${offer.name}-${kind.name}'),
            icon: kind.icon,
            name: kind.titleIn(l10n),
            count: offer.countIn(economy),
            price: offer.priceIn(economy),
            waitDays: weekly ? _waits[kind] ?? 0 : 0,
            onBuy: () => _buy(offer, kind),
          ),
      ],
    );
  }
}
