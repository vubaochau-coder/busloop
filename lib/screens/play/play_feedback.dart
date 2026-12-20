import '../../audio/app_haptics.dart';
import '../../audio/game_sound.dart';
import '../../audio/game_sound_engine.dart';
import '../../audio/sound_player.dart';
import '../../data/settings.dart';
import '../../game/arena_cue.dart';

/// Sounds and vibrations of the play screen, following the player's
/// settings at the moment they play.
class PlayFeedback {
  PlayFeedback({required Settings Function() settings, GameSoundEngine? engine})
    : _sounds = SoundPlayer(isEnabled: () => settings().sound, engine: engine),
      _haptics = AppHaptics(isEnabled: () => settings().haptics);

  final SoundPlayer _sounds;
  final AppHaptics _haptics;

  /// A moment of the arena.
  void cue(ArenaCue cue) {
    switch (cue) {
      case ArenaCue.tap:
        _sounds.play(GameSound.tap);
        _haptics.tap();
      case ArenaCue.refused:
        _sounds.play(GameSound.refused);
        _haptics.knock();
      case ArenaCue.board:
        _sounds.board();
      case ArenaCue.busFull:
        _sounds.play(GameSound.full);
        _haptics.tap();
    }
  }

  void won() {
    _sounds.play(GameSound.win);
    _haptics.heavy();
  }

  void jammed() {
    _sounds.play(GameSound.jam);
    _haptics.heavy();
  }

  void coins() => _sounds.play(GameSound.coin);

  void booster() => _sounds.play(GameSound.booster);
}
