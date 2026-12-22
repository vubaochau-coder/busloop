import 'package:flutter/widgets.dart';

/// The pixel font of big titles (roadmap 6.3): sheet titles, "Win!",
/// "Jam!". Pixel Bus Sans (Pixelify Sans with Vietnamese added) covers the
/// Latin and Cyrillic languages; Japanese, Korean and Chinese use a cut of
/// Fusion Pixel; Thai has no pixel font and keeps Nunito. Everything else in
/// the app is Nunito.
abstract final class TitleFont {
  static const family = 'PixelBusSans';

  static const _cjkFamilies = {
    'ja': 'FusionPixelJA',
    'ko': 'FusionPixelKO',
    'zh': 'FusionPixelSC',
  };

  /// A title of [size] in the language of [context]. Pixel Bus Sans is
  /// wide and CJK letters are square, so both are drawn smaller than [size]
  /// to take about the room the old narrow font took.
  static TextStyle of(
    BuildContext context, {
    required double size,
    Color? color,
  }) {
    final locale = Localizations.localeOf(context);
    final language = locale.languageCode;
    if (language == 'th') {
      return TextStyle(
        fontSize: size * 0.75,
        fontWeight: FontWeight.w900,
        color: color,
        height: 1.15,
      );
    }
    final cjk = _cjkFamily(locale);
    if (cjk != null) {
      return TextStyle(
        fontFamily: cjk,
        fontSize: size * 0.75,
        fontWeight: FontWeight.w400,
        color: color,
        height: 1.2,
      );
    }
    return TextStyle(
      fontFamily: family,
      fontFamilyFallback: const ['Nunito'],
      fontSize: size * 0.8,
      fontWeight: FontWeight.w700,
      color: color,
      height: 1.2,
    );
  }

  static String? _cjkFamily(Locale locale) {
    final language = locale.languageCode;
    // Same rule as lookupAppLocalizations: the script picks the strings.
    if (language == 'zh' && locale.scriptCode == 'Hant') return 'FusionPixelTC';
    return _cjkFamilies[language];
  }
}
