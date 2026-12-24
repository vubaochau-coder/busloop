import '../engine/commands/booster_kind.dart';
import 'economy_config.dart';

/// The items of the coin shop (roadmap 10), one row each: a booster at
/// the full price, a combo of one kind a little cheaper, and the weekly
/// pack of every kind at a deep discount, once a week.
enum CoinItem {
  crane(BoosterKind.crane),
  recolor(BoosterKind.recolor),
  craneCombo(BoosterKind.crane),
  recolorCombo(BoosterKind.recolor),
  weeklyPack(null);

  const CoinItem(this.kind);

  /// The one booster kind of the item; `null` for the weekly pack, which
  /// holds every kind.
  final BoosterKind? kind;

  bool get combo => this == craneCombo || this == recolorCombo;

  bool get weekly => this == weeklyPack;

  /// The boosters the item gives, by kind.
  Map<BoosterKind, int> boostersIn(EconomyConfig economy) {
    final kind = this.kind;
    if (kind == null) {
      return {for (final k in BoosterKind.values) k: economy.weeklyBoosters};
    }
    return {kind: combo ? economy.comboBoosters : 1};
  }

  /// Coins the item costs.
  int priceIn(EconomyConfig economy) {
    if (weekly) return economy.weeklyPrice;
    return combo ? economy.comboPrice : economy.boosterPrice;
  }

  /// Percent saved against buying its boosters one by one (0 for none).
  int discountIn(EconomyConfig economy) {
    final count = boostersIn(economy).values.fold(0, (a, b) => a + b);
    final full = count * economy.boosterPrice;
    final saved = full - priceIn(economy);
    return full <= 0 || saved <= 0 ? 0 : saved * 100 ~/ full;
  }
}
