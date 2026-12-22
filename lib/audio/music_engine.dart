/// Where the background music really plays; separate so tests need no
/// audio plugin. Calls are made in order and never throw.
abstract interface class MusicEngine {
  /// Starts or resumes the loop, fading in to [gain] (`0` to `1`).
  void play(double gain);

  /// Changes the gain of the playing loop.
  void setGain(double gain);

  /// Pauses the loop where it is.
  void pause();

  void dispose();
}
