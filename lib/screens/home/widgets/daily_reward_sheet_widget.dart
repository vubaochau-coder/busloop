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

/// The daily reward (roadmap 10): the seven days of the round, the ones
/// claimed with a tick, today's in gold; claim it, or watch an ad to claim
/// it twice over. Closing the sheet keeps today's prize for later. Once
/// claimed, the sheet still opens from the home screen to look at the
/// round, with a note to come back tomorrow.
class DailyRewardSheetWidget extends StatefulWidget {
  const DailyRewardSheetWidget({
    super.key,
    required this.rewards,
    required this.ads,
    required this.claimed,
    required this.canClaim,
  });

  final DailyRewards rewards;
  final AdService ads;

  /// Days of the round already claimed (0 to 7).
  final int claimed;

  /// Today's prize (day [claimed] + 1) is still to claim.
  final bool canClaim;

  /// Shows the sheet, only when today's prize is still to claim unless
  /// [always]; logs the claim and returns whether anything was given.
  static Future<bool> offer(
    BuildContext context,
    AppServices services, {
    bool always = false,
    DateTime Function()? clock,
  }) async {
    final rewards = DailyRewards(
      store: services.store,
      economy: services.economy,
      clock: clock,
    );
    final round = await rewards.round();
    if (round == null || !context.mounted) return false;
    if (!round.canClaim && !always) return false;
    final doubled = await PixelSheetWidget.show<bool>(
      context,
      (_) => DailyRewardSheetWidget(
        rewards: rewards,
        ads: services.ads,
        claimed: round.claimed,
        canClaim: round.canClaim,
      ),
    );
    if (doubled == null) return false;
    services.analytics.dailyReward(round.claimed + 1, doubled: doubled);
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
        if (widget.canClaim) _buttons(context) else ..._comeBack(context),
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
    if (index < widget.claimed) return DailyTileState.claimed;
    if (index == widget.claimed && widget.canClaim) {
      return DailyTileState.today;
    }
    return DailyTileState.coming;
  }

  List<Widget> _comeBack(BuildContext context) {
    final l10n = context.l10n;
    return [
      Text(
        l10n.dailyComeBack,
        style: const TextStyle(fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 12),
      PixelButtonWidget(
        key: const ValueKey('daily-close'),
        label: l10n.boosterHelpOk,
        variant: PixelButtonVariant.neutral,
        onPressed: () => Navigator.pop(context),
      ),
    ];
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
