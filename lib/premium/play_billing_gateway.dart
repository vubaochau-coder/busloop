import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';

import 'purchase_gateway.dart';
import 'purchase_outcome.dart';
import 'store_purchase.dart';

/// Google Play Billing through the `in_app_purchase` package (copied from
/// Pixel Akari).
///
/// A purchase is only consumed or acknowledged by [finish], after the shop
/// saved it: until then Play keeps offering it ([ownedPurchases]), so it is
/// not lost if the app closes. Google refunds purchases left unacknowledged
/// for 3 days.
///
/// Sometimes Play reports nothing (the player left the app mid-purchase and
/// came back, the payment sheet was dismissed...). So when the app resumes
/// after the payment sheet and no result came within [resumeGrace], ask Play
/// for the owned products to settle the purchase instead of leaving the buy
/// button waiting forever.
class PlayBillingGateway implements PurchaseGateway {
  PlayBillingGateway({
    InAppPurchase? iap,
    this.resumeGrace = const Duration(seconds: 2),
  }) : _iap = iap ?? InAppPurchase.instance {
    _subscription = _iap.purchaseStream.listen(
      _onPurchases,
      onError: (Object e) => debugPrint('Purchase stream: $e'),
    );
  }

  final InAppPurchase _iap;
  late final StreamSubscription<List<PurchaseDetails>> _subscription;
  final _purchased = StreamController<StorePurchase>.broadcast();
  final Map<String, ProductDetails> _products = {};
  final Map<String, Completer<PurchaseOutcome>> _pendingBuys = {};

  /// What Play said about each purchase, by token: [finish] needs it.
  final Map<String, PurchaseDetails> _details = {};

  /// How long to wait for Play to report a result after the app resumes.
  final Duration resumeGrace;

  /// Listens for the app resuming, only while a purchase is waiting.
  AppLifecycleListener? _lifecycle;
  Timer? _resumeCheck;

  @override
  Stream<StorePurchase> get purchased => _purchased.stream;

  @override
  Future<bool> isAvailable() async {
    try {
      return await _iap.isAvailable();
    } catch (_) {
      return false;
    }
  }

  Future<ProductDetails?> _product(String id) async {
    final cached = _products[id];
    if (cached != null) return cached;
    try {
      final response = await _iap.queryProductDetails({id});
      for (final p in response.productDetails) {
        _products[p.id] = p;
      }
    } catch (e) {
      debugPrint('Query product $id: $e');
    }
    return _products[id];
  }

  @override
  Future<String?> priceOf(String productId) async =>
      (await _product(productId))?.price;

  @override
  Future<List<StorePurchase>?> ownedPurchases() async {
    try {
      final response = await _android.queryPastPurchases();
      if (response.error != null) return null;
      return [
        for (final p in response.pastPurchases)
          if (p.status == PurchaseStatus.purchased ||
              p.status == PurchaseStatus.restored)
            _purchaseOf(p),
      ];
    } catch (e) {
      debugPrint('Query past purchases: $e');
      return null;
    }
  }

  InAppPurchaseAndroidPlatformAddition get _android =>
      _iap.getPlatformAddition<InAppPurchaseAndroidPlatformAddition>();

  StorePurchase _purchaseOf(PurchaseDetails details) {
    final token = details.verificationData.serverVerificationData;
    _details[token] = details;
    return StorePurchase(
      productId: details.productID,
      token: token,
      finished: !details.pendingCompletePurchase,
    );
  }

  @override
  Future<void> finish(
    StorePurchase purchase, {
    required bool consumable,
  }) async {
    final details = _details[purchase.token];
    if (details == null) return;
    if (consumable) {
      // Consuming acknowledges too.
      final result = await _android.consumePurchase(details);
      if (result.responseCode != BillingResponse.ok) {
        throw StateError('Consume: ${result.responseCode}');
      }
    } else if (!purchase.finished) {
      await _iap.completePurchase(details);
    }
    _details.remove(purchase.token);
  }

  @override
  Future<PurchaseOutcome> buy(
    String productId, {
    bool consumable = false,
  }) async {
    final product = await _product(productId);
    if (product == null) return PurchaseOutcome.unavailable;
    final existing = _pendingBuys[productId];
    if (existing != null) return existing.future;
    final completer = _pendingBuys[productId] = Completer<PurchaseOutcome>();
    _lifecycle ??= AppLifecycleListener(onResume: _onResume);
    try {
      final param = PurchaseParam(productDetails: product);
      final started = consumable
          // Not consumed by the plugin: it would do so before the pack is
          // saved, and a crash in between would lose it.
          ? await _iap.buyConsumable(purchaseParam: param, autoConsume: false)
          : await _iap.buyNonConsumable(purchaseParam: param);
      if (!started) _finish(productId, PurchaseOutcome.failed);
    } catch (e) {
      debugPrint('Buy $productId: $e');
      // Play throws "item already owned" when the product is owned.
      await _settleFromOwned([productId], otherwise: PurchaseOutcome.failed);
    }
    return completer.future;
  }

  void _finish(String productId, PurchaseOutcome outcome) {
    final completer = _pendingBuys.remove(productId);
    if (completer != null && !completer.isCompleted) {
      completer.complete(outcome);
    }
    if (_pendingBuys.isEmpty) _stopWatchingResume();
  }

  void _onResume() {
    _resumeCheck?.cancel();
    _resumeCheck = Timer(resumeGrace, _settleStalledBuys);
  }

  /// The app came back from the payment sheet and Play is still silent:
  /// owned means bought, otherwise the player gave up.
  Future<void> _settleStalledBuys() async {
    if (_pendingBuys.isEmpty) return;
    await _settleFromOwned(
      _pendingBuys.keys.toList(),
      otherwise: PurchaseOutcome.cancelled,
    );
  }

  /// Ends the buys of [ids]: delivered when Play says they are owned,
  /// [otherwise] if not.
  Future<void> _settleFromOwned(
    List<String> ids, {
    required PurchaseOutcome otherwise,
  }) async {
    final owned = await ownedPurchases() ?? const [];
    if (_purchased.isClosed) return;
    for (final id in ids) {
      final bought = owned.where((p) => p.productId == id);
      bought.forEach(_purchased.add);
      _finish(id, bought.isEmpty ? otherwise : PurchaseOutcome.purchased);
    }
  }

  void _stopWatchingResume() {
    _resumeCheck?.cancel();
    _resumeCheck = null;
    _lifecycle?.dispose();
    _lifecycle = null;
  }

  void _onPurchases(List<PurchaseDetails> purchases) {
    for (final p in purchases) {
      // The plugin's stand-in when Play reports a result without a purchase.
      if (p.productID.isEmpty && p.status == PurchaseStatus.purchased) continue;
      switch (p.status) {
        case PurchaseStatus.pending:
          _finish(p.productID, PurchaseOutcome.pending);
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          _purchased.add(_purchaseOf(p));
          _finish(p.productID, PurchaseOutcome.purchased);
        case PurchaseStatus.canceled:
          _finish(p.productID, PurchaseOutcome.cancelled);
        case PurchaseStatus.error:
          debugPrint('Purchase error: ${p.error}');
          _finish(p.productID, PurchaseOutcome.failed);
      }
    }
  }

  @override
  void dispose() {
    _stopWatchingResume();
    _subscription.cancel();
    _purchased.close();
  }
}
