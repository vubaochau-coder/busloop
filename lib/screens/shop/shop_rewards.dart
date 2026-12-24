import '../../app_services.dart';
import '../../economy/wallet_change.dart';
import '../../engine/commands/booster_kind.dart';

/// What was paid for in the Play Store and not in the inventory yet
/// (roadmap 10): booster packs (boosters of every kind and coins) and the
/// coins given with Premium. Added to the wallet as soon as they are
/// delivered, by whichever screen sees them first (home, shop or play),
/// so the coins show at once wherever the player is.
abstract final class ShopRewards {
  /// Adds what is due; returns the coins added (0 when nothing was due,
  /// also when another screen added it first). What is due is read and
  /// marked given in the same turn of the wallet, so it is added once.
  static Future<int> claim(AppServices services) async {
    final shop = services.shop;
    if (shop == null) return 0;
    final economy = services.economy;
    var premiumCoins = false;
    var packs = 0;
    var coins = 0;
    final saved = await services.wallet.update(
      (_) {
        final premium = shop.state.premium;
        premiumCoins = premium.coinsDue;
        packs = premium.unclaimedPacks;
        coins =
            (premiumCoins ? economy.premiumCoins : 0) +
            economy.packCoins * packs;
        return WalletChange(
          coins: coins,
          boosters: {
            for (final kind in BoosterKind.values)
              kind: economy.packBoosters * packs,
          },
        );
      },
      // After the inventory: if the app closes in between, the player gets
      // the reward twice rather than never.
      afterSave: () async {
        if (premiumCoins) await shop.claimPremiumCoins();
        if (packs > 0) await shop.claimPacks(packs);
      },
    );
    return saved == null ? 0 : coins;
  }
}
