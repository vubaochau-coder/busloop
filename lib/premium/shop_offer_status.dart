/// Where a product of the shop stands, which picks its button.
enum ShopOfferStatus {
  /// Asking the store for prices.
  checking,

  /// Has a price and can be bought now.
  forSale,

  /// Another purchase is in progress.
  buying,

  /// The store works but has no price for it (not on the Play Console yet,
  /// or not sold in the player's country).
  notOnSale,

  /// The store does not work on this device.
  unavailable,

  /// A one-time product the player already has.
  owned,
}
