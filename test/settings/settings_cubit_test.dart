import 'package:busloop/data/memory_game_store.dart';
import 'package:busloop/data/settings.dart';
import 'package:busloop/settings/settings_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('settings load, change and are saved', () async {
    final store = MemoryGameStore();
    final cubit = SettingsCubit(store);
    await cubit.load();
    expect(cubit.state, const Settings());
    await cubit.toggleSound();
    await cubit.toggleHaptics();
    await cubit.setLanguage('vi');
    const saved = Settings(sound: false, haptics: false, language: 'vi');
    expect(cubit.state, saved);
    expect(store.savedSettings, saved);
    await cubit.setLanguage(null);
    expect(store.savedSettings.language, isNull);
    final again = SettingsCubit(store);
    await again.load();
    expect(again.state, const Settings(sound: false, haptics: false));
  });
  test('the icon turns a sound off and back on at its volume', () async {
    final store = MemoryGameStore();
    final cubit = SettingsCubit(store);
    await cubit.setMusicVolume(40);
    await cubit.toggleMusic();
    expect(cubit.state.musicLevel, 0);
    expect(store.savedSettings.music, isFalse);
    await cubit.toggleMusic();
    expect(cubit.state.musicLevel, 40);
    await cubit.setSoundVolume(70);
    await cubit.toggleSound();
    await cubit.toggleSound();
    expect(cubit.state.soundLevel, 70);
  });

  test('a slider at 0 turns the sound off; the icon brings it back', () async {
    final cubit = SettingsCubit(MemoryGameStore());
    await cubit.setMusicVolume(0);
    expect(cubit.state.music, isFalse);
    await cubit.toggleMusic();
    expect(cubit.state.musicLevel, Settings.defaultMusicVolume);
    await cubit.setSoundVolume(0);
    expect(cubit.state.sound, isFalse);
    await cubit.toggleSound();
    expect(cubit.state.soundLevel, Settings.maxVolume);
  });

  test('dragging a slider is saved only once let go', () async {
    final store = MemoryGameStore();
    final cubit = SettingsCubit(store);
    await cubit.setMusicVolume(30, save: false);
    expect(cubit.state.musicVolume, 30);
    expect(store.savedSettings.musicVolume, Settings.defaultMusicVolume);
    await cubit.setMusicVolume(30);
    expect(store.savedSettings.musicVolume, 30);
  });
}
