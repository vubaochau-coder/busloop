import '../../app_services.dart';
import '../../data/inventory.dart';
import '../../data/premium.dart';
import '../../economy/economy_config.dart';
import '../../economy/wallet_change.dart';
import '../../engine/commands/booster_kind.dart';

/// What was paid for in the Play Store and not in the inventory yet
/// (roadmap 10): booster packs (boosters of every kind and coins) and the
/// coins given with Premium. Added to the wallet as soon as they are
/// delivered, by whichever screen sees them first (home, shop or play),
/// so the coins show at once wherever the player is.
///
/// Exactly once: the shop counts what Play delivered ([Premium]), the
/// inventory counts what was added ([Inventory.received]); what is due is
/// the difference, worked out in the wallet's turn and saved with the coins
/// in one write.
abstract final class ShopRewards {
  /// The [Inventory.received] source of booster packs.
  static const packs = 'booster_pack';

  /// The [Inventory.received] source of the coins given with Premium.
  static const premiumCoins = 'premium_coins';

  /// Adds what is due; returns the coins added (0 when nothing was due,
  /// also when another screen added it first).
  static Future<int> claim(AppServices services) async {
    final shop = services.shop;
    if (shop == null) return 0;
    var coins = 0;
    final saved = await services.wallet.update((inventory) {
      final change = due(shop.state.premium, inventory, services.economy);
      coins = change.coins;
      return change;
    });
    return saved == null ? 0 : coins;
  }

  /// What [premium] delivered and [inventory] has not received yet (empty
  /// when nothing is due).
  static WalletChange due(
    Premium premium,
    Inventory inventory,
    EconomyConfig economy,
  ) {
    final packsDue = premium.packsBought - inventory.receivedOf(packs);
    final giftsDue =
        premium.premiumCoinGifts - inventory.receivedOf(premiumCoins);
    if (packsDue <= 0 && giftsDue <= 0) return const WalletChange();
    final p = packsDue > 0 ? packsDue : 0;
    final g = giftsDue > 0 ? giftsDue : 0;
    return WalletChange(
      coins: economy.packCoins * p + economy.premiumCoins * g,
      boosters: {
        for (final kind in BoosterKind.values) kind: economy.packBoosters * p,
      },
      received: {
        if (p > 0) packs: premium.packsBought,
        if (g > 0) premiumCoins: premium.premiumCoinGifts,
      },
    );
  }
}
