import 'package:flutter/material.dart';

import '../../engine/commands/booster_kind.dart';
import '../../l10n/app_localizations.dart';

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

  IconData get icon => switch (this) {
    BoosterKind.crane => Icons.precision_manufacturing,
    BoosterKind.extraBay => Icons.local_parking,
    BoosterKind.recolor => Icons.shuffle,
  };
}
