import 'package:equatable/equatable.dart';

import '../data/premium.dart';
import 'shop_offer_status.dart';
import 'shop_product.dart';

/// What the shop screen shows.
final class ShopState extends Equatable {
  const ShopState({
    this.premium = const Premium(),
    this.available = false,
    this.checking = false,
    this.prices = const {},
    this.busy = false,
  });

  /// Saved purchases.
  final Premium premium;

  /// The store works on this device.
  final bool available;

  /// Asking the store for prices.
  final bool checking;

  /// Formatted prices (e.g. "49.000 ₫") by product id; a product the store
  /// does not know has none.
  final Map<String, String> prices;

  /// A purchase is in progress.
  final bool busy;

  String? priceOf(ShopProduct product) => prices[product.id];

  /// Whether the player already has [product] (one-time products only).
  bool owns(ShopProduct product) =>
      product == ShopProduct.premium && premium.adsRemoved;

  ShopOfferStatus statusOf(ShopProduct product) {
    if (owns(product)) return ShopOfferStatus.owned;
    if (checking && priceOf(product) == null) return ShopOfferStatus.checking;
    if (!available) return ShopOfferStatus.unavailable;
    if (priceOf(product) == null) return ShopOfferStatus.notOnSale;
    return busy ? ShopOfferStatus.buying : ShopOfferStatus.forSale;
  }

  ShopState copyWith({
    Premium? premium,
    bool? available,
    bool? checking,
    Map<String, String>? prices,
    bool? busy,
  }) => ShopState(
    premium: premium ?? this.premium,
    available: available ?? this.available,
    checking: checking ?? this.checking,
    prices: prices ?? this.prices,
    busy: busy ?? this.busy,
  );

  @override
  List<Object?> get props => [premium, available, checking, prices, busy];
}
