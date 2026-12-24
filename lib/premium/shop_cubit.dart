import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../ads/ad_entitlements.dart';
import '../data/game_store.dart';
import '../data/premium.dart';
import 'purchase_gateway.dart';
import 'purchase_outcome.dart';
import 'shop_product.dart';
import 'shop_state.dart';

/// The Google Play products of [ShopProduct] (roadmap 10):
///
/// - [ShopProduct.premium], one-time: no interstitials (rewarded ads stay,
///   since the player chooses them). Saved on the device, checked against
///   the store on every start (restored after a reinstall, taken back
///   after a refund).
/// - [ShopProduct.boosterPack], consumable: boosters and coins. Each pack
///   paid for is saved as unclaimed first, then handed to the play screen
///   ([claimPacks]), so it is never lost if the app closes in between.
class ShopCubit extends Cubit<ShopState> implements AdEntitlements {
  ShopCubit({required GameStore store, required PurchaseGateway gateway})
    : _store = store,
      _gateway = gateway,
      super(const ShopState());

  final GameStore _store;
  final PurchaseGateway _gateway;
  StreamSubscription<String>? _purchasedSub;

  @override
  bool get adsRemoved => state.premium.adsRemoved;

  /// Call once at app start: saved purchases, prices, owned products.
  Future<void> initialize() async {
    emit(state.copyWith(premium: await _store.premium()));
    _purchasedSub ??= _gateway.purchased.listen(
      (id) => unawaited(_delivered(id)),
    );
    await refresh();
  }

  /// Asks the store again for prices and owned products (also when the
  /// shop screen opens, so a price added on the Play Console shows up).
  Future<void> refresh() async {
    if (state.checking || isClosed) return;
    emit(state.copyWith(checking: true));
    final available = await _gateway.isAvailable();
    final prices = <String, String>{
      if (available)
        for (final product in ShopProduct.values)
          product.id: ?await _gateway.priceOf(product.id),
    };
    if (isClosed) return;
    emit(state.copyWith(available: available, prices: prices, checking: false));
    if (!available) return;
    final owned = await _gateway.ownedProducts();
    if (owned == null) return;
    await _save(
      state.premium.copyWith(
        adsRemoved: owned.contains(ShopProduct.premium.id),
      ),
    );
  }

  /// Buys [product]. Delivery comes through the store's purchase stream
  /// (also for payments that clear later).
  Future<PurchaseOutcome> buy(ShopProduct product) async {
    if (state.busy) return PurchaseOutcome.failed;
    if (!state.available) return PurchaseOutcome.unavailable;
    emit(state.copyWith(busy: true));
    try {
      return await _gateway.buy(product.id, consumable: product.consumable);
    } finally {
      if (!isClosed) emit(state.copyWith(busy: false));
    }
  }

  /// The play screen added [count] packs to the inventory.
  Future<void> claimPacks(int count) => _save(
    state.premium.copyWith(
      unclaimedPacks: (state.premium.unclaimedPacks - count).clamp(0, 1 << 30),
    ),
  );

  /// The coins given with Premium were added to the inventory.
  Future<void> claimPremiumCoins() =>
      _save(state.premium.copyWith(coinsDue: false));

  Future<void> _delivered(String id) async {
    final premium = state.premium;
    if (id == ShopProduct.premium.id && !premium.adsRemoved) {
      await _save(premium.copyWith(adsRemoved: true, coinsDue: true));
    }
    if (id == ShopProduct.boosterPack.id) {
      await _save(premium.copyWith(unclaimedPacks: premium.unclaimedPacks + 1));
    }
  }

  Future<void> _save(Premium premium) async {
    if (isClosed || premium == state.premium) return;
    emit(state.copyWith(premium: premium));
    await _store.savePremium(premium);
  }

  @override
  Future<void> close() async {
    await _purchasedSub?.cancel();
    _gateway.dispose();
    return super.close();
  }
}
