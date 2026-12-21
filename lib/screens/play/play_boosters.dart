import '../../analytics/game_analytics.dart';
import '../../engine/commands/booster_kind.dart';
import '../../engine/commands/crane_command.dart';
import '../../engine/commands/extra_bay_command.dart';
import '../../engine/commands/recolor_command.dart';
import '../../engine/rules/board_event.dart';
import '../../engine/rules/tap_result.dart';
import '../../game/lot_game.dart';
import 'play_cubit.dart';
import 'play_feedback.dart';
import '../../l10n/app_localizations.dart';

/// Uses the boosters of the bar (roadmap 4.7): checks the engine command
/// can apply, has the cubit take the booster or its price, then plays the
/// command's events. Crane first asks the player to pick a bus.
final class PlayBoosters {
  PlayBoosters({
    required this.game,
    required this.cubit,
    required this.feedback,
    required this.analytics,
    required this.tell,
    required this.l10n,
    required this.onPicking,
  });

  final LotGame Function() game;
  final PlayCubit cubit;
  final PlayFeedback feedback;
  final GameAnalytics analytics;

  /// Shows a short notice.
  final void Function(String text) tell;

  /// The texts of the current language.
  final AppLocalizations Function() l10n;

  /// Called when Crane starts or stops waiting for a bus.
  final void Function(bool picking) onPicking;

  Future<void> use(BoosterKind kind) async {
    final game = this.game();
    if (game.isPicking) {
      cancelPick();
      return;
    }
    final board = game.board;
    final l10n = this.l10n();
    final reason = switch (kind) {
      BoosterKind.crane when !CraneCommand.canApply(board) =>
        l10n.boosterNeedFreeBay,
      BoosterKind.extraBay when !ExtraBayCommand.canApply(board) =>
        board.extraBayUsed ? l10n.boosterExtraBayUsed : l10n.boosterStationMax,
      BoosterKind.recolor when !RecolorCommand.canApply(board) =>
        l10n.boosterNeedTwoBuses,
      _ => null,
    };
    if (reason != null) return tell(reason);
    if (!cubit.canPayFor(kind)) return tell(l10n.notEnoughCoins);
    if (kind == BoosterKind.crane) {
      game.onPick = _crane;
      onPicking(true);
      return;
    }
    if (!await cubit.payForBooster(kind)) return;
    _played(kind, switch (kind) {
      BoosterKind.extraBay => ExtraBayCommand.apply(board),
      _ => RecolorCommand.apply(board),
    });
  }

  void cancelPick() {
    game().onPick = null;
    onPicking(false);
  }

  Future<void> _crane(int busId) async {
    onPicking(false);
    final lot = game();
    final board = lot.board;
    if (!CraneCommand.canApply(board)) return;
    if (!lot.canSendNow) return lot.refuseStationFull();
    if (!await cubit.payForBooster(BoosterKind.crane)) return;
    final result = CraneCommand.apply(board, busId);
    if (result is TapAccepted) _played(BoosterKind.crane, result.events);
  }

  void _played(BoosterKind kind, List<BoardEvent> events) {
    game().play(events);
    feedback.booster();
    analytics.boosterUse(cubit.state.levelNumber, kind);
  }
}
