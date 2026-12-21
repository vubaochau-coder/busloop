import 'package:flutter/widgets.dart';

/// The pixel font of big titles (roadmap 6.3): the game name, "Win!",
/// "Jam!". Handjet has Vietnamese, Cyrillic and Turkish letters; scripts it
/// lacks (Japanese, Korean, Chinese, Thai) keep Nunito. Everything else in
/// the app is Nunito.
abstract final class TitleFont {
  static const family = 'Handjet';

  static const _nunitoLanguages = {'ja', 'ko', 'zh', 'th'};

  /// A title of [size] in the language of [context]. Handjet is narrow, so
  /// Nunito titles are drawn a little smaller to take the same room.
  static TextStyle of(
    BuildContext context, {
    required double size,
    Color? color,
  }) {
    final language = Localizations.localeOf(context).languageCode;
    if (_nunitoLanguages.contains(language)) {
      return TextStyle(
        fontSize: size * 0.75,
        fontWeight: FontWeight.w900,
        color: color,
        height: 1.15,
      );
    }
    return TextStyle(
      fontFamily: family,
      fontSize: size,
      fontWeight: FontWeight.w700,
      color: color,
      height: 1.05,
    );
  }
}
