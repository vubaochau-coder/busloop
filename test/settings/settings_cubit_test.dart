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
}
