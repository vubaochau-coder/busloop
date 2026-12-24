import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../ads/ad_entitlements.dart';
import '../data/game_store.dart';
import '../data/premium.dart';
import 'purchase_gateway.dart';
import 'purchase_outcome.dart';
import 'purchase_sources.dart';
import 'shop_product.dart';
import 'shop_state.dart';
import 'store_purchase.dart';

/// The Google Play products of [ShopProduct] (roadmap 10):
///
/// - [ShopProduct.premium], one-time: no interstitials (rewarded ads stay,
///   since the player chooses them). Saved on the device, checked against
///   the store on every start (restored after a reinstall, taken back
///   after a refund).
/// - [ShopProduct.boosterPack], consumable: boosters and coins. Each pack
///   paid for is counted in [Premium.packsBought] first; the wallet adds
///   what it has not received yet (`ShopRewards`).
///
/// A purchase is saved with its token first, and only then finished with
/// the store ([_deliver]). If the app closes in between, the store still
/// offers it on the next [refresh]: not lost, and the token keeps it from
/// being counted twice.
class ShopCubit extends Cubit<ShopState> implements AdEntitlements {
  ShopCubit({required GameStore store, required PurchaseGateway gateway})
    : _store = store,
      _gateway = gateway,
      super(const ShopState());

  final GameStore _store;
  final PurchaseGateway _gateway;
  StreamSubscription<StorePurchase>? _purchasedSub;

  /// The end of the line of changes to the saved purchases: one at a time.
  Future<void>? _last;

  @override
  bool get adsRemoved => state.premium.adsRemoved;

  /// Call once at app start: saved purchases, prices, owned products.
  Future<void> initialize() async {
    emit(state.copyWith(premium: await _savedPremium()));
    _purchasedSub ??= _gateway.purchased.listen(
      (purchase) => unawaited(_inTurn(() => _deliver(purchase))),
    );
    await refresh();
  }

  /// The saved purchases, never counting less than the inventory received:
  /// if they were unreadable, the next pack would otherwise not be given.
  Future<Premium> _savedPremium() async {
    final premium = await _store.premium();
    final inventory = await _store.inventory();
    return premium.copyWith(
      packsBought: max(
        premium.packsBought,
        inventory.receivedOf(PurchaseSources.packs),
      ),
      premiumCoinGifts: max(
        premium.premiumCoinGifts,
        inventory.receivedOf(PurchaseSources.premiumCoins),
      ),
    );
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
    final owned = await _gateway.ownedPurchases();
    if (owned == null) return;
    await _inTurn(() async {
      for (final purchase in owned) {
        await _deliver(purchase);
      }
      await _save(
        state.premium.copyWith(
          adsRemoved: owned.any((p) => p.productId == ShopProduct.premium.id),
        ),
      );
    });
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

  /// Saves [purchase] unless it was before, then finishes it with the
  /// store (again, if that failed the last time).
  Future<void> _deliver(StorePurchase purchase) async {
    final product = ShopProduct.values
        .where((p) => p.id == purchase.productId)
        .firstOrNull;
    if (product == null || isClosed) return;
    final premium = state.premium;
    if (!premium.deliveredTokens.contains(purchase.token)) {
      await _save(
        _counted(product, purchase, premium).withDelivered(purchase.token),
      );
    }
    try {
      await _gateway.finish(purchase, consumable: product.consumable);
    } catch (e) {
      debugPrint('Finish ${purchase.productId}: $e');
    }
  }

  /// [premium] with [purchase] added. Premium restored after a reinstall
  /// (finished before) or already owned gives no coins.
  Premium _counted(
    ShopProduct product,
    StorePurchase purchase,
    Premium premium,
  ) => switch (product) {
    ShopProduct.boosterPack => premium.copyWith(
      packsBought: premium.packsBought + 1,
    ),
    ShopProduct.premium => premium.copyWith(
      adsRemoved: true,
      premiumCoinGifts:
          premium.premiumCoinGifts +
          (purchase.finished || premium.adsRemoved ? 0 : 1),
    ),
  };

  /// Saves [premium], then shows it: nothing is given for a purchase that
  /// is not saved yet.
  Future<void> _save(Premium premium) async {
    if (isClosed || premium == state.premium) return;
    await _store.savePremium(premium);
    if (!isClosed) emit(state.copyWith(premium: premium));
  }

  /// Runs [task] after the ones asked before it; a failed one (the save
  /// did not work) is tried again on the next [refresh].
  Future<void> _inTurn(Future<void> Function() task) {
    Future<void> run() async {
      try {
        await task();
      } catch (e) {
        debugPrint('Purchases: $e');
      }
    }

    final previous = _last;
    final done = previous == null ? run() : previous.then((_) => run());
    _last = done;
    return done.whenComplete(() {
      if (identical(_last, done)) _last = null;
    });
  }

  @override
  Future<void> close() async {
    await _purchasedSub?.cancel();
    _gateway.dispose();
    return super.close();
  }
}
