import 'economy_config.dart';

/// The offers of the coin shop (roadmap 10), each sold for every booster
/// kind: one booster at the full price, a combo a little cheaper, and a
/// weekly deal at a deep discount, once a week per kind.
enum CoinOffer {
  single,
  combo,
  weekly;

  /// Boosters of one kind the offer gives.
  int countIn(EconomyConfig economy) => switch (this) {
    single => 1,
    combo => economy.comboBoosters,
    weekly => economy.weeklyBoosters,
  };

  /// Coins the offer costs.
  int priceIn(EconomyConfig economy) => switch (this) {
    single => economy.boosterPrice,
    combo => economy.comboPrice,
    weekly => economy.weeklyPrice,
  };

  /// Percent saved against buying the boosters one by one (0 for none).
  int discountIn(EconomyConfig economy) {
    final full = countIn(economy) * economy.boosterPrice;
    if (full <= 0) return 0;
    final saved = full - priceIn(economy);
    return saved <= 0 ? 0 : saved * 100 ~/ full;
  }
}
