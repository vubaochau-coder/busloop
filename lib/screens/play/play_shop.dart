import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../app_services.dart';
import '../../core/l10n_ext.dart';
import '../../game/lot_game.dart';
import '../../premium/shop_state.dart';
import '../../widgets/pixel_sheet_widget.dart';
import '../shop/premium_sheet_widget.dart';
import '../shop/shop_sheet_widget.dart';
import 'play_cubit.dart';
import 'play_feedback.dart';

/// The shop as the play screen sees it (roadmap 4.10, 10): booster packs
/// paid for go to the inventory, Premium opens the VIP bay, and the shop
/// and Premium sheets open from the HUD and the station.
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

  /// Adds booster packs paid for to the inventory, and opens the VIP bay
  /// once Premium is bought.
  Future<void> _claim(ShopState shop) async {
    final lot = game();
    if (shop.premium.adsRemoved && lot != null && !lot.vip) lot.openVip();
    final packs = shop.premium.unclaimedPacks;
    if (packs == 0) return;
    await cubit.grantPacks(packs);
    await services.shop?.claimPacks(packs);
    feedback.coins();
  }

  void openShop(BuildContext context) {
    final shop = services.shop;
    if (shop == null) return;
    PixelSheetWidget.show<void>(
      context,
      (_) => ShopSheetWidget(
        shop: shop,
        ads: services.ads,
        economy: services.economy,
      ),
    );
  }

  /// The Premium offer; [tell] says when there is no shop here.
  void openPremium(BuildContext context, void Function(String text) tell) {
    final shop = services.shop;
    if (shop == null) return tell(context.l10n.shopNotAvailableHere);
    PixelSheetWidget.show<void>(context, (_) => PremiumSheetWidget(shop: shop));
  }
}
