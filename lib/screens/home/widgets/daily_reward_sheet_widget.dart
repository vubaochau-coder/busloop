import 'package:flutter/material.dart';

import '../../../ads/ad_service.dart';
import '../../../ads/rewarded_gate.dart';
import '../../../app_services.dart';
import '../../../core/l10n_ext.dart';
import '../../../economy/daily_prize.dart';
import '../../../economy/daily_rewards.dart';
import '../../../widgets/pixel_button_variant.dart';
import '../../../widgets/pixel_button_widget.dart';
import '../../../widgets/pixel_icon.dart';
import '../../../widgets/pixel_icon_widget.dart';
import '../../../widgets/pixel_palette.dart';
import '../../../widgets/pixel_sheet_widget.dart';
import 'daily_prize_tile_widget.dart';

/// The daily reward (roadmap 10): the seven days of the round, today's in
/// gold; claim it, or watch an ad to claim it twice over. Closing the sheet
/// keeps today's prize for the next visit to the home screen.
class DailyRewardSheetWidget extends StatefulWidget {
  const DailyRewardSheetWidget({
    super.key,
    required this.rewards,
    required this.ads,
    required this.todayIndex,
  });

  final DailyRewards rewards;
  final AdService ads;

  /// Today's place in the round (0 to 6).
  final int todayIndex;

  /// Shows the sheet if today's prize is not claimed yet, logs the claim
  /// and returns whether anything was given.
  static Future<bool> offer(
    BuildContext context,
    AppServices services, {
    DateTime Function()? clock,
  }) async {
    final rewards = DailyRewards(
      store: services.store,
      economy: services.economy,
      clock: clock,
    );
    final index = await rewards.todayIndex();
    if (index == null || !context.mounted) return false;
    final doubled = await PixelSheetWidget.show<bool>(
      context,
      (_) => DailyRewardSheetWidget(
        rewards: rewards,
        ads: services.ads,
        todayIndex: index,
      ),
    );
    if (doubled == null) return false;
    services.analytics.dailyReward(index + 1, doubled: doubled);
    return true;
  }

  @override
  State<DailyRewardSheetWidget> createState() => _DailyRewardSheetState();
}

class _DailyRewardSheetState extends State<DailyRewardSheetWidget> {
  bool _busy = false;
  bool _adMissing = false;

  List<DailyPrize> get _prizes => widget.rewards.economy.dailyPrizes;

  Future<void> _claim({required bool doubled}) async {
    if (_busy) return;
    setState(() => _busy = true);
    if (doubled &&
        !await watchRewardedAd(widget.ads, AdPlacement.dailyReward)) {
      if (mounted) {
        setState(() {
          _busy = false;
          _adMissing = true;
        });
      }
      return;
    }
    await widget.rewards.claim(factor: doubled ? 2 : 1);
    if (mounted) Navigator.pop(context, doubled);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PixelSheetWidget(
      title: l10n.dailyTitle,
      children: [
        Text(l10n.dailySubtitle),
        const SizedBox(height: 12),
        _row(0, 4),
        const SizedBox(height: 6),
        _row(4, _prizes.length),
        if (_adMissing) ...[
          const SizedBox(height: 8),
          Text(
            l10n.adNotReady,
            style: const TextStyle(color: PixelPalette.paperMuted),
          ),
        ],
        const SizedBox(height: 16),
        _buttons(context),
      ],
    );
  }

  Widget _row(int from, int to) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = from; i < to; i++) ...[
          if (i > from) const SizedBox(width: 6),
          Expanded(
            // The last day, the big prize, is twice as wide.
            flex: i == _prizes.length - 1 ? 2 : 1,
            child: DailyPrizeTileWidget(
              key: ValueKey('daily-day-${i + 1}'),
              day: i + 1,
              prize: _prizes[i],
              state: _stateOf(i),
            ),
          ),
        ],
      ],
    );
  }

  DailyTileState _stateOf(int index) {
    if (index < widget.todayIndex) return DailyTileState.claimed;
    if (index == widget.todayIndex) return DailyTileState.today;
    return DailyTileState.coming;
  }

  Widget _buttons(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: PixelButtonWidget(
            key: const ValueKey('daily-double'),
            label: l10n.dailyDouble,
            icon: const PixelIconWidget(PixelIcon.ad),
            variant: PixelButtonVariant.secondary,
            onPressed: _busy ? null : () => _claim(doubled: true),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: PixelButtonWidget(
            key: const ValueKey('daily-claim'),
            label: l10n.dailyClaim,
            onPressed: _busy ? null : () => _claim(doubled: false),
          ),
        ),
      ],
    );
  }
}
