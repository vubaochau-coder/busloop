import '../../engine/model/bus.dart';
import '../../engine/model/lot.dart';
import 'scene_effects.dart';

/// When each hidden bus shows its color on screen (roadmap 4.11). The
/// engine shows it as soon as the bus in its way leaves the lot; the
/// screen waits for that bus to set off, then the hidden bus sparkles and
/// bounces into its color.
final class HiddenBuses {
  /// Pause between the blocking bus setting off and the hidden bus
  /// showing its color, in seconds.
  static const double delay = 0.18;

  final Map<int, double> _shownAt = {};

  /// Whether [bus] of [lot] is drawn gray with a `?` at scene time [now].
  bool isHidden(Bus bus, Lot lot, double now) =>
      lot.isHidden(bus) || now < (_shownAt[bus.id] ?? -1);

  /// [revealed] show their color once the bus in their way sets off at
  /// [launch].
  void reveal(List<Bus> revealed, double launch, SceneEffects effects) {
    final at = launch + delay;
    for (final bus in revealed) {
      _shownAt[bus.id] = at;
      effects
        ..sparkle(bus.id, at)
        ..bounce(bus.id, at, strength: 1.5, seconds: 0.45);
    }
  }
}
