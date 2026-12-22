import 'package:busloop/data/inventory.dart';
import 'package:busloop/screens/play/play_celebration.dart';
import 'package:busloop/screens/play/play_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  PlayState won(int coins) => PlayState(
    phase: PlayPhase.won,
    inventory: Inventory(coins: coins),
    winCoins: 40,
  );

  test('the wallet counts won coins as they land', () {
    var dings = 0;
    final celebration = PlayCelebration(onLand: () => dings++)..expect(100);
    expect(celebration.shownCoins(won(100)), 100, reason: 'not saved yet');
    expect(celebration.shownCoins(won(140)), 100, reason: 'still flying');
    celebration.land(15);
    expect(celebration.shownCoins(won(140)), 115);
    celebration.land(25);
    expect(celebration.shownCoins(won(140)), 140);
    expect(dings, 2);
    celebration.land(0);
    expect(dings, 2, reason: 'nothing landed, no ding');
  });

  test('once settled, or out of the win, the wallet shows everything', () {
    final celebration = PlayCelebration(onLand: () {})..expect(100);
    expect(
      celebration.shownCoins(
        const PlayState(
          phase: PlayPhase.playing,
          inventory: Inventory(coins: 140),
        ),
      ),
      140,
    );
    celebration.settle();
    expect(celebration.shownCoins(won(140)), 140);
  });
}
