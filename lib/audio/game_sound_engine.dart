import 'game_sound.dart';

/// Where sounds are really played; separate so tests need no audio plugin.
abstract interface class GameSoundEngine {
  void play(GameSound sound);

  void dispose();
}
