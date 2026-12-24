import 'package:flutter/material.dart';

import '../../../economy/challenge_cup.dart';
import '../../../widgets/pixel_icon.dart';
import '../../../widgets/pixel_icon_widget.dart';
import '../../../widgets/pixel_palette.dart';
import 'challenge_star_widget.dart';

/// The stars of the month and how far they are from each cup (roadmap 9):
/// a bar with the bronze, silver and gold cups at their marks.
class ChallengeCupBarWidget extends StatelessWidget {
  const ChallengeCupBarWidget({
    super.key,
    required this.stars,
    required this.days,
  });

  final int stars;
  final int days;

  static const _cup = 30.0;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const ChallengeStarWidget(size: 22),
        const SizedBox(width: 4),
        Text(
          '$stars/$days',
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 16,
            color: PixelPalette.paperInk,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(child: LayoutBuilder(builder: _bar)),
        const SizedBox(width: _cup / 2),
      ],
    );
  }

  Widget _bar(BuildContext context, BoxConstraints box) {
    final marks = [
      (ChallengeCup.bronzeStars, PixelIcon.trophyBronze),
      (ChallengeCup.silverStars, PixelIcon.trophySilver),
      (days, PixelIcon.trophyGold),
    ];
    return SizedBox(
      height: _cup,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(left: 0, right: 0, top: 10, child: _track()),
          for (final (count, icon) in marks)
            Positioned(
              left: box.maxWidth * count / days - _cup / 2,
              top: 0,
              child: PixelIconWidget(icon, size: _cup),
            ),
        ],
      ),
    );
  }

  Widget _track() => Container(
    height: 12,
    decoration: BoxDecoration(
      color: const Color(0xFFD9D2BF),
      border: Border.all(color: PixelPalette.outline, width: 3),
    ),
    alignment: Alignment.centerLeft,
    child: FractionallySizedBox(
      widthFactor: (stars / days).clamp(0, 1),
      child: Container(color: ChallengeStarWidget.gold),
    ),
  );
}
