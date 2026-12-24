import 'package:flutter/material.dart';

import '../../../core/l10n_ext.dart';
import '../../../widgets/pixel_button_widget.dart';
import '../../../widgets/pixel_frame_painter.dart';
import '../../../widgets/pixel_icon.dart';
import '../../../widgets/pixel_icon_widget.dart';
import '../../../widgets/pixel_palette.dart';

/// "Play · Day N" under the calendar, with a paper tag of the coins it
/// gives on its corner (roadmap 9); grey "Challenge complete" when every
/// day up to today is solved ([day] `null`).
class ChallengePlayButtonWidget extends StatelessWidget {
  const ChallengePlayButtonWidget({
    super.key,
    required this.day,
    required this.coins,
    required this.onPlay,
  });

  final int? day;
  final int coins;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final day = this.day;
    final l10n = context.l10n;
    if (day == null) {
      return PixelButtonWidget(
        key: const ValueKey('challenge-play'),
        height: 68,
        fontSize: 20,
        label: l10n.challengeDone,
        onPressed: null,
      );
    }
    return Stack(
      clipBehavior: Clip.none,
      children: [
        PixelButtonWidget(
          key: const ValueKey('challenge-play'),
          height: 68,
          fontSize: 22,
          icon: const Icon(Icons.play_arrow_rounded),
          label: l10n.challengePlay(day),
          onPressed: onPlay,
        ),
        Positioned(right: -6, top: -14, child: _tag()),
      ],
    );
  }

  Widget _tag() => Transform.rotate(
    angle: 0.08,
    child: CustomPaint(
      painter: const PixelFramePainter(
        face: PixelPalette.paper,
        highlight: Colors.white,
        depth: 1,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 3, 8, 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '+$coins',
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 16,
                color: PixelPalette.paperInk,
              ),
            ),
            const SizedBox(width: 3),
            const PixelIconWidget(PixelIcon.coin, size: 16),
          ],
        ),
      ),
    ),
  );
}
