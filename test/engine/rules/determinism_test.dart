import 'package:busloop/engine/rules/board.dart';
import 'package:busloop/engine/rules/tap_result.dart';
import 'package:test/test.dart';

import '../lot_test_helpers.dart';

List<String> play(List<int> taps) {
  final board = Board.fromLevel(sampleLevel());
  return [
    for (final id in taps)
      switch (board.tapBus(id)) {
        TapAccepted(:final events) => events.join(','),
        TapBlocked(:final blocker) => 'blocked by ${blocker.id}',
        TapStationFull() => 'full',
        TapLocked(:final bus) => 'locked ${bus.id}',
        TapBarred(:final barrier) => 'barred $barrier',
      },
  ];
}

void main() {
  test('the same taps give the same events', () {
    const taps = [2, 1, 3, 2];
    expect(play(taps), play(taps));
    expect(play(taps).first, 'blocked by 3');
  });
}
