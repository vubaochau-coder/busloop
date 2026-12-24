import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n_ext.dart';
import '../../../economy/challenge_cup.dart';
import '../../../economy/challenge_month.dart';
import '../../../widgets/pixel_frame_painter.dart';
import '../../../widgets/pixel_icon_widget.dart';
import '../../../widgets/pixel_palette.dart';
import 'challenge_star_widget.dart';
import 'cup_icons.dart';

/// One month in the cup collection (roadmap 9): its cup, its stars, and a
/// tag for the month being played or one with a star every day.
class CupMonthCardWidget extends StatelessWidget {
  const CupMonthCardWidget({
    super.key,
    required this.month,
    required this.current,
  });

  final ChallengeMonth month;
  final bool current;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cup = month.cup;
    final full = cup == ChallengeCup.gold;
    final locale = Localizations.localeOf(context).toString();
    final title = toBeginningOfSentenceCase(
      DateFormat.yMMMM(locale).format(DateTime(month.year, month.month)),
    );
    return CustomPaint(
      painter: PixelFramePainter(
        face: full ? const Color(0xFFFFF3C4) : PixelPalette.paper,
        highlight: Colors.white,
        depth: 2,
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            Text(title, textAlign: TextAlign.center, style: _ink(14)),
            const Spacer(),
            Opacity(
              opacity: cup == ChallengeCup.none ? 0.5 : 1,
              child: PixelIconWidget(CupIcons.of(cup), size: 64),
            ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const ChallengeStarWidget(size: 18),
                const SizedBox(width: 4),
                Text('${month.stars}/${month.days}', style: _ink(16)),
              ],
            ),
            if (current)
              Text(l10n.cupsPlaying, style: _tag(const Color(0xFF4F8EDB)))
            else if (full)
              Text(l10n.cupsFull, style: _tag(const Color(0xFF2E7D32))),
          ],
        ),
      ),
    );
  }

  static TextStyle _ink(double size) => TextStyle(
    fontWeight: FontWeight.w800,
    fontSize: size,
    color: PixelPalette.paperInk,
  );

  static TextStyle _tag(Color color) =>
      TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: color);
}
