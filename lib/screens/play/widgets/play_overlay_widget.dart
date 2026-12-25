import 'package:flutter/material.dart';

import '../../../engine/rules/jam_cause.dart';
import '../play_celebration.dart';
import '../play_cubit.dart';
import '../play_state.dart';
import 'jam_widget.dart';
import 'mechanic_widget.dart';
import 'unlock_widget.dart';
import 'win_celebration_widget.dart';
import 'win_widget.dart';

/// The sheet over the arena for [state]: unlock, win or jam; nothing while
/// playing.
class PlayOverlayWidget extends StatelessWidget {
  const PlayOverlayWidget({
    super.key,
    required this.state,
    required this.cubit,
    required this.onNext,
    required this.onHome,
    required this.onDouble,
    required this.onRevive,
    required this.onRestart,
    required this.canRevive,
    this.jamCause,
    required this.bayCount,
    required this.celebration,
  });

  final PlayState state;
  final PlayCubit cubit;
  final VoidCallback onNext;
  final VoidCallback onHome;
  final VoidCallback onDouble;

  /// Called with whether the revive is paid by an ad.
  final void Function({required bool byAd}) onRevive;
  final VoidCallback onRestart;

  /// Whether one more bay can still be added.
  final bool canRevive;

  /// Why the level is jammed (roadmap 4.4, 4.12).
  final JamCause? jamCause;

  /// Bays of the station now.
  final int bayCount;

  /// The coins flying to the wallet after a win.
  final PlayCelebration celebration;

  @override
  Widget build(BuildContext context) {
    final unlocked = state.unlocked;
    if (unlocked != null) {
      return UnlockWidget(
        kind: unlocked,
        gift: cubit.economy.unlockGift,
        onDone: cubit.unlockSeen,
      );
    }
    final mechanic = state.mechanic;
    if (mechanic != null) {
      return MechanicWidget(
        key: ValueKey(mechanic),
        mechanic: mechanic,
        onDone: cubit.mechanicSeen,
      );
    }
    return switch (state.phase) {
      PlayPhase.won => WinCelebrationWidget(
        coins: state.winCoins,
        celebration: celebration,
        child: WinWidget(
          coins: state.winCoins,
          coinKey: celebration.coinKey,
          canDouble: !state.coinsDoubled && state.winCoins > 0,
          challenge: state.challenge != null,
          onDouble: onDouble,
          onNext: onNext,
          onHome: onHome,
        ),
      ),
      PlayPhase.jammed => JamWidget(
        canRevive: canRevive,
        cause: jamCause,
        bayCount: bayCount,
        adAvailable: !state.adReviveUsed,
        revivePrice: cubit.economy.revivePrice,
        coins: state.inventory.coins,
        onReviveAd: () => onRevive(byAd: true),
        onReviveCoins: () => onRevive(byAd: false),
        onRestart: onRestart,
      ),
      PlayPhase.loading || PlayPhase.playing => const SizedBox.shrink(),
    };
  }
}
