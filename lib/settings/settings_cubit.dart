import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/game_store.dart';
import '../data/settings.dart';

/// The player's settings for the whole app (home, play, settings screens);
/// every change is saved.
class SettingsCubit extends Cubit<Settings> {
  SettingsCubit(this._store) : super(const Settings());

  final GameStore _store;

  /// Reads the saved settings.
  Future<void> load() async => emit(await _store.settings());

  Future<void> toggleSound() => _update(state.copyWith(sound: !state.sound));

  Future<void> toggleHaptics() =>
      _update(state.copyWith(haptics: !state.haptics));

  /// `null` follows the phone language.
  Future<void> setLanguage(String? tag) =>
      _update(state.copyWith(language: () => tag));

  Future<void> _update(Settings next) async {
    if (next == state) return;
    emit(next);
    await _store.saveSettings(next);
  }
}
