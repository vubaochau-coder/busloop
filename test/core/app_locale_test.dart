import 'dart:convert';
import 'dart:io';

import 'package:busloop/core/app_locale.dart';
import 'package:busloop/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const supported = AppLocalizations.supportedLocales;

  group('resolveAppLocale', () {
    Locale resolve(List<Locale>? preferred) =>
        resolveAppLocale(preferred, supported);

    test('picks the first device language the app has', () {
      expect(
        resolve(const [Locale('sw'), Locale('vi', 'VN')]),
        const Locale('vi'),
      );
      expect(resolve(const [Locale('en', 'GB')]), const Locale('en'));
    });

    test('falls back to English', () {
      expect(resolve(const [Locale('sw')]), const Locale('en'));
      expect(resolve(const []), const Locale('en'));
      expect(resolve(null), const Locale('en'));
    });
  });

  group('Chinese', () {
    const simplified = Locale.fromSubtags(languageCode: 'zh');
    const traditional = Locale.fromSubtags(
      languageCode: 'zh',
      scriptCode: 'Hant',
    );
    Locale resolve(Locale device) => resolveAppLocale([device], supported);

    test('Taiwan, Hong Kong and Macau without a script get Traditional', () {
      for (final region in ['TW', 'HK', 'MO']) {
        expect(resolve(Locale('zh', region)), traditional, reason: region);
      }
    });

    test('mainland and explicit scripts', () {
      expect(resolve(const Locale('zh', 'CN')), simplified);
      expect(
        resolve(
          const Locale.fromSubtags(
            languageCode: 'zh',
            scriptCode: 'Hans',
            countryCode: 'HK',
          ),
        ),
        simplified,
      );
      expect(
        resolve(
          const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
        ),
        traditional,
      );
    });
  });

  test('stored tags map back to the right language', () {
    expect(appLanguageByTag('zh_Hant')?.nativeName, '繁體中文');
    expect(appLanguageByTag('ja')?.locale, const Locale('ja'));
    expect(appLanguageByTag('xx'), isNull);
    expect(appLanguageByTag(null), isNull);
    expect(
      appLanguageOf(
        const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
      ).nativeName,
      '繁體中文',
    );
    expect(appLanguageOf(const Locale('pt', 'BR')).nativeName, 'Português');
  });

  test('every generated locale is in the language list and vice versa', () {
    String tag(Locale l) => AppLanguage(l, '').tag;
    expect(appLanguages.map((l) => l.tag).toSet(), supported.map(tag).toSet());
  });

  test('every app language has release notes for Google Play', () {
    const playCodes = {
      'en': 'en-US',
      'vi': 'vi',
      'es': 'es-ES',
      'pt': 'pt-BR',
      'fr': 'fr-FR',
      'de': 'de-DE',
      'it': 'it-IT',
      'ru': 'ru-RU',
      'tr': 'tr-TR',
      'id': 'id',
      'th': 'th',
      'ja': 'ja-JP',
      'ko': 'ko-KR',
      'zh': 'zh-CN',
      'zh_Hant': 'zh-TW',
    };
    expect(playCodes.keys.toSet(), appLanguages.map((l) => l.tag).toSet());
    for (final code in playCodes.values) {
      expect(
        File('release_notes/$code.txt').existsSync(),
        isTrue,
        reason: code,
      );
    }
  });

  test('every .arb file has the same messages and placeholders as English', () {
    Map<String, dynamic> read(File f) =>
        jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
    Set<String> placeholders(String s) =>
        RegExp(r'\{(\w+)\}').allMatches(s).map((m) => m.group(1)!).toSet();

    final en = read(File('lib/l10n/app_en.arb'));
    final keys = en.keys.where((k) => !k.startsWith('@')).toSet();
    final files = Directory(
      'lib/l10n',
    ).listSync().whereType<File>().where((f) => f.path.endsWith('.arb'));
    expect(files.length, appLanguages.length);

    for (final file in files) {
      final arb = read(file);
      final name = file.uri.pathSegments.last;
      expect(
        arb.keys.where((k) => !k.startsWith('@')).toSet(),
        keys,
        reason: '$name: messages differ from app_en.arb',
      );
      for (final key in keys) {
        final value = arb[key] as String;
        expect(value.trim(), isNotEmpty, reason: '$name: $key is empty');
        expect(
          placeholders(value),
          placeholders(en[key] as String),
          reason: '$name: $key placeholders differ',
        );
      }
    }
  });
}
