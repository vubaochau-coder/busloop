import 'dart:async';

import 'package:flutter/material.dart';

import '../../app_services.dart';
import '../../audio/game_sound.dart';
import '../../audio/sound_player.dart';
import '../../core/l10n_ext.dart';
import '../../data/inventory.dart';
import '../../economy/shop_skin.dart';
import '../../economy/skin_buy_result.dart';
import '../../economy/skin_shop.dart';
import '../../widgets/pixel_palette.dart';
import '../../widgets/pixel_toast_widget.dart';
import 'skin_shelf.dart';
import 'widgets/skin_card_widget.dart';

/// The bus or passenger skins of the shop ([shelf], roadmap 10): a title,
/// then two cards a row. A skin bought is worn at once; a skin owned is
/// worn with "Use".
class SkinShopSectionWidget extends StatefulWidget {
  const SkinShopSectionWidget({
    super.key,
    required this.services,
    required this.shelf,
  });

  final AppServices services;
  final SkinShelf shelf;

  @override
  State<SkinShopSectionWidget> createState() => _SkinShopSectionState();
}

class _SkinShopSectionState extends State<SkinShopSectionWidget> {
  late final SoundPlayer _sounds = SoundPlayer(
    volume: () => widget.services.settings.state.soundLevel,
    engine: widget.services.sound,
  );
  late Inventory _inventory = widget.services.wallet.inventory;
  StreamSubscription<Inventory>? _walletChanges;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final wallet = widget.services.wallet;
    _walletChanges = wallet.changes.listen(_follow);
    unawaited(wallet.load().then(_follow));
  }

  void _follow(Inventory inventory) {
    if (mounted) setState(() => _inventory = inventory);
  }

  @override
  void dispose() {
    unawaited(_walletChanges?.cancel());
    super.dispose();
  }

  Future<void> _buy(ShopSkin skin) async {
    if (_busy) return;
    _busy = true;
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final services = widget.services;
    final result = await services.skins.buy(skin);
    _busy = false;
    if (!mounted) return;
    if (result == SkinBuyResult.notEnoughCoins) {
      _sounds.play(GameSound.refused);
      PixelToastWidget.show(messenger, l10n.notEnoughCoins);
      return;
    }
    if (result == SkinBuyResult.bought) {
      _sounds.play(GameSound.coin);
      services.analytics.coinShopBuy(
        skin.source,
        price: services.economy.skinPriceOf(skin),
      );
    }
    await _wear(skin);
  }

  Future<void> _wear(ShopSkin skin) async {
    await widget.shelf.wear(widget.services, skin);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shelf = widget.shelf;
    final worn = shelf.wornIn(widget.services, _inventory);
    final cards = [
      for (final skin in shelf.skins)
        SkinCardWidget(
          key: ValueKey('${shelf.keyPrefix}-${skin.name}'),
          preview: shelf.previewOf(skin),
          title: shelf.nameOf(skin, l10n),
          price: widget.services.economy.skinPriceOf(skin),
          owned: SkinShop.owns(_inventory, skin),
          worn: skin == worn,
          onBuy: () => _buy(skin),
          onWear: () => _wear(skin),
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          shelf.titleOf(l10n),
          style: const TextStyle(
            color: PixelPalette.paper,
            fontSize: 22,
            fontWeight: FontWeight.w900,
          ),
        ),
        Text(
          shelf.noteOf(l10n),
          style: TextStyle(color: PixelPalette.paper.withValues(alpha: 0.8)),
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < cards.length; i += 2) ...[
          _row(cards[i], i + 1 < cards.length ? cards[i + 1] : null),
          const SizedBox(height: 16),
        ],
      ],
    );
  }

  Widget _row(Widget left, Widget? right) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: left),
          const SizedBox(width: 14),
          Expanded(child: right ?? const SizedBox.shrink()),
        ],
      ),
    );
  }
}
