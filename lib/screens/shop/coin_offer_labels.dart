import '../../economy/coin_offer.dart';
import '../../economy/economy_config.dart';
import '../../l10n/app_localizations.dart';

/// Names and blurbs of the coin shop's offers, in the language of
/// [AppLocalizations].
extension CoinOfferLabels on CoinOffer {
  String titleIn(AppLocalizations l10n) => switch (this) {
    CoinOffer.single => l10n.shopSingleTitle,
    CoinOffer.combo => l10n.shopComboTitle,
    CoinOffer.weekly => l10n.shopWeeklyTitle,
  };

  String detailIn(AppLocalizations l10n, EconomyConfig economy) =>
      switch (this) {
        CoinOffer.single => l10n.shopSingleDetail,
        CoinOffer.combo => l10n.shopComboDetail(
          countIn(economy),
          discountIn(economy),
        ),
        CoinOffer.weekly => l10n.shopWeeklyDetail(discountIn(economy)),
      };
}
