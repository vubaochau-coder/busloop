import '../../economy/passenger_skin.dart';
import '../../l10n/app_localizations.dart';

/// Names of the passenger skins, in the language of [AppLocalizations].
extension PassengerSkinLabels on PassengerSkin {
  String titleIn(AppLocalizations l10n) => switch (this) {
    PassengerSkin.classic => l10n.skinClassic,
    PassengerSkin.astronaut => l10n.skinAstronaut,
    PassengerSkin.racer => l10n.skinRacer,
  };
}
