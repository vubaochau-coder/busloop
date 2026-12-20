import 'package:flutter/widgets.dart';

/// A UI language with its name written in that language, so players who
/// cannot read the current language can still find their own.
class AppLanguage {
  const AppLanguage(this.locale, this.nativeName);

  final Locale locale;
  final String nativeName;

  /// Code stored on the device and used in tests, e.g. `vi`, `zh_Hant`.
  String get tag => [
    locale.languageCode,
    if (locale.scriptCode != null) locale.scriptCode!,
    if (locale.countryCode != null) locale.countryCode!,
  ].join('_');
}

/// Languages shipped in the app, in the order shown in the language picker.
///
/// To add a language: add `lib/l10n/app_<code>.arb`, run `flutter gen-l10n`,
/// add it here and a `release_notes/` file (tests check that the lists
/// match).
const appLanguages = <AppLanguage>[
  AppLanguage(Locale('en'), 'English'),
  AppLanguage(Locale('vi'), 'Tiếng Việt'),
  AppLanguage(Locale('es'), 'Español'),
  AppLanguage(Locale('pt'), 'Português'),
  AppLanguage(Locale('fr'), 'Français'),
  AppLanguage(Locale('de'), 'Deutsch'),
  AppLanguage(Locale('it'), 'Italiano'),
  AppLanguage(Locale('ru'), 'Русский'),
  AppLanguage(Locale('tr'), 'Türkçe'),
  AppLanguage(Locale('id'), 'Bahasa Indonesia'),
  AppLanguage(Locale('th'), 'ไทย'),
  AppLanguage(Locale('ja'), '日本語'),
  AppLanguage(Locale('ko'), '한국어'),
  AppLanguage(Locale.fromSubtags(languageCode: 'zh'), '简体中文'),
  AppLanguage(
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
    '繁體中文',
  ),
];

/// The app language stored as [tag], or `null` when the app has none.
AppLanguage? appLanguageByTag(String? tag) {
  for (final language in appLanguages) {
    if (language.tag == tag) return language;
  }
  return null;
}

/// The language shown as current for [locale]: same tag, otherwise same
/// language code, otherwise English.
AppLanguage appLanguageOf(Locale locale) =>
    appLanguageByTag(AppLanguage(locale, '').tag) ??
    appLanguages.firstWhere(
      (l) => l.locale.languageCode == locale.languageCode,
      orElse: () => appLanguages.first,
    );

/// Picks the UI language from the device's preferred languages: the first
/// one the app supports, otherwise English.
///
/// Same as Flutter's own choice, with one addition (as in Pixel Akari):
/// a device reporting `zh_TW`, `zh_HK` or `zh_MO` without a script code
/// (common on older Android) gets Traditional Chinese, not Simplified.
Locale resolveAppLocale(List<Locale>? preferred, Iterable<Locale> supported) {
  for (final locale in preferred ?? const <Locale>[]) {
    final match = _match(locale, supported);
    if (match != null) return match;
  }
  return supported.firstWhere(
    (l) => l.languageCode == 'en',
    orElse: () => supported.first,
  );
}

const _traditionalChineseRegions = {'TW', 'HK', 'MO'};

Locale? _match(Locale locale, Iterable<Locale> supported) {
  final sameLanguage = supported
      .where((s) => s.languageCode == locale.languageCode)
      .toList();
  if (sameLanguage.isEmpty) return null;

  var script = locale.scriptCode;
  if (script == null &&
      locale.languageCode == 'zh' &&
      _traditionalChineseRegions.contains(locale.countryCode)) {
    script = 'Hant';
  }
  if (script != null) {
    for (final s in sameLanguage) {
      if (s.scriptCode == script) return s;
    }
  }
  // No match for the script: use the plain language (no script code).
  return sameLanguage.firstWhere(
    (s) => s.scriptCode == null && s.countryCode == null,
    orElse: () => sameLanguage.first,
  );
}
