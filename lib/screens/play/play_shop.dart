import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../app_services.dart';
import '../../core/l10n_ext.dart';
import '../../game/lot_game.dart';
import '../../premium/shop_state.dart';
import '../shop/premium_sheet_widget.dart';
import '../shop/shop_screen.dart';
import 'play_cubit.dart';
import 'play_feedback.dart';

/// The shop as the play screen sees it (roadmap 4.10, 10): booster packs
/// paid for go to the inventory, Premium opens the VIP bay, the shop
/// screen opens from the coins on the HUD and the Premium sheet from the
/// VIP bay.
final class PlayShop {
  PlayShop({
    required this.services,
    required this.cubit,
    required this.feedback,
    required this.game,
  });

  final AppServices services;
  final PlayCubit cubit;
  final PlayFeedback feedback;

  /// The game, once a level is open.
  final LotGame? Function() game;

  StreamSubscription<ShopState>? _sub;

  /// Whether the player owns the VIP bay (the Premium pack).
  bool get vip => services.shop?.state.premium.adsRemoved ?? false;

  /// Follows the shop from now on, after claiming what is already paid.
  Future<void> listen() async {
    final shop = services.shop;
    if (shop == null) return;
    _sub = shop.stream.listen(_claim);
    await _claim(shop.state);
  }

  void dispose() => _sub?.cancel();

  /// Adds booster packs paid for and the coins given with Premium to the
  /// inventory, and opens the VIP bay once Premium is bought.
  Future<void> _claim(ShopState shop) async {
    final lot = game();
    if (shop.premium.adsRemoved && lot != null && !lot.vip) lot.openVip();
    if (shop.premium.coinsDue) {
      await cubit.grantCoins(services.economy.premiumCoins);
      await services.shop?.claimPremiumCoins();
      feedback.coins();
    }
    final packs = shop.premium.unclaimedPacks;
    if (packs == 0) return;
    await cubit.grantPacks(packs);
    await services.shop?.claimPacks(packs);
    feedback.coins();
  }

  /// Opens the shop; coins spent there are read back on return.
  void openShop(BuildContext context) => unawaited(_openShop(context));

  Future<void> _openShop(BuildContext context) async {
    await ShopScreen.open(context, services);
    await cubit.reloadInventory();
  }

  /// The Premium offer; [tell] says when there is no shop here.
  void openPremium(BuildContext context, void Function(String text) tell) {
    final shop = services.shop;
    if (shop == null) return tell(context.l10n.shopNotAvailableHere);
    PremiumSheetWidget.show(context, shop, services.economy.premiumCoins);
  }
}
