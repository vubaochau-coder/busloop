/// The player gain for a volume percent (`0` to `100`): squared, so that
/// the slider feels even to the ear (loudness is not linear in gain).
double audioGain(int percent) {
  final p = percent.clamp(0, 100) / 100;
  return p * p;
}
