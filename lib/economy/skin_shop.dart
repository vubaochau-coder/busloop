import '../data/inventory.dart';
import 'bus_skin.dart';
import 'economy_config.dart';
import 'passenger_skin.dart';
import 'shop_skin.dart';
import 'skin_buy_result.dart';
import 'wallet.dart';
import 'wallet_change.dart';

/// The bus and passenger skins of the shop (roadmap 10), bought with
/// coins only.
///
/// A skin bought is noted in `Inventory.received` in the same save as the
/// coins it cost: closing the app never takes the coins without the skin,
/// and a skin is never paid for twice.
final class SkinShop {
  const SkinShop({required this.wallet, required this.economy});

  final Wallet wallet;
  final EconomyConfig economy;

  /// The bus skins in the order of the shop.
  static const skins = BusSkin.values;

  /// The passenger skins in the order of the shop.
  static const passengerSkins = PassengerSkin.values;

  /// Whether [inventory] owns [skin]; everyone owns the free ones.
  static bool owns(Inventory inventory, ShopSkin skin) =>
      skin.free || inventory.receivedOf(skin.source) > 0;

  /// The skin buses are drawn with: the one picked in the settings
  /// ([picked], a [BusSkin] name), or the city bus when that one is not
  /// owned or not known.
  static BusSkin worn(Inventory inventory, String? picked) {
    final skin = BusSkin.byName(picked);
    return owns(inventory, skin) ? skin : BusSkin.city;
  }

  /// The skin passengers are drawn in: the one picked in the settings
  /// ([picked], a [PassengerSkin] name), or the classic look when that one
  /// is not owned or not known.
  static PassengerSkin passengerWorn(Inventory inventory, String? picked) {
    final skin = PassengerSkin.byName(picked);
    return owns(inventory, skin) ? skin : PassengerSkin.classic;
  }

  /// Buys [skin] when it is not owned yet and there are coins enough.
  Future<SkinBuyResult> buy(ShopSkin skin) async {
    final price = economy.skinPriceOf(skin);
    var result = SkinBuyResult.notEnoughCoins;
    await wallet.update((inventory) {
      if (owns(inventory, skin)) {
        result = SkinBuyResult.alreadyOwned;
        return null;
      }
      if (inventory.coins < price) return null;
      result = SkinBuyResult.bought;
      return WalletChange(coins: -price, received: {skin.source: 1});
    });
    return result;
  }
}
