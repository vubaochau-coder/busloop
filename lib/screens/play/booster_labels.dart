import '../../engine/commands/booster_kind.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/pixel_icon.dart';

/// Names, icons and help of the boosters, in the language of [l10n].
extension BoosterLabels on BoosterKind {
  String titleIn(AppLocalizations l10n) => switch (this) {
    BoosterKind.crane => l10n.boosterCrane,
    BoosterKind.extraBay => l10n.boosterExtraBay,
    BoosterKind.recolor => l10n.boosterRecolor,
  };

  String helpIn(AppLocalizations l10n) => switch (this) {
    BoosterKind.crane => l10n.boosterCraneHelp,
    BoosterKind.extraBay => l10n.boosterExtraBayHelp,
    BoosterKind.recolor => l10n.boosterRecolorHelp,
  };

  PixelIcon get icon => switch (this) {
    BoosterKind.crane => PixelIcon.crane,
    BoosterKind.extraBay => PixelIcon.extraBay,
    BoosterKind.recolor => PixelIcon.recolor,
  };
}
