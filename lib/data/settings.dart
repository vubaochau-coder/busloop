import 'package:equatable/equatable.dart';

/// The player's settings (roadmap 3.3, `busloop_settings_v1`).
final class Settings extends Equatable {
  const Settings({
    this.sound = true,
    this.soundVolume = maxVolume,
    this.music = true,
    this.musicVolume = defaultMusicVolume,
    this.language,
    this.scenePhase,
    this.sceneWeather,
    this.busSkin,
    this.passengerSkin,
    this.busEffects = true,
  });

  /// Volumes are percents, `0` to [maxVolume].
  static const maxVolume = 100;

  /// The music starts quiet, under the sound effects.
  static const defaultMusicVolume = 60;

  /// Turning a sound back on below this volume brings it up to here, so
  /// that the tap is heard.
  static const minAudibleVolume = 10;

  /// Reads `{"v":1,...}`; `null` when unreadable. Sound is on when
  /// missing (saved before stage 6), the language follows the phone when
  /// missing (saved before stage 11), the music and the volumes take their
  /// defaults when missing (saved before the settings sheet), the scenery
  /// is automatic when missing or unknown, the bus skin is the city bus
  /// and the passenger skin the classic look when missing,
  /// the driving effects are on when missing. The `speed` of the loop game
  /// (1x / 2x) and `haptics` (vibration, removed 2026-12-23) may still be
  /// there and are ignored.
  static Settings? fromJson(Map<String, Object?> json) {
    final sound = json['sound'] ?? true;
    final soundVolume = json['soundVolume'] ?? maxVolume;
    final music = json['music'] ?? true;
    final musicVolume = json['musicVolume'] ?? defaultMusicVolume;
    final language = json['language'];
    final scenePhase = json['scenePhase'];
    final sceneWeather = json['sceneWeather'];
    final busSkin = json['busSkin'];
    final passengerSkin = json['passengerSkin'];
    final busEffects = json['busEffects'];
    if (json['v'] != 1 || sound is! bool || music is! bool) return null;
    if (!_isVolume(soundVolume) || !_isVolume(musicVolume)) return null;
    if (language != null && language is! String) return null;
    return Settings(
      scenePhase: _sceneOrAuto(scenePhase, scenePhases),
      sceneWeather: _sceneOrAuto(sceneWeather, sceneWeathers),
      sound: sound,
      soundVolume: soundVolume as int,
      music: music,
      musicVolume: musicVolume as int,
      language: language as String?,
      busSkin: busSkin is String ? busSkin : null,
      passengerSkin: passengerSkin is String ? passengerSkin : null,
      busEffects: busEffects is bool ? busEffects : true,
    );
  }

  /// The times of day and weathers the player may fix (roadmap 6.2), by
  /// name; anything else means automatic.
  static const scenePhases = ['day', 'dusk', 'night'];
  static const sceneWeathers = ['clear', 'snow'];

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

  /// The language tag picked by the player (`vi`, `zh-Hant`...); `null`
  /// follows the phone.
  final String? language;

  /// The time of day the scene is drawn in, one of [scenePhases]; `null`
  /// follows the phone clock.
  final String? scenePhase;

  /// The weather of the scene, one of [sceneWeathers]; `null` is rolled
  /// every few hours.
  final String? sceneWeather;

  /// The name of the bus skin picked in the shop (`BusSkin`); `null` is
  /// the city bus. A skin not owned or not known draws the city bus.
  final String? busSkin;

  /// The name of the passenger skin picked in the shop (`PassengerSkin`);
  /// `null` is the classic look. A skin not owned or not known draws the
  /// classic look.
  final String? passengerSkin;

  /// Buses show the driving effects of their skin: headlights, flames,
  /// dust and tire marks (roadmap 10).
  final bool busEffects;

  /// The volume the sound effects play at: `0` when they are off.
  int get soundLevel => sound ? soundVolume : 0;

  /// The volume the music plays at: `0` when it is off.
  int get musicLevel => music ? musicVolume : 0;

  Settings copyWith({
    bool? sound,
    int? soundVolume,
    bool? music,
    int? musicVolume,
    String? Function()? language,
    String? Function()? scenePhase,
    String? Function()? sceneWeather,
    String? Function()? busSkin,
    String? Function()? passengerSkin,
    bool? busEffects,
  }) => Settings(
    sound: sound ?? this.sound,
    soundVolume: soundVolume ?? this.soundVolume,
    music: music ?? this.music,
    musicVolume: musicVolume ?? this.musicVolume,
    language: language == null ? this.language : language(),
    scenePhase: scenePhase == null ? this.scenePhase : scenePhase(),
    sceneWeather: sceneWeather == null ? this.sceneWeather : sceneWeather(),
    busSkin: busSkin == null ? this.busSkin : busSkin(),
    passengerSkin: passengerSkin == null ? this.passengerSkin : passengerSkin(),
    busEffects: busEffects ?? this.busEffects,
  );

  Map<String, Object?> toJson() => {
    'v': 1,
    'sound': sound,
    'soundVolume': soundVolume,
    'music': music,
    'musicVolume': musicVolume,
    if (language != null) 'language': language,
    if (scenePhase != null) 'scenePhase': scenePhase,
    if (sceneWeather != null) 'sceneWeather': sceneWeather,
    if (busSkin != null) 'busSkin': busSkin,
    if (passengerSkin != null) 'passengerSkin': passengerSkin,
    'busEffects': busEffects,
  };

  @override
  List<Object?> get props => [
    sound,
    soundVolume,
    music,
    musicVolume,
    language,
    scenePhase,
    sceneWeather,
    busSkin,
    passengerSkin,
    busEffects,
  ];
}
