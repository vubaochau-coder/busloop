/// What the shop sells on Google Play (roadmap 10), in the order the shop
/// screen shows them. A new product is a new value here, its labels in
/// `shop_product_labels.dart` and the same id on the Play Console.
enum ShopProduct {
  /// One-time: no interstitials and the VIP bay (roadmap 4.10).
  premium('remove_ads'),

  /// Consumable: boosters and coins, can be bought again.
  boosterPack('booster_pack', consumable: true);

  const ShopProduct(this.id, {this.consumable = false});

  /// Product id on the Play Console.
  final String id;

  /// Play consumes it once delivered, so it can be bought again.
  final bool consumable;
}
