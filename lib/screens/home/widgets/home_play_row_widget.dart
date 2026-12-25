import 'package:flutter/material.dart';

import '../../../core/l10n_ext.dart';
import '../../../widgets/pixel_badge_dot_widget.dart';
import '../../../widgets/pixel_button_variant.dart';
import '../../../widgets/pixel_button_widget.dart';
import '../../../widgets/pixel_icon.dart';
import '../../../widgets/pixel_icon_button_widget.dart';
import '../../../widgets/pixel_icon_widget.dart';
import '../../../widgets/pixel_toast_widget.dart';

/// The big "Play · Level N" button and a square calendar button beside it
/// (roadmap 9): blue once the daily challenge is open, with a red dot while
/// today's challenge is still to solve; grey with a padlock before, saying
/// at which level it opens when tapped.
class HomePlayRowWidget extends StatelessWidget {
  const HomePlayRowWidget({
    super.key,
    required this.levelNumber,
    required this.onPlay,
    required this.challengeDot,
    required this.challengeLevel,
    required this.onChallenge,
  });

  /// The level to play; `null` while loading (the button waits).
  final int? levelNumber;
  final VoidCallback onPlay;

  /// Whether today's challenge is still to solve; `null` while the
  /// challenge is locked (the calendar button greys out).
  final bool? challengeDot;

  /// The level that opens the challenge, told on the locked button.
  final int challengeLevel;
  final VoidCallback onChallenge;

  /// Height of the Play button; the calendar button matches it.
  static const double height = 68;

  @override
  Widget build(BuildContext context) {
    final levelNumber = this.levelNumber;
    final play = PixelButtonWidget(
      key: const ValueKey('home-play'),
      height: height,
      fontSize: 22,
      icon: const Icon(Icons.play_arrow_rounded),
      onPressed: levelNumber == null ? null : onPlay,
      label: context.l10n.homePlay(levelNumber ?? 1),
    );
    return Row(
      children: [
        Expanded(child: play),
        const SizedBox(width: 12),
        _calendar(context),
      ],
    );
  }

  Widget _calendar(BuildContext context) {
    final dot = challengeDot;
    final open = dot != null;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Opacity(
          opacity: open ? 1 : 0.55,
          child: PixelIconButtonWidget(
            key: const ValueKey('home-challenge'),
            icon: PixelIcon.calendar,
            tooltip: context.l10n.challengeTitle,
            variant: open
                ? PixelButtonVariant.secondary
                : PixelButtonVariant.neutral,
            size: height - PixelIconButtonWidget.depth * 3,
            onPressed: open ? onChallenge : () => _tellLocked(context),
          ),
        ),
        if (!open)
          const Positioned(
            key: ValueKey('home-challenge-lock'),
            right: -4,
            bottom: -2,
            child: PixelIconWidget(PixelIcon.lock, size: 24),
          ),
        if (dot ?? false)
          const Positioned(
            key: ValueKey('home-challenge-dot'),
            top: -4,
            right: -4,
            child: PixelBadgeDotWidget(size: 14),
          ),
      ],
    );
  }

  void _tellLocked(BuildContext context) => PixelToastWidget.show(
    ScaffoldMessenger.of(context),
    context.l10n.challengeLocked(challengeLevel),
    icon: PixelIcon.lock,
  );
}
