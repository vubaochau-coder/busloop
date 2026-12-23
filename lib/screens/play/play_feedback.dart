import '../../audio/game_sound.dart';
import '../../audio/game_sound_engine.dart';
import '../../audio/sound_player.dart';
import '../../data/settings.dart';
import '../../game/lot_cue.dart';

/// Sounds of the play screen, following the player's
/// settings at the moment they play.
class PlayFeedback {
  PlayFeedback({required Settings Function() settings, GameSoundEngine? engine})
    : _sounds = SoundPlayer(
        volume: () => settings().soundLevel,
        engine: engine,
      );

  final SoundPlayer _sounds;

  /// A moment of the scene.
  void cue(LotCue cue) {
    switch (cue) {
      case LotCue.tap:
        _sounds.play(GameSound.tap);
      case LotCue.refused:
        _sounds.play(GameSound.refused);
      case LotCue.board:
        _sounds.board();
      case LotCue.busFull:
        _sounds.play(GameSound.full);
    }
  }

  void won() {
    _sounds.play(GameSound.win);
  }

  void jammed() {
    _sounds.play(GameSound.jam);
  }

  void coins() => _sounds.play(GameSound.coin);

  /// A coin won flew into the wallet: a ding.
  void coinLanded() => _sounds.play(GameSound.coin);

  void booster() => _sounds.play(GameSound.booster);
}
