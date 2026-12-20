import 'package:flutter/material.dart';

/// A card centered over the arena, the arena dimmed behind it. The card
/// scrolls when its text is too long for a small arena.
class CardOverlayWidget extends StatelessWidget {
  const CardOverlayWidget({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black38,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(mainAxisSize: MainAxisSize.min, children: children),
            ),
          ),
        ),
      ),
    );
  }
}
