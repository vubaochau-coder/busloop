import '../../app_services.dart';

/// The coins given with Premium (roadmap 10), added to the saved inventory
/// once, outside a level (the play screen adds them to its own inventory).
abstract final class PremiumCoins {
  static Future<int>? _claiming;

  /// Adds the coins when they are due; returns how many were added (0 when
  /// none were due or another call is adding them).
  static Future<int> claim(AppServices services) async {
    if (_claiming != null) return 0;
    final claiming = _claim(services);
    _claiming = claiming;
    try {
      return await claiming;
    } finally {
      _claiming = null;
    }
  }

  static Future<int> _claim(AppServices services) async {
    final shop = services.shop;
    if (shop == null || !shop.state.premium.coinsDue) return 0;
    final coins = services.economy.premiumCoins;
    final inventory = await services.store.inventory();
    await services.store.saveInventory(
      inventory.copyWith(coins: inventory.coins + coins),
    );
    await shop.claimPremiumCoins();
    return coins;
  }
}
