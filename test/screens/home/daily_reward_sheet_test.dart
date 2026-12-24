import 'package:busloop/analytics/game_analytics.dart';
import 'package:busloop/app_services.dart';
import 'package:busloop/data/daily_reward.dart';
import 'package:busloop/data/memory_game_store.dart';
import 'package:busloop/data/progress.dart';
import 'package:busloop/economy/daily_rewards.dart';
import 'package:busloop/l10n/app_localizations.dart';
import 'package:busloop/screens/home/widgets/daily_reward_sheet_widget.dart';
import 'package:busloop/widgets/pixel_icon.dart';
import 'package:busloop/widgets/pixel_icon_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../analytics/game_analytics_test.dart' show RecordingSink;

void main() {
  late MemoryGameStore store;
  late RecordingSink sink;
  late AppServices services;
  bool? given;
  late List<int> landed;

  setUp(() {
    store = MemoryGameStore(
      savedProgress: const Progress(levelNumber: 4, levelsWon: 3),
    );
    sink = RecordingSink();
    services = AppServices(store: store, analytics: GameAnalytics(sink));
    given = null;
    landed = [];
  });

  Future<void> open(WidgetTester tester, {bool always = false}) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => given = await DailyRewardSheetWidget.offer(
              context,
              services,
              always: always,
              onCoinsLanded: landed.add,
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('claiming ticks day 1 off and keeps the sheet open', (
    tester,
  ) async {
    await open(tester);
    expect(find.text('Daily reward'), findsOneWidget);
    expect(find.byKey(const ValueKey('daily-day-7')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('daily-claim')));
    await tester.pumpAndSettle();
    expect(find.text('Daily reward'), findsOneWidget);
    expect(find.byKey(const ValueKey('daily-claim')), findsNothing);
    expect(find.text('Come back tomorrow for the next gift.'), findsOneWidget);
    final checks = find.byWidgetPredicate(
      (w) => w is PixelIconWidget && w.icon == PixelIcon.check,
    );
    expect(checks, findsOneWidget);
    // No wallet on screen: the coins land at once.
    expect(landed, [10]);
    await tester.tap(find.byKey(const ValueKey('daily-close')));
    await tester.pumpAndSettle();
    expect(find.text('Daily reward'), findsNothing);
    expect(given, isTrue);
    expect(store.savedInventory.coins, 10);
    expect(sink.events.single.$1, 'daily_reward');
    expect(sink.events.single.$2, {'day': 1, 'doubled': 0});
  });

  testWidgets('without ads in the build, doubling is free', (tester) async {
    store.savedDailyReward = DailyReward(
      lastDay: DailyRewards.dayOf(DateTime.now()) - 1,
      claims: 1,
    );
    await open(tester);
    await tester.tap(find.byKey(const ValueKey('daily-double')));
    await tester.pumpAndSettle();
    expect(store.savedInventory.coins, 20);
    expect(landed, [20]);
    expect(sink.events.single.$2, {'day': 2, 'doubled': 1});
  });

  testWidgets('closing the sheet keeps the prize for later', (tester) async {
    await open(tester);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(given, isFalse);
    expect(store.savedDailyReward, const DailyReward());
    expect(sink.events, isEmpty);
  });

  testWidgets('no sheet once today is claimed', (tester) async {
    store.savedDailyReward = DailyReward(
      lastDay: DailyRewards.dayOf(DateTime.now()),
      claims: 1,
    );
    await open(tester);
    expect(find.text('Daily reward'), findsNothing);
    expect(given, isFalse);
  });

  testWidgets('from its button, a claimed day still shows the round', (
    tester,
  ) async {
    store.savedDailyReward = DailyReward(
      lastDay: DailyRewards.dayOf(DateTime.now()),
      claims: 3,
    );
    await open(tester, always: true);
    expect(find.text('Daily reward'), findsOneWidget);
    expect(find.text('Come back tomorrow for the next gift.'), findsOneWidget);
    expect(find.byKey(const ValueKey('daily-claim')), findsNothing);
    final checks = find.byWidgetPredicate(
      (w) => w is PixelIconWidget && w.icon == PixelIcon.check,
    );
    expect(checks, findsNWidgets(3));
    await tester.tap(find.byKey(const ValueKey('daily-close')));
    await tester.pumpAndSettle();
    expect(given, isFalse);
    expect(store.savedDailyReward.claims, 3);
  });

  testWidgets('coins fly to the wallet and land there', (tester) async {
    final wallet = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Column(
            children: [
              SizedBox(key: wallet, width: 80, height: 30),
              TextButton(
                onPressed: () => DailyRewardSheetWidget.offer(
                  context,
                  services,
                  walletKey: wallet,
                  onCoinsLanded: landed.add,
                ),
                child: const Text('open'),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('daily-claim')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(landed, isEmpty, reason: 'still in the air');
    await tester.pumpAndSettle();
    expect(landed.fold(0, (a, b) => a + b), 10);
    expect(landed.length, greaterThan(1));
  });
}
