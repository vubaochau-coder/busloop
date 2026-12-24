import '../../economy/economy_config.dart';
import '../../l10n/app_localizations.dart';
import '../../premium/shop_product.dart';
import '../../widgets/pixel_icon.dart';

/// Names, icons and blurbs of the shop's products, in the language of
/// [AppLocalizations].
extension ShopProductLabels on ShopProduct {
  String titleIn(AppLocalizations l10n) => switch (this) {
    ShopProduct.premium => l10n.premiumTitle,
    ShopProduct.boosterPack => l10n.shopBoosterPack,
  };

  /// The line under the name; Premium has none (its perks say it all).
  String? detailIn(AppLocalizations l10n, EconomyConfig economy) =>
      switch (this) {
        ShopProduct.premium => null,
        ShopProduct.boosterPack => l10n.shopBoosterPackDetail(
          economy.packBoosters,
          economy.packCoins,
        ),
      };

  PixelIcon get icon => switch (this) {
    ShopProduct.premium => PixelIcon.crown,
    ShopProduct.boosterPack => PixelIcon.gift,
  };

  /// Shown bigger, on a gold card, at the top of the shop.
  bool get featured => this == ShopProduct.premium;
}
