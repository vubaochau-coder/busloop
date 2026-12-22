import 'game_sound.dart';

/// Where sounds are really played; separate so tests need no audio plugin.
abstract interface class GameSoundEngine {
  /// Plays [sound] at [gain] (`0` to `1`, see `audioGain`).
  void play(GameSound sound, {double gain = 1});

  void dispose();
}
