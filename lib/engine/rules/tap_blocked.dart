part of 'tap_result.dart';

/// The bus stayed: [blocker] is the first bus in its way. Not a move.
final class TapBlocked extends TapResult {
  const TapBlocked(this.blocker);

  final Bus blocker;
}
