import '../../economy/bus_skin.dart';
import '../../l10n/app_localizations.dart';

/// Names of the bus skins, in the language of [AppLocalizations].
extension BusSkinLabels on BusSkin {
  String titleIn(AppLocalizations l10n) => switch (this) {
    BusSkin.city => l10n.skinCity,
    BusSkin.rocket => l10n.skinRocket,
    BusSkin.raceCar => l10n.skinRaceCar,
  };
}
