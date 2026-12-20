import 'package:equatable/equatable.dart';

import '../data/premium.dart';

/// What the shop sheet shows.
final class ShopState extends Equatable {
  const ShopState({
    this.premium = const Premium(),
    this.available = false,
    this.removeAdsPrice,
    this.boosterPackPrice,
    this.busy = false,
  });

  /// Saved purchases.
  final Premium premium;

  /// The store works on this device.
  final bool available;

  /// Formatted prices (e.g. "49.000 ₫"); `null` when the product is missing.
  final String? removeAdsPrice;
  final String? boosterPackPrice;

  /// A purchase is in progress.
  final bool busy;

  ShopState copyWith({
    Premium? premium,
    bool? available,
    String? Function()? removeAdsPrice,
    String? Function()? boosterPackPrice,
    bool? busy,
  }) => ShopState(
    premium: premium ?? this.premium,
    available: available ?? this.available,
    removeAdsPrice: removeAdsPrice != null
        ? removeAdsPrice()
        : this.removeAdsPrice,
    boosterPackPrice: boosterPackPrice != null
        ? boosterPackPrice()
        : this.boosterPackPrice,
    busy: busy ?? this.busy,
  );

  @override
  List<Object?> get props => [
    premium,
    available,
    removeAdsPrice,
    boosterPackPrice,
    busy,
  ];
}
