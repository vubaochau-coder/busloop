import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../widgets/pixel_icon.dart';
import '../../../widgets/pixel_icon_button_widget.dart';
import 'coin_label_widget.dart';
import '../../../core/l10n_ext.dart';

/// Top bar: back (to the home screen), level number, coins, playing
/// the level again and settings (roadmap 5).
class HudWidget extends StatelessWidget {
  const HudWidget({
    super.key,
    required this.levelNumber,
    this.challenge,
    required this.coins,
    required this.onRestart,
    required this.onSettings,
    required this.onShop,
    required this.onHome,
    this.walletKey,
  });

  final int levelNumber;

  /// The daily challenge day played, shown instead of the level number.
  final DateTime? challenge;
  final int coins;

  /// Asks to play the level again; `null` greys the button out: nothing
  /// was done yet, or a card shows.
  final VoidCallback? onRestart;

  /// Opens the settings sheet (music, sound effects, language...).
  final VoidCallback onSettings;

  /// Tapping the coins opens the shop.
  final VoidCallback onShop;

  /// Back to the home screen.
  final VoidCallback onHome;

  /// On the coins, where coins won fly to.
  final Key? walletKey;

  @override
  Widget build(BuildContext context) {
    return IconTheme(
      data: const IconThemeData(color: _ink),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: _ink),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(0, 8, 4, 4),
          child: _row(context),
        ),
      ),
    );
  }

  static const _ink = Color(0xFFF4EFE2);

  String _title(BuildContext context) {
    final challenge = this.challenge;
    if (challenge == null) return context.l10n.hudLevel(levelNumber);
    final locale = Localizations.localeOf(context).toString();
    return context.l10n.challengeHud(DateFormat.Md(locale).format(challenge));
  }

  Widget _restart(BuildContext context) {
    final onRestart = this.onRestart;
    return IgnorePointer(
      ignoring: onRestart == null,
      child: Opacity(
        opacity: onRestart == null ? 0.4 : 1,
        child: PixelIconButtonWidget(
          key: const ValueKey('hud-restart'),
          icon: PixelIcon.restart,
          tooltip: context.l10n.jamRestart,
          onPressed: onRestart ?? () {},
        ),
      ),
    );
  }

  Widget _row(BuildContext context) {
    return Row(
      children: [
        const SizedBox(width: 8),
        PixelIconButtonWidget(
          key: const ValueKey('hud-back'),
          icon: PixelIcon.back,
          tooltip: context.l10n.hudHome,
          onPressed: onHome,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              _title(context),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
          ),
        ),
        InkWell(
          onTap: onShop,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: CoinLabelWidget(key: walletKey, coins: coins),
          ),
        ),
        const SizedBox(width: 4),
        _restart(context),
        const SizedBox(width: 4),
        PixelIconButtonWidget(
          key: const ValueKey('hud-settings'),
          icon: PixelIcon.settings,
          tooltip: context.l10n.settingsTitle,
          onPressed: onSettings,
        ),
        const SizedBox(width: 4),
      ],
    );
  }
}
