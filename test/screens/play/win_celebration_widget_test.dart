import 'package:busloop/data/inventory.dart';
import 'package:busloop/screens/play/play_celebration.dart';
import 'package:busloop/screens/play/play_state.dart';
import 'package:busloop/screens/play/widgets/win_burst_painter.dart';
import 'package:busloop/screens/play/widgets/win_celebration_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _screen(PlayCelebration celebration, int coins, {bool still = false}) {
  return MaterialApp(
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: still),
      child: child!,
    ),
    home: Scaffold(
      body: Column(
        children: [
          SizedBox(key: celebration.walletKey, width: 60, height: 20),
          const Spacer(),
          WinCelebrationWidget(
            coins: coins,
            celebration: celebration,
            child: SizedBox(key: celebration.coinKey, width: 80, height: 30),
          ),
        ],
      ),
    ),
  );
}

PlayState _won(PlayCelebration _, int coins) => PlayState(
  phase: PlayPhase.won,
  inventory: Inventory(coins: coins),
);

void main() {
  testWidgets('won coins fly to the wallet and land a few at a time', (
    tester,
  ) async {
    final landed = <int>[];
    final celebration = PlayCelebration(onLand: () => landed.add(0))..expect(0);
    var shown = 0;
    celebration.addListener(
      () => shown = celebration.shownCoins(_won(celebration, 40)),
    );
    await tester.pumpWidget(_screen(celebration, 40));
    expect(find.byType(CustomPaint), findsWidgets);
    expect(
      find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is WinBurstPainter,
      ),
      findsOneWidget,
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(shown, 0, reason: 'coins wait for the sheet to slide in');
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(shown, 40);
    expect(landed.length, greaterThan(3));
  });

  testWidgets('doubled coins fly in too', (tester) async {
    final celebration = PlayCelebration(onLand: () {})..expect(0);
    await tester.pumpWidget(_screen(celebration, 40));
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    celebration.expect(40);
    await tester.pumpWidget(_screen(celebration, 80));
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(celebration.shownCoins(_won(celebration, 80)), 80);
  });

  testWidgets('with animations off the coins land at once', (tester) async {
    var dings = 0;
    final celebration = PlayCelebration(onLand: () => dings++)..expect(0);
    await tester.pumpWidget(_screen(celebration, 40, still: true));
    await tester.pump(const Duration(milliseconds: 16));
    expect(dings, 1);
    expect(celebration.shownCoins(_won(celebration, 40)), 40);
    await tester.pump(const Duration(seconds: 2));
  });
}
