import 'package:flutter/material.dart';

/// Card shown over the arena when the level is won (next level) or jammed
/// (play again; boosters and revive come in stage 5).
class ResultWidget extends StatelessWidget {
  const ResultWidget({
    super.key,
    required this.won,
    required this.onRestart,
    required this.onNext,
  });

  final bool won;
  final VoidCallback onRestart;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ColoredBox(
      color: Colors.black38,
      child: Center(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  won ? 'Thắng!' : 'Kẹt xe!',
                  style: theme.textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  won
                      ? 'Đã đưa hết khách đi.'
                      : 'Vòng đầy và không xe nào đón được khách ở lề.',
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (won)
                      FilledButton(
                        onPressed: onNext,
                        child: const Text('Màn tiếp'),
                      )
                    else
                      FilledButton(
                        onPressed: onRestart,
                        child: const Text('Chơi lại'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
