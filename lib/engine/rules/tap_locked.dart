part of 'tap_result.dart';

/// The bus stayed: it is locked until the passenger holding its key gets
/// on a bus (roadmap 4.12). Not a move.
final class TapLocked extends TapResult {
  const TapLocked(this.bus);

  final Bus bus;
}
