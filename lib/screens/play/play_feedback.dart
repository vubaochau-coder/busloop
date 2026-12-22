import '../../audio/app_haptics.dart';
import '../../audio/game_sound.dart';
import '../../audio/game_sound_engine.dart';
import '../../audio/sound_player.dart';
import '../../data/settings.dart';
import '../../game/lot_cue.dart';

/// Sounds and vibrations of the play screen, following the player's
/// settings at the moment they play.
class PlayFeedback {
  PlayFeedback({required Settings Function() settings, GameSoundEngine? engine})
    : _sounds = SoundPlayer(
        volume: () => settings().soundLevel,
        engine: engine,
      ),
      _haptics = AppHaptics(isEnabled: () => settings().haptics);

  final SoundPlayer _sounds;
  final AppHaptics _haptics;

  /// A moment of the scene.
  void cue(LotCue cue) {
    switch (cue) {
      case LotCue.tap:
        _sounds.play(GameSound.tap);
        _haptics.tap();
      case LotCue.refused:
        _sounds.play(GameSound.refused);
        _haptics.knock();
      case LotCue.board:
        _sounds.board();
        _haptics.tick();
      case LotCue.busFull:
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

  /// A coin won flew into the wallet: a ding and a light tick.
  void coinLanded() {
    _sounds.play(GameSound.coin);
    _haptics.tick();
  }

  void booster() => _sounds.play(GameSound.booster);
}
