import 'game_sound.dart';
import 'game_sound_engine.dart';

/// Plays sounds when the player has sound on. The same sound is not
/// repeated faster than [minGap]. Passengers boarding one after the other
/// climb the scale (a combo); a pause of [comboGap] starts it again.
class SoundPlayer {
  SoundPlayer({
    required this.isEnabled,
    GameSoundEngine? engine,
    DateTime Function()? clock,
  }) : _engine = engine,
       _clock = clock ?? DateTime.now;

  static const minGap = Duration(milliseconds: 45);
  static const comboGap = Duration(milliseconds: 450);

  /// Reads the sound setting at play time.
  final bool Function() isEnabled;
  final GameSoundEngine? _engine;
  final DateTime Function() _clock;
  final _lastPlayed = <GameSound, DateTime>{};
  DateTime? _lastBoard;
  int _combo = 0;

  void play(GameSound sound) {
    final engine = _engine;
    if (engine == null || !isEnabled()) return;
    final now = _clock();
    final last = _lastPlayed[sound];
    if (last != null && now.difference(last) < minGap) return;
    _lastPlayed[sound] = now;
    engine.play(sound);
  }

  /// A passenger boarded: the next step of the combo.
  void board() {
    final now = _clock();
    final last = _lastBoard;
    final inCombo = last != null && now.difference(last) < comboGap;
    _combo = inCombo ? _combo + 1 : 0;
    _lastBoard = now;
    final steps = GameSound.boardSteps;
    play(steps[_combo < steps.length ? _combo : steps.length - 1]);
  }
}
