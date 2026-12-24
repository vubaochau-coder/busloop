import 'package:busloop/l10n/app_localizations.dart';
import 'package:busloop/screens/play/widgets/win_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: child),
);

void main() {
  testWidgets('the win sheet: double and next side by side, home below', (
    tester,
  ) async {
    final tapped = <String>[];
    await tester.pumpWidget(
      _app(
        WinWidget(
          coins: 40,
          canDouble: true,
          onDouble: () => tapped.add('double'),
          onNext: () => tapped.add('next'),
          onHome: () => tapped.add('home'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final double = tester.getRect(find.byKey(const ValueKey('win-double')));
    final next = tester.getRect(find.byKey(const ValueKey('win-next')));
    final home = tester.getRect(find.byKey(const ValueKey('win-home')));
    expect(double.top, next.top);
    expect(double.right, lessThan(next.left));
    expect(home.top, greaterThan(next.bottom));
    for (final key in ['win-double', 'win-next', 'win-home']) {
      await tester.tap(find.byKey(ValueKey(key)));
    }
    expect(tapped, ['double', 'next', 'home']);
  });

  testWidgets('once doubled, next fills the row', (tester) async {
    await tester.pumpWidget(
      _app(
        WinWidget(
          coins: 80,
          canDouble: false,
          onDouble: () {},
          onNext: () {},
          onHome: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('win-double')), findsNothing);
    final next = tester.getRect(find.byKey(const ValueKey('win-next')));
    expect(next.width, greaterThan(700));
  });

  testWidgets('after a daily challenge: back to the calendar, no next', (
    tester,
  ) async {
    final tapped = <String>[];
    await tester.pumpWidget(
      _app(
        WinWidget(
          coins: 20,
          canDouble: true,
          challenge: true,
          onDouble: () {},
          onNext: () => tapped.add('next'),
          onHome: () => tapped.add('calendar'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('win-next')), findsNothing);
    expect(find.byKey(const ValueKey('win-home')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('win-calendar')));
    expect(tapped, ['calendar']);
  });
}
