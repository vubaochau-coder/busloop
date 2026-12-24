import 'package:flutter/material.dart';

import '../../../core/l10n_ext.dart';
import '../../../widgets/pixel_frame_painter.dart';
import '../../../widgets/pixel_icon.dart';
import '../../../widgets/pixel_icon_widget.dart';
import '../../../widgets/pixel_palette.dart';
import 'challenge_star_widget.dart';

/// One day of the challenge calendar (roadmap 9): a star when solved, the
/// number when missed (still playable), a lock when still to come; a tag
/// under today and a glowing ring around the day the Play button plays.
class ChallengeDayWidget extends StatelessWidget {
  const ChallengeDayWidget({
    super.key,
    required this.day,
    required this.solved,
    required this.locked,
    required this.today,
    this.glow,
    this.scale = 1,
  });

  final int day;
  final bool solved;
  final bool locked;
  final bool today;

  /// The color of the ring around the day to play; `null` for no ring.
  final Color? glow;

  /// Grows the day as it turns into a star.
  final double scale;

  static const _solvedFace = Color(0xFFFFF3C4);
  static const _lockedFace = Color(0xFF555C66);
  static const _todayTag = Color(0xFF4F8EDB);

  @override
  Widget build(BuildContext context) {
    final glow = this.glow;
    return Transform.scale(
      scale: scale,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (glow != null)
            Positioned(
              left: -6,
              right: -6,
              top: -6,
              bottom: -6,
              child: CustomPaint(
                painter: PixelFramePainter(face: glow, highlight: glow),
              ),
            ),
          Positioned.fill(child: _box()),
          if (today) _tag(context),
        ],
      ),
    );
  }

  Widget _box() {
    final face = locked
        ? _lockedFace
        : solved
        ? _solvedFace
        : Colors.white;
    return CustomPaint(
      painter: PixelFramePainter(
        face: face,
        highlight: Colors.white,
        depth: locked ? 0 : 1,
      ),
      child: _content(),
    );
  }

  Widget _content() {
    if (!solved && !locked) {
      return Center(
        child: Text(
          '$day',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: PixelPalette.paperInk,
          ),
        ),
      );
    }
    final ink = locked ? const Color(0xFFD7DBE0) : const Color(0xFF6B5310);
    return Stack(
      children: [
        Positioned(
          left: 0,
          right: 0,
          top: 4,
          child: Text(
            '$day',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: ink,
              height: 1,
            ),
          ),
        ),
        Align(
          alignment: const Alignment(0, 0.65),
          child: locked
              ? const PixelIconWidget(PixelIcon.lock, size: 20)
              : const ChallengeStarWidget(),
        ),
      ],
    );
  }

  Widget _tag(BuildContext context) => Positioned(
    left: -8,
    right: -8,
    bottom: -8,
    child: Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        color: _todayTag,
        child: Text(
          context.l10n.challengeToday,
          softWrap: false,
          style: const TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            height: 1.25,
          ),
        ),
      ),
    ),
  );
}
