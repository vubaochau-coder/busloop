import 'package:flutter/material.dart';

import '../level_preset.dart';

/// Bottom bar that only the prototype has: the size of the random test
/// level (number of passengers) and a button for another random level.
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
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Chỉ có trong bản thử: số khách của màn ngẫu nhiên',
            style: TextStyle(fontSize: 12, color: Color(0xFF2E3B22)),
          ),
          const SizedBox(height: 2),
          Row(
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
              FilledButton.icon(
                onPressed: onNewLevel,
                icon: const Icon(Icons.refresh),
                label: const Text('Màn khác'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
