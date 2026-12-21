import 'package:equatable/equatable.dart';

/// The player's settings (roadmap 3.3, `busloop_settings_v1`).
final class Settings extends Equatable {
  const Settings({this.sound = true, this.haptics = true, this.language});

  /// Reads `{"v":1,...}`; `null` when unreadable. Sound and vibration are
  /// on when missing (saved before stage 6), the language follows the phone
  /// when missing (saved before stage 11). The `speed` of the loop game
  /// (1x / 2x) may still be there and is ignored.
  static Settings? fromJson(Map<String, Object?> json) {
    final sound = json['sound'] ?? true;
    final haptics = json['haptics'] ?? true;
    final language = json['language'];
    if (json['v'] != 1 || sound is! bool || haptics is! bool) return null;
    if (language != null && language is! String) return null;
    return Settings(
      sound: sound,
      haptics: haptics,
      language: language as String?,
    );
  }

  final bool sound;
  final bool haptics;

  /// The language tag picked by the player (`vi`, `zh-Hant`...); `null`
  /// follows the phone.
  final String? language;

  Settings copyWith({
    bool? sound,
    bool? haptics,
    String? Function()? language,
  }) => Settings(
    sound: sound ?? this.sound,
    haptics: haptics ?? this.haptics,
    language: language == null ? this.language : language(),
  );

  Map<String, Object?> toJson() => {
    'v': 1,
    'sound': sound,
    'haptics': haptics,
    if (language != null) 'language': language,
  };

  @override
  List<Object?> get props => [sound, haptics, language];
}
