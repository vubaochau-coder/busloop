/// A look sold in the skin shelves of the shop (roadmap 10): a bus skin
/// or a passenger skin. A skin changes only the drawing, never the rules.
abstract interface class ShopSkin implements Enum {
  /// The `Inventory.received` source noting that this skin was bought,
  /// saved in the same write as the coins paid for it.
  String get source;

  /// Whether everyone has this skin without buying it.
  bool get free;
}
