import 'package:flutter/material.dart';

import 'daily_reward_button_widget.dart';
import 'home_vip_badge_widget.dart';
import 'home_wallet_widget.dart';

/// The top row of the home screen: the daily reward gift and, once Premium
/// is bought, the VIP badge on the left; the coins on the right.
class HomeTopBarWidget extends StatelessWidget {
  const HomeTopBarWidget({
    super.key,
    required this.dailyReady,
    required this.onDaily,
    required this.vip,
    required this.onVip,
    required this.walletKey,
    required this.coins,
  });

  /// Today's daily reward is still to claim; `null` hides the gift.
  final bool? dailyReady;
  final VoidCallback onDaily;
  final bool vip;
  final VoidCallback onVip;

  /// Where daily reward coins fly to.
  final GlobalKey walletKey;
  final int coins;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: [
          if (dailyReady case final ready?)
            DailyRewardButtonWidget(ready: ready, onPressed: onDaily),
          if (vip) ...[
            const SizedBox(width: 8),
            HomeVipBadgeWidget(onPressed: onVip),
          ],
          const Spacer(),
          HomeWalletWidget(key: walletKey, coins: coins),
        ],
      ),
    );
  }
}
