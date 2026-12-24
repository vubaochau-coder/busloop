import 'package:busloop/l10n/app_localizations.dart';
import 'package:busloop/screens/home/widgets/daily_reward_button_widget.dart';
import 'package:busloop/widgets/pixel_button_widget.dart';
import 'package:busloop/widgets/pixel_click.dart';
import 'package:busloop/widgets/pixel_toggle_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() => PixelClick.sound = null);

  testWidgets('buttons and toggles tick, disabled buttons do not', (
    tester,
  ) async {
    var ticks = 0;
    var pressed = 0;
    PixelClick.sound = () => ticks++;
    await tester.pumpWidget(
      MaterialApp(
        home: Column(
          children: [
            PixelButtonWidget(label: 'Go', onPressed: () => pressed++),
            const PixelButtonWidget(label: 'Off', onPressed: null),
            PixelToggleWidget(value: true, onChanged: (_) => pressed++),
          ],
        ),
      ),
    );
    await tester.tap(find.text('Go'));
    await tester.tap(find.text('Off'));
    await tester.tap(find.byType(PixelToggleWidget));
    expect(pressed, 2);
    expect(ticks, 2);
  });

  testWidgets('the daily reward gift on the home screen ticks', (tester) async {
    var ticks = 0;
    var opened = 0;
    PixelClick.sound = () => ticks++;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Center(
          child: DailyRewardButtonWidget(
            ready: true,
            onPressed: () => opened++,
          ),
        ),
      ),
    );
    await tester.tap(find.byType(DailyRewardButtonWidget));
    expect(opened, 1);
    expect(ticks, 1);
  });
}
