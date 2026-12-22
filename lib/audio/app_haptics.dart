import 'package:flutter/services.dart';

/// Vibrations of the game, when the player has them on.
class AppHaptics {
  AppHaptics({required this.isEnabled});

  /// Reads the vibration setting at the time of the vibration.
  final bool Function() isEnabled;

  /// A bus leaves the depot.
  void tap() {
    if (isEnabled()) HapticFeedback.lightImpact();
  }

  /// A passenger lands on a bus: the lightest tick.
  void tick() {
    if (isEnabled()) HapticFeedback.selectionClick();
  }

  /// A refused tap, a full bus: a firmer knock.
  void knock() {
    if (isEnabled()) HapticFeedback.mediumImpact();
  }

  /// The level is jammed or won.
  void heavy() {
    if (isEnabled()) HapticFeedback.heavyImpact();
  }
}
