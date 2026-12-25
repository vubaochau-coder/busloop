import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/game_store.dart';
import '../data/settings.dart';

/// The player's settings for the whole app (home, play, settings sheet);
/// every change is saved.
class SettingsCubit extends Cubit<Settings> {
  SettingsCubit(this._store) : super(const Settings());

  final GameStore _store;

  /// Reads the saved settings.
  Future<void> load() async => emit(await _store.settings());

  /// Turns the sound effects off, or back on at their last volume.
  Future<void> toggleSound() => _update(
    state.copyWith(
      sound: !state.sound,
      soundVolume: state.sound
          ? state.soundVolume
          : _audible(state.soundVolume, Settings.maxVolume),
    ),
  );

  /// Turns the music off, or back on at its last volume.
  Future<void> toggleMusic() => _update(
    state.copyWith(
      music: !state.music,
      musicVolume: state.music
          ? state.musicVolume
          : _audible(state.musicVolume, Settings.defaultMusicVolume),
    ),
  );

  /// Sets the volume of the sound effects; `0` turns them off. With
  /// [save] false (while a slider is dragged) only the screen follows.
  Future<void> setSoundVolume(int volume, {bool save = true}) => _update(
    state.copyWith(sound: volume > 0, soundVolume: volume),
    save: save,
  );

  /// Sets the volume of the music; `0` turns it off. With [save] false
  /// (while a slider is dragged) the music follows but nothing is saved.
  Future<void> setMusicVolume(int volume, {bool save = true}) => _update(
    state.copyWith(music: volume > 0, musicVolume: volume),
    save: save,
  );

  /// `null` follows the phone language.
  Future<void> setLanguage(String? tag) =>
      _update(state.copyWith(language: () => tag));

  /// Fixes the time of day of the scene; `null` follows the phone clock.
  Future<void> setScenePhase(String? phase) =>
      _update(state.copyWith(scenePhase: () => phase));

  /// Fixes the weather of the scene; `null` rolls it every few hours.
  Future<void> setSceneWeather(String? weather) =>
      _update(state.copyWith(sceneWeather: () => weather));

  /// Draws buses with the skin called [name] (`BusSkin`); `null` is the
  /// city bus.
  Future<void> setBusSkin(String? name) =>
      _update(state.copyWith(busSkin: () => name));

  /// Draws passengers in the skin called [name] (`PassengerSkin`); `null`
  /// is the classic look.
  Future<void> setPassengerSkin(String? name) =>
      _update(state.copyWith(passengerSkin: () => name));

  /// Shows or hides the driving effects of the buses.
  Future<void> setBusEffects(bool on) =>
      _update(state.copyWith(busEffects: on));

  /// A volume too low to hear comes back at [fallback].
  static int _audible(int volume, int fallback) =>
      volume < Settings.minAudibleVolume ? fallback : volume;

  Future<void> _update(Settings next, {bool save = true}) async {
    if (next != state) emit(next);
    if (save) await _store.saveSettings(next);
  }
}
