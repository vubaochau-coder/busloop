import 'package:flutter/material.dart';

import '../../../engine/simulation/world.dart';

/// `3/5` and a bus icon: buses taking a place on the loop; red when the loop is full.
class LoopBadgeWidget extends StatelessWidget {
  const LoopBadgeWidget({super.key, required this.level});

  final World level;

  @override
  Widget build(BuildContext context) {
    final full = level.loopOccupancy >= level.maxLoopBuses;
    final ink = full ? Colors.white : Colors.black87;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: full ? Colors.red.shade600 : Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${level.loopOccupancy}/${level.maxLoopBuses}',
            style: TextStyle(fontWeight: FontWeight.w800, color: ink),
          ),
          const SizedBox(width: 4),
          Icon(Icons.directions_bus, size: 18, color: ink),
        ],
      ),
    );
  }
}
