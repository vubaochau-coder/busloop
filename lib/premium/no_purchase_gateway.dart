import 'purchase_gateway.dart';
import 'purchase_outcome.dart';
import 'store_purchase.dart';

/// No store (iOS for now, web, tests): nothing to sell.
final class NoPurchaseGateway implements PurchaseGateway {
  const NoPurchaseGateway();

  @override
  Future<bool> isAvailable() async => false;

  @override
  Future<String?> priceOf(String productId) async => null;

  @override
  Future<List<StorePurchase>?> ownedPurchases() async => null;

  @override
  Future<PurchaseOutcome> buy(
    String productId, {
    bool consumable = false,
  }) async => PurchaseOutcome.unavailable;

  @override
  Stream<StorePurchase> get purchased => const Stream.empty();

  @override
  Future<void> finish(
    StorePurchase purchase, {
    required bool consumable,
  }) async {}

  @override
  void dispose() {}
}
