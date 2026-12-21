import 'package:flutter/material.dart';

import '../../../game/lot_game.dart';
import '../../../widgets/pixel_icon.dart';
import '../../../widgets/pixel_icon_widget.dart';
import 'coin_label_widget.dart';
import '../../../core/l10n_ext.dart';

/// Top bar: home, level number, passengers left, coins, sound and restart
/// (roadmap 5).
class HudWidget extends StatelessWidget {
  const HudWidget({
    super.key,
    required this.game,
    required this.total,
    required this.levelNumber,
    required this.coins,
    required this.sound,
    required this.onSoundToggle,
    required this.onShop,
    required this.onRestart,
    required this.onHome,
  });

  final LotGame game;

  /// Passengers at the start of the level.
  final int total;
  final int levelNumber;
  final int coins;
  final bool sound;
  final VoidCallback onSoundToggle;

  /// Tapping the coins opens the shop.
  final VoidCallback onShop;
  final VoidCallback onRestart;

  /// Back to the home screen.
  final VoidCallback onHome;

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

  Widget _row(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: onHome,
          visualDensity: VisualDensity.compact,
          tooltip: context.l10n.hudHome,
          icon: const PixelIconWidget(PixelIcon.home),
        ),
        Text(
          context.l10n.hudLevel(levelNumber),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ValueListenableBuilder(
            valueListenable: game.revision,
            builder: (context, _, _) => _progress(context),
          ),
        ),
        const SizedBox(width: 12),
        InkWell(
          onTap: onShop,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: CoinLabelWidget(coins: coins),
          ),
        ),
        IconButton(
          onPressed: onSoundToggle,
          visualDensity: VisualDensity.compact,
          tooltip: sound ? context.l10n.hudSoundOff : context.l10n.hudSoundOn,
          icon: PixelIconWidget(sound ? PixelIcon.soundOn : PixelIcon.soundOff),
        ),
        IconButton(
          onPressed: onRestart,
          visualDensity: VisualDensity.compact,
          tooltip: context.l10n.hudRestart,
          icon: const Icon(Icons.refresh),
        ),
      ],
    );
  }

  Widget _progress(BuildContext context) {
    final left = game.scene.passengersLeft;
    final boarded = total - left;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LinearProgressIndicator(
          value: total == 0 ? 0 : boarded / total,
          color: const Color(0xFFF2C94C),
          backgroundColor: const Color(0xFF4A4F57),
          minHeight: 10,
          borderRadius: BorderRadius.circular(5),
        ),
        const SizedBox(height: 2),
        Text(
          context.l10n.hudPassengersLeft(left, total),
          style: const TextStyle(fontSize: 12, color: _ink),
        ),
      ],
    );
  }
}
