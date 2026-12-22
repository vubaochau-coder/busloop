import 'dart:math' as math;
import 'dart:ui';

import 'package:busloop/screens/play/celebration/coin_flight.dart';
import 'package:busloop/screens/play/celebration/win_burst.dart';
import 'package:flutter_test/flutter_test.dart';

int _runAll(WinBurst burst, double seconds) {
  var arrived = 0;
  for (var t = 0.0; t < seconds; t += 1 / 60) {
    arrived += burst.update(1 / 60);
  }
  return arrived;
}

void main() {
  WinBurst burst() => WinBurst(random: math.Random(3));

  test('coins split the amount, take off one after another and all land', () {
    for (final amount in [1, 2, 7, 40, 123]) {
      final b = burst()
        ..sendCoins(Offset.zero, const Offset(300, -400), amount);
      expect(b.coins.length, lessThanOrEqualTo(WinBurst.maxCoins));
      expect(b.coins.length, lessThanOrEqualTo(amount));
      expect(b.coins.fold(0, (sum, c) => sum + c.amount), amount);
      if (amount > 1) {
        expect(b.coins.last.startAt, greaterThan(b.coins.first.startAt));
      }
      expect(_runAll(b, 2), amount);
      expect(b.coins, isEmpty);
    }
  });

  test('coins land gradually, not all at once', () {
    final b = burst()..sendCoins(Offset.zero, const Offset(0, -300), 40);
    final steps = <int>[];
    for (var i = 0; i < 120; i++) {
      final arrived = b.update(1 / 60);
      if (arrived > 0) steps.add(arrived);
    }
    expect(steps.length, greaterThan(3));
  });

  test('a coin leaves from the sheet and ends in the wallet', () {
    final coin = CoinFlight(
      from: const Offset(100, 500),
      to: const Offset(300, 20),
      startAt: 1,
      amount: 5,
    );
    expect(coin.positionAt(1), const Offset(100, 500));
    expect(coin.positionAt(1 + CoinFlight.seconds), const Offset(300, 20));
    expect(coin.positionAt(1.1).dy, lessThan(500));
    expect(coin.flyingAt(0.5), isFalse);
    expect(coin.scaleAt(1), greaterThan(coin.scaleAt(1.6)));
  });

  test('confetti goes up, falls back down and is gone', () {
    final b = burst()
      ..throwConfetti(const Size(400, 800), const [Color(0xFFFF0000)]);
    expect(b.confetti, isNotEmpty);
    final startY = b.confetti.first.position.dy;
    _runAll(b, 0.2);
    expect(
      b.confetti.map((p) => p.position.dy).reduce(math.min),
      lessThan(startY),
    );
    _runAll(b, 3);
    expect(b.confetti, isEmpty);
    expect(b.isDone, isTrue);
    for (final piece in burst().confetti) {
      expect(piece.flip, inInclusiveRange(0, 1));
    }
  });
}
