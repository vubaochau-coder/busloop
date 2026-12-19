import 'package:flutter/material.dart';

import '../level_preset.dart';

/// Bottom bar of the prototype: level size and a button for a new random
/// level.
class PresetBarWidget extends StatelessWidget {
  const PresetBarWidget({
    super.key,
    required this.selected,
    required this.onSelected,
    required this.onNewLevel,
  });

  final LevelPreset selected;
  final ValueChanged<LevelPreset> onSelected;
  final VoidCallback onNewLevel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
      child: Row(
        children: [
          Expanded(
            child: SegmentedButton<LevelPreset>(
              showSelectedIcon: false,
              segments: [
                for (final preset in LevelPreset.values)
                  ButtonSegment(value: preset, label: Text(preset.label)),
              ],
              selected: {selected},
              onSelectionChanged: (value) => onSelected(value.single),
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filled(
            onPressed: onNewLevel,
            icon: const Icon(Icons.casino),
            tooltip: 'Màn mới',
          ),
        ],
      ),
    );
  }
}
