/// What a scenery spot shows (roadmap 6.2): grass, flowers of three
/// colors, a bush, or a butterfly flying around its spot.
enum SceneryKind {
  tuft,
  redFlower,
  yellowFlower,
  whiteFlower,
  bush,
  butterfly;

  /// Seconds each frame shows: plants sway slowly, wings flap fast.
  double get frameSeconds => this == butterfly ? 0.18 : 0.6;
}
