import '../../l10n/app_localizations.dart';

/// The tabs at the bottom of the shop (roadmap 10), left to right.
enum ShopTab {
  /// Premium, the booster pack and the weekly pack.
  deals,

  /// Boosters for coins.
  boosters,

  /// Bus skins.
  buses,

  /// Passenger skins.
  passengers;

  String titleIn(AppLocalizations l10n) => switch (this) {
    deals => l10n.shopTabDeals,
    boosters => l10n.shopTabBoosters,
    buses => l10n.shopTabBuses,
    passengers => l10n.shopTabPassengers,
  };
}
