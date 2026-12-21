import '../../ads/ad_service.dart';
import '../../analytics/game_analytics.dart';
import '../../engine/commands/open_bay_command.dart';
import '../../game/lot_game.dart';
import '../../game/station/bay_lock.dart';
import 'play_cubit.dart';
import 'play_feedback.dart';

/// Taps on the station's locked places (roadmap 4.10): a locked bay opens
/// for coins, or an ad when the player is short of them; the VIP place
/// opens the Premium offer.
final class PlayBays {
  PlayBays({
    required this.game,
    required this.cubit,
    required this.feedback,
    required this.analytics,
    required this.adReady,
    required this.openPremium,
  });

  final LotGame Function() game;
  final PlayCubit cubit;
  final PlayFeedback feedback;
  final GameAnalytics analytics;

  /// False, with a notice, when the rewarded ad is not loaded yet.
  final bool Function(AdPlacement placement) adReady;

  /// Shows the Premium offer.
  final void Function() openPremium;

  Future<void> tap(BayLock lock) async {
    switch (lock) {
      case BayLock.paid:
        await _open();
      case BayLock.premium:
        openPremium();
      case BayLock.open || BayLock.closed:
        break;
    }
  }

  Future<void> _open() async {
    if (!OpenBayCommand.canApply(game().board)) return;
    final byAd = cubit.bayByAd;
    if (byAd && !adReady(AdPlacement.openBay)) return;
    if (!await cubit.payForBay()) return;
    final lot = game();
    if (!OpenBayCommand.canApply(lot.board)) return;
    lot.play(OpenBayCommand.apply(lot.board));
    feedback.booster();
    analytics.bayOpen(cubit.state.levelNumber, byAd: byAd);
  }
}
