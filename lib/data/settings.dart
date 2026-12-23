import 'package:equatable/equatable.dart';

/// The player's settings (roadmap 3.3, `busloop_settings_v1`).
final class Settings extends Equatable {
  const Settings({
    this.sound = true,
    this.soundVolume = maxVolume,
    this.music = true,
    this.musicVolume = defaultMusicVolume,
    this.haptics = true,
    this.language,
    this.scenePhase,
    this.sceneWeather,
  });

  /// Volumes are percents, `0` to [maxVolume].
  static const maxVolume = 100;

  /// The music starts quiet, under the sound effects.
  static const defaultMusicVolume = 60;

  /// Turning a sound back on below this volume brings it up to here, so
  /// that the tap is heard.
  static const minAudibleVolume = 10;

  /// Reads `{"v":1,...}`; `null` when unreadable. Sound and vibration are
  /// on when missing (saved before stage 6), the language follows the phone
  /// when missing (saved before stage 11), the music and the volumes take
  /// their defaults when missing (saved before the settings sheet), the
  /// scenery is automatic when missing or unknown. The
  /// `speed` of the loop game (1x / 2x) may still be there and is ignored.
  static Settings? fromJson(Map<String, Object?> json) {
    final sound = json['sound'] ?? true;
    final soundVolume = json['soundVolume'] ?? maxVolume;
    final music = json['music'] ?? true;
    final musicVolume = json['musicVolume'] ?? defaultMusicVolume;
    final haptics = json['haptics'] ?? true;
    final language = json['language'];
    final scenePhase = json['scenePhase'];
    final sceneWeather = json['sceneWeather'];
    if (json['v'] != 1 || sound is! bool || music is! bool) return null;
    if (haptics is! bool) return null;
    if (!_isVolume(soundVolume) || !_isVolume(musicVolume)) return null;
    if (language != null && language is! String) return null;
    return Settings(
      scenePhase: _sceneOrAuto(scenePhase, scenePhases),
      sceneWeather: _sceneOrAuto(sceneWeather, sceneWeathers),
      sound: sound,
      soundVolume: soundVolume as int,
      music: music,
      musicVolume: musicVolume as int,
      haptics: haptics,
      language: language as String?,
    );
  }

  /// The times of day and weathers the player may fix (roadmap 6.2), by
  /// name; anything else means automatic.
  static const scenePhases = ['day', 'dusk', 'night'];
  static const sceneWeathers = ['clear', 'rain', 'snow'];

  /// [value] when it is one of [names], else `null` (automatic): a choice
  /// this version does not know falls back to automatic.
  static String? _sceneOrAuto(Object? value, List<String> names) =>
      names.contains(value) ? value as String : null;

  static bool _isVolume(Object? value) =>
      value is int && value >= 0 && value <= maxVolume;

  /// Sound effects are on (taps, passengers, wins...).
  final bool sound;

  /// Volume of the sound effects, kept while they are off.
  final int soundVolume;

  /// Background music is on.
  final bool music;

  /// Volume of the music, kept while it is off.
  final int musicVolume;
  final bool haptics;

  /// The language tag picked by the player (`vi`, `zh-Hant`...); `null`
  /// follows the phone.
  final String? language;

  /// The time of day the scene is drawn in, one of [scenePhases]; `null`
  /// follows the phone clock.
  final String? scenePhase;

  /// The weather of the scene, one of [sceneWeathers]; `null` is rolled
  /// every few hours.
  final String? sceneWeather;

  /// The volume the sound effects play at: `0` when they are off.
  int get soundLevel => sound ? soundVolume : 0;

  /// The volume the music plays at: `0` when it is off.
  int get musicLevel => music ? musicVolume : 0;

  Settings copyWith({
    bool? sound,
    int? soundVolume,
    bool? music,
    int? musicVolume,
    bool? haptics,
    String? Function()? language,
    String? Function()? scenePhase,
    String? Function()? sceneWeather,
  }) => Settings(
    sound: sound ?? this.sound,
    soundVolume: soundVolume ?? this.soundVolume,
    music: music ?? this.music,
    musicVolume: musicVolume ?? this.musicVolume,
    haptics: haptics ?? this.haptics,
    language: language == null ? this.language : language(),
    scenePhase: scenePhase == null ? this.scenePhase : scenePhase(),
    sceneWeather: sceneWeather == null ? this.sceneWeather : sceneWeather(),
  );

  Map<String, Object?> toJson() => {
    'v': 1,
    'sound': sound,
    'soundVolume': soundVolume,
    'music': music,
    'musicVolume': musicVolume,
    'haptics': haptics,
    if (language != null) 'language': language,
    if (scenePhase != null) 'scenePhase': scenePhase,
    if (sceneWeather != null) 'sceneWeather': sceneWeather,
  };

  @override
  List<Object?> get props => [
    sound,
    soundVolume,
    music,
    musicVolume,
    haptics,
    language,
    scenePhase,
    sceneWeather,
  ];
}
