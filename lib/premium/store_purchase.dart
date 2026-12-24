import 'package:equatable/equatable.dart';

/// One purchase paid for in the store. The store keeps offering it until
/// `PurchaseGateway.finish` closes it.
final class StorePurchase extends Equatable {
  const StorePurchase({
    required this.productId,
    required this.token,
    this.finished = false,
  });

  final String productId;

  /// The store's own id of this purchase: the same however often the store
  /// reports it, different for every purchase.
  final String token;

  /// Already acknowledged to the store before (a purchase restored after a
  /// reinstall).
  final bool finished;

  @override
  List<Object?> get props => [productId, token, finished];
}
