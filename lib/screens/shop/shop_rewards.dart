import '../../app_services.dart';
import '../../engine/commands/booster_kind.dart';

/// What was paid for in the Play Store and not in the inventory yet
/// (roadmap 10): booster packs (boosters of every kind and coins) and the
/// coins given with Premium. Added to the saved inventory as soon as they
/// are delivered, by whichever screen sees them first (home, shop or
/// play), so the coins show at once wherever the player is.
abstract final class ShopRewards {
  static Future<int>? _claiming;

  /// Adds what is due to the saved inventory; returns the coins added (0
  /// when nothing was due). A call made while another one is adding waits
  /// for it (so that every screen reads the inventory only once it is
  /// saved), then adds what was delivered meanwhile.
  static Future<int> claim(AppServices services) async {
    final running = _claiming;
    if (running != null) return await running + await claim(services);
    final claiming = _claim(services).whenComplete(() => _claiming = null);
    _claiming = claiming;
    return claiming;
  }

  static Future<int> _claim(AppServices services) async {
    final shop = services.shop;
    if (shop == null) return 0;
    final premium = shop.state.premium;
    final packs = premium.unclaimedPacks;
    if (!premium.coinsDue && packs == 0) return 0;
    final economy = services.economy;
    final coins =
        (premium.coinsDue ? economy.premiumCoins : 0) +
        economy.packCoins * packs;
    var inventory = await services.store.inventory();
    inventory = inventory.copyWith(coins: inventory.coins + coins);
    for (final kind in BoosterKind.values) {
      inventory = inventory.withBooster(kind, economy.packBoosters * packs);
    }
    // The inventory first: if the app closes in between, the player gets
    // the reward twice rather than never.
    await services.store.saveInventory(inventory);
    if (premium.coinsDue) await shop.claimPremiumCoins();
    if (packs > 0) await shop.claimPacks(packs);
    return coins;
  }
}
