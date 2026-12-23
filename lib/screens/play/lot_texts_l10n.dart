import '../../game/lot_texts.dart';
import '../../l10n/app_localizations.dart';

/// The words of the scene in the player's language.
extension LotTextsL10n on AppLocalizations {
  LotTexts get lotTexts => LotTexts(
    full: gameFull,
    stationFull: gameStationFull,
    roadFull: gameRoadFull,
    combo: gameCombo,
  );
}
