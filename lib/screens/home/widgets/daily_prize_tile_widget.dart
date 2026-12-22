import 'dart:math' as math;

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
/// Claimed days keep their prize, greyed green with a pixel tick in the
/// corner; today's is gold.
class DailyPrizeTileWidget extends StatelessWidget {
  const DailyPrizeTileWidget({
    super.key,
    required this.day,
    required this.prize,
    required this.state,
    this.justClaimed = false,
  });

  /// 1 to 7.
  final int day;
  final DailyPrize prize;
  final DailyTileState state;

  /// Claimed just now: the tile bounces and the tick pops in.
  final bool justClaimed;

  static const _today = Color(0xFFF2C94C);
  static const _todayHighlight = Color(0xFFFFE38E);
  static const _coming = Color(0xFFE4DCC8);
  static const _claimed = Color(0xFFCFE3C8);

  @override
  Widget build(BuildContext context) {
    final claimed = state == DailyTileState.claimed;
    final tile = CustomPaint(
      painter: PixelFramePainter(face: _face, highlight: _highlight),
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
            Opacity(opacity: claimed ? 0.75 : 1, child: _items()),
          ],
        ),
      ),
    );
    if (!claimed) return tile;
    if (!justClaimed) return _ticked(tile, 1);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 520),
      builder: (context, t, child) => Transform.scale(
        // A quick bounce while the tick pops in.
        scale: 1 + 0.12 * math.sin(math.pi * t),
        child: _ticked(child!, Curves.elasticOut.transform(t)),
      ),
      child: tile,
    );
  }

  /// [tile] with the tick in its corner, at [scale].
  Widget _ticked(Widget tile, double scale) {
    return Stack(
      clipBehavior: Clip.none,
      fit: StackFit.passthrough,
      children: [
        tile,
        Positioned(
          top: -6,
          right: -4,
          child: Transform.scale(
            scale: scale,
            child: const PixelIconWidget(PixelIcon.check, size: 24),
          ),
        ),
      ],
    );
  }

  Color get _face => switch (state) {
    DailyTileState.claimed => _claimed,
    DailyTileState.today => _today,
    DailyTileState.coming => _coming,
  };

  Color get _highlight =>
      state == DailyTileState.today ? _todayHighlight : const Color(0xFFF4EFE2);

  Widget _items() {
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
