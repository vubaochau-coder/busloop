import 'purchase_gateway.dart';
import 'purchase_outcome.dart';

/// No store (iOS for now, web, tests): nothing to sell.
final class NoPurchaseGateway implements PurchaseGateway {
  const NoPurchaseGateway();

  @override
  Future<bool> isAvailable() async => false;

  @override
  Future<String?> priceOf(String productId) async => null;

  @override
  Future<Set<String>?> ownedProducts() async => null;

  @override
  Future<PurchaseOutcome> buy(
    String productId, {
    bool consumable = false,
  }) async => PurchaseOutcome.unavailable;

  @override
  Stream<String> get purchased => const Stream.empty();

  @override
  void dispose() {}
}
