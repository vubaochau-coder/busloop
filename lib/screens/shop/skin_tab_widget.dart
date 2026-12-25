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
import '../../widgets/pixel_toast_widget.dart';
import 'skin_shelf.dart';
import 'widgets/skin_card_widget.dart';
import 'widgets/skin_stage_card_widget.dart';

/// The tab of the bus or passenger skins ([shelf], roadmap 10): the skin
/// picked in motion on a stage, the button to buy or wear it, then a card
/// for each skin, three a row. A skin bought is worn at once.
class SkinTabWidget extends StatefulWidget {
  const SkinTabWidget({super.key, required this.services, required this.shelf});

  final AppServices services;
  final SkinShelf shelf;

  @override
  State<SkinTabWidget> createState() => _SkinTabWidgetState();
}

class _SkinTabWidgetState extends State<SkinTabWidget> {
  late final SoundPlayer _sounds = SoundPlayer(
    volume: () => widget.services.settings.state.soundLevel,
    engine: widget.services.sound,
  );
  late Inventory _inventory = widget.services.wallet.inventory;
  StreamSubscription<Inventory>? _walletChanges;
  bool _busy = false;

  /// The skin on the stage; `null` until a card is tapped: the one worn.
  ShopSkin? _picked;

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
    final economy = widget.services.economy;
    final worn = shelf.wornIn(widget.services, _inventory);
    final picked = _picked ?? worn;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        SkinStageCardWidget(
          key: ValueKey('${shelf.keyPrefix}-stage'),
          skin: picked,
          effects: widget.services.settings.state.busEffects,
          title: shelf.nameOf(picked, l10n),
          price: economy.skinPriceOf(picked),
          owned: SkinShop.owns(_inventory, picked),
          worn: picked == worn,
          onBuy: () => _buy(picked),
          onWear: () => _wear(picked),
        ),
        const SizedBox(height: 14),
        GridView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            mainAxisExtent: SkinCardWidget.height,
          ),
          children: [
            for (final skin in shelf.skins)
              SkinCardWidget(
                key: ValueKey('${shelf.keyPrefix}-${skin.name}'),
                preview: shelf.previewOf(skin),
                title: shelf.nameOf(skin, l10n),
                price: economy.skinPriceOf(skin),
                owned: SkinShop.owns(_inventory, skin),
                worn: skin == worn,
                picked: skin == picked,
                onPick: () => setState(() => _picked = skin),
              ),
          ],
        ),
      ],
    );
  }
}
