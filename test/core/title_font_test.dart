import 'package:busloop/core/title_font.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Future<TextStyle> _styleIn(WidgetTester tester, Locale locale) async {
  late TextStyle style;
  await tester.pumpWidget(
    Localizations(
      locale: locale,
      delegates: const [DefaultWidgetsLocalizations.delegate],
      child: Builder(
        builder: (context) {
          style = TitleFont.of(context, size: 40);
          return const SizedBox();
        },
      ),
    ),
  );
  return style;
}

void main() {
  testWidgets('titles use the pixel font where it has the letters', (
    tester,
  ) async {
    for (final code in ['en', 'vi', 'ru', 'tr', 'de']) {
      final style = await _styleIn(tester, Locale(code));
      expect(style.fontFamily, TitleFont.family, reason: code);
      expect(style.fontSize, 40);
    }
  });

  testWidgets('Japanese, Korean, Chinese and Thai titles keep Nunito', (
    tester,
  ) async {
    for (final code in ['ja', 'ko', 'zh', 'th']) {
      final style = await _styleIn(tester, Locale(code));
      expect(style.fontFamily, isNull, reason: code);
      expect(style.fontSize, 30);
    }
  });
}
