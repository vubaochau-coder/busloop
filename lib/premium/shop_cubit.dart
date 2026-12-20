import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../ads/ad_entitlements.dart';
import '../data/game_store.dart';
import '../data/premium.dart';
import 'purchase_gateway.dart';
import 'purchase_outcome.dart';
import 'shop_state.dart';

/// The two Google Play products (roadmap 10):
///
/// - [removeAdsId], one-time: no interstitials (rewarded ads stay, since the
///   player chooses them). Saved on the device, checked against the store
///   on every start (restored after a reinstall, taken back after a
///   refund).
/// - [boosterPackId], consumable: boosters and coins. Each pack paid for is
///   saved as unclaimed first, then handed to the play screen
///   ([claimPacks]), so it is never lost if the app closes in between.
class ShopCubit extends Cubit<ShopState> implements AdEntitlements {
  ShopCubit({required GameStore store, required PurchaseGateway gateway})
    : _store = store,
      _gateway = gateway,
      super(const ShopState());

  /// Product ids on the Play Console.
  static const removeAdsId = 'remove_ads';
  static const boosterPackId = 'booster_pack';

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

  /// Asks the store again for prices and owned products.
  Future<void> refresh() async {
    final available = await _gateway.isAvailable();
    final removeAds = available ? await _gateway.priceOf(removeAdsId) : null;
    final pack = available ? await _gateway.priceOf(boosterPackId) : null;
    if (isClosed) return;
    emit(
      state.copyWith(
        available: available,
        removeAdsPrice: () => removeAds,
        boosterPackPrice: () => pack,
      ),
    );
    if (!available) return;
    final owned = await _gateway.ownedProducts();
    if (owned == null) return;
    await _save(
      state.premium.copyWith(adsRemoved: owned.contains(removeAdsId)),
    );
  }

  /// Buys [productId]. Delivery comes through the store's purchase stream
  /// (also for payments that clear later).
  Future<PurchaseOutcome> buy(String productId) async {
    if (state.busy) return PurchaseOutcome.failed;
    if (!state.available) return PurchaseOutcome.unavailable;
    emit(state.copyWith(busy: true));
    try {
      return await _gateway.buy(
        productId,
        consumable: productId == boosterPackId,
      );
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

  Future<void> _delivered(String id) async {
    final premium = state.premium;
    if (id == removeAdsId) await _save(premium.copyWith(adsRemoved: true));
    if (id == boosterPackId) {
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
