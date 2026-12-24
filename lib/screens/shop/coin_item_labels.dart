import '../../economy/coin_item.dart';
import '../../economy/economy_config.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/pixel_icon.dart';
import '../play/booster_labels.dart';

/// Names and icons of the coin shop's items, in the language of
/// [AppLocalizations]: what is inside, spelled out (`x1 Crane`,
/// `Combo x3 Recolor`).
extension CoinItemLabels on CoinItem {
  String titleIn(AppLocalizations l10n, EconomyConfig economy) {
    final kind = this.kind;
    if (kind == null) return l10n.shopWeeklyTitle;
    final count = boostersIn(economy)[kind] ?? 0;
    final name = kind.titleIn(l10n);
    return combo
        ? l10n.shopItemCombo(count, name)
        : l10n.shopItemSingle(count, name);
  }

  /// What the weekly pack holds (`x1 Crane + x1 Recolor`); `null` for the
  /// other items, whose title already says it.
  String? contentsIn(AppLocalizations l10n, EconomyConfig economy) {
    if (!weekly) return null;
    return [
      for (final e in boostersIn(economy).entries)
        l10n.shopItemSingle(e.value, e.key.titleIn(l10n)),
    ].join(' + ');
  }

  PixelIcon get icon => kind?.icon ?? PixelIcon.gift;
}
