import 'dart:io';

import 'package:busloop/app_services.dart';
import 'package:busloop/core/title_style.dart';
import 'package:busloop/data/memory_game_store.dart';
import 'package:busloop/l10n/app_localizations.dart';
import 'package:busloop/l10n/app_localizations_en.dart';
import 'package:busloop/screens/challenge/challenge_screen.dart';
import 'package:busloop/screens/challenge/cups_screen.dart';
import 'package:busloop/screens/shop/shop_screen.dart';
import 'package:busloop/widgets/pixel_sheet_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<TextStyle?> _titleOf(
  WidgetTester tester,
  Widget home,
  String title,
) async {
  await tester.pumpWidget(
    MaterialApp(
      key: UniqueKey(),
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    ),
  );
  await tester.pump();
  return tester.widget<Text>(find.text(title).first).style;
}

void main() {
  testWidgets('every screen title has the same size, in the app font', (
    tester,
  ) async {
    final l10n = AppLocalizationsEn();
    final services = AppServices(store: MemoryGameStore());
    final screens = {
      l10n.shopTitle: ShopScreen(services: services),
      l10n.challengeTitle: ChallengeScreen(services: services),
      l10n.cupsTitle: CupsScreen(services: services),
    };
    for (final MapEntry(key: title, value: screen) in screens.entries) {
      final style = await _titleOf(tester, screen, title);
      expect(style?.fontSize, TitleStyle.screen().fontSize, reason: title);
      expect(style?.fontFamily, isNull, reason: title);
    }
  });

  testWidgets('sheet titles use the sheet size, in the app font', (
    tester,
  ) async {
    const sheet = PixelSheetWidget(title: 'Win!', children: []);
    final style = await _titleOf(tester, sheet, 'Win!');
    expect(style?.fontSize, TitleStyle.sheet().fontSize);
    expect(style?.fontFamily, isNull);
  });

  test('Nunito is the only font family in the app', () {
    final families = RegExp(
      r'- family: (\S+)',
    ).allMatches(File('pubspec.yaml').readAsStringSync()).map((m) => m[1]);
    expect(families, ['Nunito']);
  });
}
