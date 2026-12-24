import 'inventory.dart';

/// Where the inventory is saved: the only part of the saved game the
/// [Wallet](../economy/wallet.dart) needs.
abstract interface class InventoryStore {
  /// Saved inventory, or a new player's.
  Future<Inventory> inventory();

  /// Only the wallet calls this (checked by `tools/check_conventions.dart`).
  Future<void> saveInventory(Inventory inventory);
}
