import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'play_state.dart';

/// Keeps the wallet on the HUD in step with the coins flying into it after
/// a win: the coins are counted at once, the HUD shows them as they land.
class PlayCelebration extends ChangeNotifier {
  PlayCelebration({required this.onLand});

  /// Called for every coin that reaches the wallet.
  final VoidCallback onLand;

  /// The coins on the HUD, where coins fly to.
  final GlobalKey walletKey = GlobalKey();

  /// The coins on the win sheet, where they fly from.
  final GlobalKey coinKey = GlobalKey();

  int _before = 0;
  int _landed = 0;
  bool _flying = false;

  /// Coins are about to fly in: the wallet holds [coins] until they land.
  void expect(int coins) {
    _before = coins;
    _landed = 0;
    _flying = true;
    notifyListeners();
  }

  /// [amount] coins reached the wallet.
  void land(int amount) {
    if (amount <= 0) return;
    _landed += amount;
    onLand();
    notifyListeners();
  }

  /// Every coin has landed: the wallet shows the full amount again.
  void settle() {
    if (!_flying) return;
    _flying = false;
    notifyListeners();
  }

  /// The coins the HUD shows in [state].
  int shownCoins(PlayState state) {
    final coins = state.inventory.coins;
    if (!_flying || state.phase != PlayPhase.won) return coins;
    return math.min(coins, _before + _landed);
  }
}
