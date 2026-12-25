import 'package:flutter/material.dart';

import '../../../engine/commands/booster_kind.dart';
import '../../../widgets/pixel_sheet_widget.dart';
import '../play_cubit.dart';
import 'booster_bar_widget.dart';
import 'booster_help_widget.dart';

/// The booster bar of the level [cubit] plays (roadmap 5), with the sheet
/// that explains the boosters.
class PlayBoosterBarWidget extends StatelessWidget {
  const PlayBoosterBarWidget({
    super.key,
    required this.cubit,
    required this.picking,
    required this.onUse,
  });

  final PlayCubit cubit;

  /// Whether Crane waits for the player to pick a bus.
  final bool picking;
  final void Function(BoosterKind kind) onUse;

  /// The level that unlocks [kind], or null once it is unlocked.
  int? _lockedUntil(BoosterKind kind) =>
      cubit.isUnlocked(kind) ? null : cubit.economy.unlockLevels[kind];

  @override
  Widget build(BuildContext context) => BoosterBarWidget(
    countOf: cubit.state.inventory.countOf,
    picking: picking ? BoosterKind.crane : null,
    unlockLevelOf: _lockedUntil,
    price: cubit.economy.boosterPrice,
    onUse: onUse,
    onHelp: () => PixelSheetWidget.show<void>(
      context,
      (_) => BoosterHelpWidget(unlockLevelOf: _lockedUntil),
    ),
  );
}
