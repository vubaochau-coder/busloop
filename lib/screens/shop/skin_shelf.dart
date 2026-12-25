import 'package:flutter/rendering.dart';

import '../../app_services.dart';
import '../../data/inventory.dart';
import '../../economy/bus_skin.dart';
import '../../economy/passenger_skin.dart';
import '../../economy/shop_skin.dart';
import '../../economy/skin_shop.dart';
import '../../l10n/app_localizations.dart';
import 'passenger_skin_labels.dart';
import 'skin_labels.dart';
import 'widgets/passenger_skin_preview_painter.dart';
import 'widgets/skin_preview_painter.dart';

/// One kind of skin sold in the shop (roadmap 10), bus skins or passenger
/// skins: what a `SkinShopSectionWidget` needs to show and wear them.
final class SkinShelf {
  const SkinShelf._({
    required this.keyPrefix,
    required this.skins,
    required this.titleOf,
    required this.noteOf,
    required this.nameOf,
    required this.previewOf,
    required this.wornIn,
    required this.wear,
  });

  /// Prefix of the keys of the cards: `<keyPrefix>-<skin name>`.
  final String keyPrefix;

  /// The skins in the order of the shop, the free one first.
  final List<ShopSkin> skins;

  /// The title and the note over the cards.
  final String Function(AppLocalizations l10n) titleOf;
  final String Function(AppLocalizations l10n) noteOf;

  /// The name of a skin of [skins].
  final String Function(ShopSkin skin, AppLocalizations l10n) nameOf;

  /// The drawing on the card of a skin of [skins].
  final CustomPainter Function(ShopSkin skin) previewOf;

  /// The skin worn now, given what [inventory] owns.
  final ShopSkin Function(AppServices services, Inventory inventory) wornIn;

  /// Wears [skin] from now on.
  final Future<void> Function(AppServices services, ShopSkin skin) wear;

  /// The bus skins: Rocket, Race car.
  static final buses = SkinShelf._(
    keyPrefix: 'skin',
    skins: SkinShop.skins,
    titleOf: (l10n) => l10n.shopSkinsTitle,
    noteOf: (l10n) => l10n.shopSkinsNote,
    nameOf: (skin, l10n) => (skin as BusSkin).titleIn(l10n),
    previewOf: (skin) => SkinPreviewPainter(skin as BusSkin),
    wornIn: (services, inventory) =>
        SkinShop.worn(inventory, services.settings.state.busSkin),
    wear: (services, skin) =>
        services.settings.setBusSkin(skin.free ? null : skin.name),
  );

  /// The passenger skins: Astronaut, Racer.
  static final passengers = SkinShelf._(
    keyPrefix: 'skin-passenger',
    skins: SkinShop.passengerSkins,
    titleOf: (l10n) => l10n.shopPassengerSkinsTitle,
    noteOf: (l10n) => l10n.shopPassengerSkinsNote,
    nameOf: (skin, l10n) => (skin as PassengerSkin).titleIn(l10n),
    previewOf: (skin) => PassengerSkinPreviewPainter(skin as PassengerSkin),
    wornIn: (services, inventory) => SkinShop.passengerWorn(
      inventory,
      services.settings.state.passengerSkin,
    ),
    wear: (services, skin) =>
        services.settings.setPassengerSkin(skin.free ? null : skin.name),
  );
}
