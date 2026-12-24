import 'package:busloop/engine/commands/booster_kind.dart';
import 'package:busloop/l10n/app_localizations.dart';
import 'package:busloop/screens/play/widgets/booster_bar_widget.dart';
import 'package:busloop/widgets/pixel_digits_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _bar({
  required Map<BoosterKind, int> counts,
  int? recolorFrom,
  BoosterKind? picking,
  required List<String> log,
}) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(
    body: Align(
      alignment: Alignment.bottomCenter,
      child: BoosterBarWidget(
        countOf: (kind) => counts[kind] ?? 0,
        unlockLevelOf: (kind) =>
            kind == BoosterKind.recolor ? recolorFrom : null,
        price: 100,
        picking: picking,
        onUse: (kind) => log.add(kind.name),
        onHelp: () => log.add('help'),
      ),
    ),
  ),
);

Finder _digits(String text) =>
    find.byWidgetPredicate((w) => w is PixelDigitsWidget && w.text == text);

void main() {
  testWidgets('count, price when none left, level when locked', (tester) async {
    final log = <String>[];
    await tester.pumpWidget(
      _bar(counts: {BoosterKind.crane: 3}, recolorFrom: 7, log: log),
    );
    expect(_digits('x3'), findsOneWidget);
    expect(find.text('Level 7'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('booster-recolor')));
    await tester.tap(find.byKey(const ValueKey('booster-crane')));
    expect(log, ['crane'], reason: 'a locked booster is not pressable');

    await tester.pumpWidget(_bar(counts: const {}, log: log));
    expect(_digits('100'), findsNWidgets(2));
  });

  testWidgets('the booster picking a bus offers to cancel', (tester) async {
    final log = <String>[];
    await tester.pumpWidget(
      _bar(
        counts: {BoosterKind.crane: 2, BoosterKind.recolor: 1},
        picking: BoosterKind.crane,
        log: log,
      ),
    );
    expect(find.text('Cancel'), findsOneWidget);
    expect(_digits('x2'), findsNothing);
    await tester.tap(find.text('Cancel'));
    expect(log, ['crane']);
  });

  testWidgets('a long press on any booster, locked too, opens the help '
      'and uses nothing', (tester) async {
    final log = <String>[];
    await tester.pumpWidget(
      _bar(counts: {BoosterKind.crane: 3}, recolorFrom: 7, log: log),
    );
    expect(find.text('i'), findsNothing, reason: 'no help badge');
    await tester.longPress(find.byKey(const ValueKey('booster-crane')));
    await tester.longPress(find.byKey(const ValueKey('booster-recolor')));
    expect(log, ['help', 'help']);
  });
}
