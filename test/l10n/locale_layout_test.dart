import 'package:busloop/economy/wallet.dart';
import 'package:busloop/app_services.dart';
import 'package:busloop/core/app_locale.dart';
import 'package:busloop/data/memory_game_store.dart';
import 'package:busloop/ads/no_ad_service.dart';
import 'package:busloop/data/progress.dart';
import 'package:busloop/economy/daily_rewards.dart';
import 'package:busloop/economy/economy_config.dart';
import 'package:busloop/engine/commands/booster_kind.dart';
import 'package:busloop/l10n/app_localizations.dart';
import 'package:busloop/main.dart';
import 'package:busloop/screens/home/home_screen.dart';
import 'package:busloop/screens/home/widgets/daily_reward_sheet_widget.dart';
import 'package:busloop/screens/play/widgets/hud_widget.dart';
import 'package:busloop/screens/settings/settings_sheet_widget.dart';
import 'package:busloop/screens/shop/shop_screen.dart';
import 'package:busloop/screens/update/update_ready_sheet_widget.dart';
import 'package:busloop/screens/play/widgets/jam_widget.dart';
import 'package:busloop/screens/play/widgets/unlock_widget.dart';
import 'package:busloop/screens/play/widgets/win_widget.dart';
import 'package:busloop/widgets/pixel_icon.dart';
import 'package:busloop/widgets/pixel_icon_widget.dart';
import 'package:busloop/widgets/pixel_toggle_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import '../widget_test.dart' show pumpHome, pumpUntil;

Widget _card(Locale locale, Widget child) => MaterialApp(
  locale: locale,
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: child),
);

void _noop() {}

/// Builds the play screen and its cards in every language on a small phone
/// (360 × 640), so translated text that overflows fails the test.
void main() {
  for (final language in appLanguages) {
    testWidgets('${language.tag}: home, settings and play fit on 360×640', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(360, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final store = MemoryGameStore(
        savedProgress: const Progress(levelNumber: 8),
      );
      await tester.pumpWidget(
        BusLoopApp(
          services: AppServices(store: store),
          locale: language.locale,
        ),
      );
      final play = find.byKey(const ValueKey('home-play'));
      await pumpUntil(tester, find.byType(HomeScreen));
      await tester.pump();
      expect(tester.takeException(), isNull);
      await tester.tap(
        find.byWidgetPredicate(
          (w) => w is PixelIconWidget && w.icon == PixelIcon.settings,
        ),
      );
      await pumpHome(tester);
      expect(find.byType(SettingsSheetWidget), findsOneWidget);
      expect(tester.takeException(), isNull);
      final effects = find.byKey(const ValueKey('settings-bus-effects'));
      await tester.tap(effects);
      await tester.pump();
      expect(store.savedSettings.busEffects, isFalse);
      await tester.tap(
        find.descendant(of: effects, matching: find.byType(PixelToggleWidget)),
      );
      await tester.pump();
      expect(store.savedSettings.busEffects, isTrue, reason: 'one flip');
      await tester.tap(find.byKey(const ValueKey('settings-scenery')));
      await pumpHome(tester);
      await tester.tap(find.byKey(const ValueKey('scenery-time-dusk')));
      await tester.tap(find.byKey(const ValueKey('scenery-weather-clear')));
      await tester.pump();
      expect(tester.takeException(), isNull);
      await tester.tap(find.byKey(const ValueKey('scenery-done')));
      await pumpHome(tester);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byKey(const ValueKey('settings-done')));
      await pumpHome(tester);
      // The level loads with real file reads: start it outside the fake clock.
      await tester.runAsync(() => tester.tap(play));
      await pumpUntil(tester, find.byType(HudWidget, skipOffstage: false));
      expect(find.byType(HudWidget), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byKey(const ValueKey('hud-settings')));
      await pumpHome(tester);
      expect(find.byType(SettingsSheetWidget), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('${language.tag}: cards fit on 360×640', (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      for (final card in [
        const JamWidget(
          canRevive: true,
          bayCount: 6,
          adAvailable: false,
          revivePrice: 300,
          coins: 1200,
          onReviveAd: _noop,
          onReviveCoins: _noop,
          onRestart: _noop,
        ),
        const WinWidget(
          coins: 40,
          canDouble: true,
          onDouble: _noop,
          onNext: _noop,
          onHome: _noop,
        ),
        for (final kind in BoosterKind.values)
          UnlockWidget(kind: kind, gift: 2, onDone: _noop),
        for (final (claimed, canClaim) in [(0, true), (6, true), (7, false)])
          DailyRewardSheetWidget(
            rewards: DailyRewards(
              store: MemoryGameStore(),
              wallet: Wallet(MemoryGameStore()),
              economy: const EconomyConfig(),
            ),
            ads: NoAdService(),
            claimed: claimed,
            canClaim: canClaim,
          ),
        const UpdateReadySheetWidget(onRestart: _noop, onLater: _noop),
        ShopScreen(services: AppServices(store: MemoryGameStore())),
      ]) {
        await tester.pumpWidget(_card(language.locale, card));
        expect(tester.takeException(), isNull);
      }
    });
  }
}
