import 'package:busloop/l10n/app_localizations.dart';
import 'package:busloop/screens/settings/widgets/language_dialog_widget.dart';
import 'package:busloop/widgets/pixel_icon.dart';
import 'package:busloop/widgets/pixel_icon_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('only the picked language has a ticked box', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Material(child: LanguageDialogWidget(selected: 'vi')),
      ),
    );
    Finder box(PixelIcon icon) =>
        find.byWidgetPredicate((w) => w is PixelIconWidget && w.icon == icon);
    expect(box(PixelIcon.boxEmpty), findsWidgets);
    final ticked = box(PixelIcon.boxChecked);
    expect(ticked, findsOneWidget);
    expect(
      tester.getCenter(ticked).dy,
      moreOrLessEquals(
        tester.getCenter(find.text('Tiếng Việt')).dy,
        epsilon: 1,
      ),
    );
  });
}
