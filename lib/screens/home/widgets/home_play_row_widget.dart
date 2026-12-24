import 'package:flutter/material.dart';

import '../../../core/l10n_ext.dart';
import '../../../widgets/pixel_badge_dot_widget.dart';
import '../../../widgets/pixel_button_variant.dart';
import '../../../widgets/pixel_button_widget.dart';
import '../../../widgets/pixel_icon.dart';
import '../../../widgets/pixel_icon_button_widget.dart';

/// The big "Play · Level N" button and, once the daily challenge is open,
/// a square blue calendar button beside it (roadmap 9), with a red dot
/// while today's challenge is still to solve.
class HomePlayRowWidget extends StatelessWidget {
  const HomePlayRowWidget({
    super.key,
    required this.levelNumber,
    required this.onPlay,
    required this.challengeDot,
    required this.onChallenge,
  });

  /// The level to play; `null` while loading (the button waits).
  final int? levelNumber;
  final VoidCallback onPlay;

  /// Whether today's challenge is still to solve; `null` hides the
  /// calendar button (the challenge is not open yet).
  final bool? challengeDot;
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
    final dot = challengeDot;
    if (dot == null) return play;
    return Row(
      children: [
        Expanded(child: play),
        const SizedBox(width: 12),
        Stack(
          clipBehavior: Clip.none,
          children: [
            PixelIconButtonWidget(
              key: const ValueKey('home-challenge'),
              icon: PixelIcon.calendar,
              tooltip: context.l10n.challengeTitle,
              variant: PixelButtonVariant.secondary,
              size: height - PixelIconButtonWidget.depth * 3,
              onPressed: onChallenge,
            ),
            if (dot)
              const Positioned(
                key: ValueKey('home-challenge-dot'),
                top: -4,
                right: -4,
                child: PixelBadgeDotWidget(size: 14),
              ),
          ],
        ),
      ],
    );
  }
}
