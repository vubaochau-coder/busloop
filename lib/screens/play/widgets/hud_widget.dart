import 'package:flutter/material.dart';

import '../../../game/lot_game.dart';
import 'coin_label_widget.dart';

/// Top bar: level number, passengers left, coins, sound and restart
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

  @override
  Widget build(BuildContext context) {
    return IconTheme(
      data: const IconThemeData(color: _ink),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: _ink),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 4, 4),
          child: _row(),
        ),
      ),
    );
  }

  static const _ink = Color(0xFFF4EFE2);

  Widget _row() {
    return Row(
      children: [
        Text(
          'Màn $levelNumber',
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
          tooltip: sound ? 'Tắt âm thanh' : 'Bật âm thanh',
          icon: Icon(sound ? Icons.volume_up : Icons.volume_off),
        ),
        IconButton(
          onPressed: onRestart,
          visualDensity: VisualDensity.compact,
          tooltip: 'Chơi lại',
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
          'Khách còn $left / $total',
          style: const TextStyle(fontSize: 12, color: _ink),
        ),
      ],
    );
  }
}
