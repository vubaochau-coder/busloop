import 'package:flutter/material.dart';

import '../../../core/l10n_ext.dart';
import '../../../economy/daily_prize.dart';
import '../../../widgets/pixel_frame_painter.dart';
import '../../../widgets/pixel_icon.dart';
import '../../../widgets/pixel_icon_widget.dart';
import '../../../widgets/pixel_palette.dart';
import '../../play/booster_labels.dart';

/// Where a day of the daily reward stands in the current round.
enum DailyTileState { claimed, today, coming }

/// One day of the daily reward: "Day N" and its coins and boosters.
/// Claimed days are faded with a tick; today's is gold.
class DailyPrizeTileWidget extends StatelessWidget {
  const DailyPrizeTileWidget({
    super.key,
    required this.day,
    required this.prize,
    required this.state,
  });

  /// 1 to 7.
  final int day;
  final DailyPrize prize;
  final DailyTileState state;

  static const _today = Color(0xFFF2C94C);
  static const _todayHighlight = Color(0xFFFFE38E);
  static const _coming = Color(0xFFE4DCC8);

  @override
  Widget build(BuildContext context) {
    final today = state == DailyTileState.today;
    return Opacity(
      opacity: state == DailyTileState.claimed ? 0.45 : 1,
      child: CustomPaint(
        painter: PixelFramePainter(
          face: today ? _today : _coming,
          highlight: today ? _todayHighlight : const Color(0xFFF4EFE2),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 6, 4, 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                context.l10n.dailyDay(day),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: PixelPalette.paperInk,
                ),
              ),
              const SizedBox(height: 4),
              _items(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _items() {
    if (state == DailyTileState.claimed) {
      return const SizedBox(
        height: 24,
        child: Icon(Icons.check_rounded, size: 24, color: Color(0xFF2E7D32)),
      );
    }
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 6,
      runSpacing: 2,
      children: [
        if (prize.coins > 0) _item(PixelIcon.coin, prize.coins),
        for (final e in prize.boosters.entries)
          if (e.value > 0) _item(e.key.icon, e.value, times: true),
      ],
    );
  }

  Widget _item(PixelIcon icon, int count, {bool times = false}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        PixelIconWidget(icon, size: 20),
        const SizedBox(width: 2),
        Text(
          times ? '×$count' : '$count',
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: PixelPalette.paperInk,
          ),
        ),
      ],
    );
  }
}
