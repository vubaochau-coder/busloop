part of 'tap_result.dart';

/// The bus stayed: [barrier] stands in its way until the passenger holding
/// its card gets on a bus (roadmap 4.12). Not a move.
final class TapBarred extends TapResult {
  const TapBarred(this.barrier);

  final Barrier barrier;
}
