import 'dart:ui';

/// A puff of exhaust smoke left behind a bus driving off, in tiles.
final class Puff {
  Puff(this.position);

  Offset position;

  /// Seconds since the puff appeared.
  double age = 0;
}
