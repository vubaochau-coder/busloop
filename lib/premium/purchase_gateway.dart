import 'purchase_outcome.dart';

/// The in-app store (Google Play Billing today). Kept behind an interface
/// for tests and a future App Store gateway.
abstract interface class PurchaseGateway {
  /// Whether the store works on this device.
  Future<bool> isAvailable();

  /// Price formatted in the player's currency (e.g. "49.000 ₫"); `null` when
  /// the product is not found.
  Future<String?> priceOf(String productId);

  /// Products the player owns; `null` when the store could not be asked
  /// (the saved state is kept then).
  Future<Set<String>?> ownedProducts();

  /// Buys [productId]; a [consumable] product can be bought again (Play
  /// consumes it once delivered).
  Future<PurchaseOutcome> buy(String productId, {bool consumable = false});

  /// Products bought or restored outside a buy call (e.g. a pending payment
  /// that just cleared).
  Stream<String> get purchased;

  void dispose();
}
