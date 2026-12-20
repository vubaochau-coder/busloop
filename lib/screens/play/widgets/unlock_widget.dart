import 'package:flutter/material.dart';

import '../../../engine/legacy/commands/booster_kind.dart';
import '../booster_labels.dart';
import 'card_overlay_widget.dart';

/// Announces a booster unlocked by reaching this level, with its gift.
class UnlockWidget extends StatelessWidget {
  const UnlockWidget({
    super.key,
    required this.kind,
    required this.gift,
    required this.onDone,
  });

  final BoosterKind kind;
  final int gift;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return CardOverlayWidget(
      children: [
        Icon(kind.icon, size: 48),
        const SizedBox(height: 8),
        Text(
          'Booster mới: ${kind.title}',
          style: Theme.of(context).textTheme.titleLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(kind.help, textAlign: TextAlign.center),
        const SizedBox(height: 8),
        Text('Tặng bạn $gift lượt dùng.'),
        const SizedBox(height: 16),
        FilledButton(onPressed: onDone, child: const Text('Chơi')),
      ],
    );
  }
}
