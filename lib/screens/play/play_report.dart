import '../../analytics/game_analytics.dart';
import 'play_state.dart';

/// Times a level and reports its start, win and jam to analytics (roadmap
/// 10); a daily challenge day reports its own events (roadmap 9).
final class PlayReport {
  PlayReport(this.analytics);

  final GameAnalytics analytics;
  final Stopwatch _clock = Stopwatch();

  /// Seconds played before the level was left and opened again.
  int _before = 0;

  /// Real seconds the level has been played.
  int get seconds => _before + _clock.elapsed.inSeconds;

  /// A level left after [seconds] goes on: not a new start.
  void resumed(int seconds) {
    _before = seconds;
    _clock
      ..reset()
      ..start();
  }

  void started(PlayState state, {required bool vip}) {
    resumed(0);
    final challenge = state.challenge;
    if (challenge == null) {
      analytics.levelStart(state.levelNumber, vip: vip);
    } else {
      analytics.dailyChallengeStart(challenge.day, catchUp: challenge.catchUp);
    }
  }

  void won(PlayState state, {required int taps}) {
    final challenge = state.challenge;
    if (challenge == null) {
      analytics.levelWin(state.levelNumber, seconds: seconds, taps: taps);
    } else {
      analytics.dailyChallengeWin(
        challenge.day,
        catchUp: challenge.catchUp,
        seconds: seconds,
        taps: taps,
      );
    }
  }

  void jammed(PlayState state, {required int taps}) =>
      analytics.jam(state.levelNumber, seconds: seconds, taps: taps);
}
