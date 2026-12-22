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
  testWidgets('Latin and Cyrillic titles use Pixel Bus Sans', (tester) async {
    for (final code in ['en', 'vi', 'ru', 'tr', 'de']) {
      final style = await _styleIn(tester, Locale(code));
      expect(style.fontFamily, TitleFont.family, reason: code);
      expect(style.fontSize, 32, reason: code);
    }
  });

  testWidgets('Japanese, Korean and Chinese titles use Fusion Pixel', (
    tester,
  ) async {
    final families = {
      const Locale('ja'): 'FusionPixelJA',
      const Locale('ko'): 'FusionPixelKO',
      const Locale('zh'): 'FusionPixelSC',
      const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'):
          'FusionPixelTC',
    };
    for (final entry in families.entries) {
      final style = await _styleIn(tester, entry.key);
      expect(style.fontFamily, entry.value, reason: '${entry.key}');
      expect(style.fontSize, 30, reason: '${entry.key}');
    }
  });

  testWidgets('Thai titles keep Nunito', (tester) async {
    final style = await _styleIn(tester, const Locale('th'));
    expect(style.fontFamily, isNull);
    expect(style.fontSize, 30);
  });
}
