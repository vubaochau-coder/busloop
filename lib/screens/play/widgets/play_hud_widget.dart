import 'package:flutter/material.dart';

import '../../../engine/rules/board_status.dart';
import '../../../game/lot_game.dart';
import '../play_celebration.dart';
import '../play_cubit.dart';
import '../play_state.dart';
import 'hud_widget.dart';
import 'restart_sheet_widget.dart';

/// The top bar of the level [cubit] plays in [game] (roadmap 5), following
/// the coins of the [celebration] and what was done in the level.
class PlayHudWidget extends StatelessWidget {
  const PlayHudWidget({
    super.key,
    required this.cubit,
    required this.game,
    required this.celebration,
    required this.onRestart,
    required this.onSettings,
    required this.onShop,
  });

  final PlayCubit cubit;
  final LotGame game;
  final PlayCelebration celebration;

  /// The player wants the level again from its start.
  final VoidCallback onRestart;
  final VoidCallback onSettings;
  final VoidCallback onShop;

  /// Whether the level can start over from here: something was done and it
  /// is not over yet (the jam card has its own button).
  bool get _canRestart =>
      cubit.state.phase == PlayPhase.playing &&
      !cubit.state.introducing &&
      game.board.touched &&
      game.board.status != BoardStatus.won;

  /// The level may end while the sheet is open: it is checked again.
  Future<void> _askRestart(BuildContext context) async {
    if (await RestartSheetWidget.ask(context) && _canRestart) onRestart();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([celebration, game.revision]),
    builder: (context, _) => HudWidget(
      levelNumber: cubit.state.levelNumber,
      challenge: cubit.state.challenge?.date,
      coins: celebration.shownCoins(cubit.state),
      walletKey: celebration.walletKey,
      onRestart: _canRestart ? () => _askRestart(context) : null,
      onSettings: onSettings,
      onHome: () => Navigator.maybePop(context),
      onShop: onShop,
    ),
  );
}
