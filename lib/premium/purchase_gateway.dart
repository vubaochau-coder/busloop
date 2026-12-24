import 'purchase_outcome.dart';
import 'store_purchase.dart';

/// The in-app store (Google Play Billing today). Kept behind an interface
/// for tests and a future App Store gateway.
abstract interface class PurchaseGateway {
  /// Whether the store works on this device.
  Future<bool> isAvailable();

  /// Price formatted in the player's currency (e.g. "49.000 ₫"); `null` when
  /// the product is not found.
  Future<String?> priceOf(String productId);

  /// Purchases the player owns, consumables not [finish]ed yet included;
  /// `null` when the store could not be asked (the saved state is kept
  /// then).
  Future<List<StorePurchase>?> ownedPurchases();

  /// Buys [productId]; a [consumable] product can be bought again once its
  /// purchase is [finish]ed.
  Future<PurchaseOutcome> buy(String productId, {bool consumable = false});

  /// Purchases paid for, by a buy call or outside one (e.g. a pending
  /// payment that just cleared). The same one may come more than once.
  Stream<StorePurchase> get purchased;

  /// Tells the store [purchase] was delivered: a [consumable] one is used
  /// up, another one acknowledged. Only call it once the purchase is saved:
  /// a consumed purchase is never offered again. Throws when the store
  /// could not be told (the purchase stays owned, to finish later).
  Future<void> finish(StorePurchase purchase, {required bool consumable});

  void dispose();
}
