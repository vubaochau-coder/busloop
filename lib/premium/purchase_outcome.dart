/// The result of one tap on "Buy".
enum PurchaseOutcome {
  /// Bought (or already owned).
  purchased,

  /// Waiting for the payment to clear (e.g. cash at a store); the pack turns
  /// on by itself once it does.
  pending,

  /// The player closed the payment sheet.
  cancelled,

  failed,

  /// No store on this device, or the product is missing.
  unavailable,
}
