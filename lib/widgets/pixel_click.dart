import 'package:flutter/foundation.dart';

/// The soft "tick" of the pixel buttons, toggles and rows. The widgets
/// know no audio: `main()` sets [sound] to play it at the sound effects
/// volume; tests and builds without sound leave it `null`.
abstract final class PixelClick {
  static VoidCallback? sound;

  static void play() => sound?.call();
}
