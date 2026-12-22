import 'dart:math' as math;
import 'dart:ui';

import 'coin_flight.dart';
import 'confetti_piece.dart';

/// What the screen shows when a level is won: pixel confetti thrown up
/// over the arena, and coins flying from the win sheet into the wallet.
/// Only pictures: the coins are already counted (roadmap 4.8, 10).
final class WinBurst {
  WinBurst({math.Random? random}) : _random = random ?? math.Random();

  /// Seconds between two coins taking off.
  static const double coinGap = 0.07;

  /// At most this many coins fly for one amount.
  static const int maxCoins = 10;

  final math.Random _random;
  final List<ConfettiPiece> confetti = [];
  final List<CoinFlight> coins = [];

  /// Seconds since it began.
  double clock = 0;

  /// Pixels per second squared pulling the confetti down.
  double gravity = 900;

  /// Throws [count] pieces of [colors] up from two points over an area of
  /// [size], a third of the way down.
  void throwConfetti(Size size, List<Color> colors, {int count = 96}) {
    gravity = size.height * 1.4;
    for (var i = 0; i < count; i++) {
      final left = i.isEven;
      final at = Offset(size.width * (left ? 0.22 : 0.78), size.height * 0.34);
      // Up and outward, spread over about 70 degrees.
      final angle = -math.pi / 2 + (left ? -1 : 1) * _random.nextDouble() * 1.2;
      final speed = size.height * (0.45 + _random.nextDouble() * 0.5);
      confetti.add(
        ConfettiPiece(
          position: at,
          velocity: Offset(math.cos(angle), math.sin(angle)) * speed,
          color: colors[_random.nextInt(colors.length)],
          size: (3 + _random.nextInt(3)).toDouble() * 2,
          spin: 0.8 + _random.nextDouble() * 1.6,
        ),
      );
    }
  }

  /// Sends [amount] coins from [from] to [to], split over a few coins
  /// that take off one after the other.
  void sendCoins(Offset from, Offset to, int amount) {
    if (amount <= 0) return;
    final count = (amount ~/ 5).clamp(3, maxCoins).clamp(1, amount);
    final share = amount ~/ count;
    final rest = amount - share * count;
    for (var i = 0; i < count; i++) {
      coins.add(
        CoinFlight(
          from: from,
          to: to,
          startAt: clock + i * coinGap,
          amount: share + (i < rest ? 1 : 0),
        ),
      );
    }
  }

  /// Moves on by [dt] seconds; returns the coins that reached the wallet
  /// in this step.
  int update(double dt) {
    clock += dt;
    for (final piece in confetti) {
      piece.step(dt, gravity);
    }
    confetti.removeWhere((piece) => piece.age > 2.6);
    var arrived = 0;
    for (final coin in coins) {
      if (coin.landed || coin.progressAt(clock) < 1) continue;
      coin.landed = true;
      arrived += coin.amount;
    }
    coins.removeWhere((coin) => coin.landed);
    return arrived;
  }

  /// Whether nothing is left to show.
  bool get isDone => confetti.isEmpty && coins.isEmpty;
}
