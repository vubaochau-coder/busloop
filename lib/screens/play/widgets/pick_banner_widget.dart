import 'package:flutter/material.dart';
import '../../../core/l10n_ext.dart';
import '../../../widgets/pixel_icon.dart';
import '../../../widgets/pixel_icon_widget.dart';

/// Shown while the Crane booster waits for the player to pick a bus.
class PickBannerWidget extends StatelessWidget {
  const PickBannerWidget({super.key, required this.onCancel});

  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Material(
          color: const Color(0xFFF2C94C),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 4, 4, 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const PixelIconWidget(PixelIcon.crane, size: 24),
                const SizedBox(width: 8),
                Text(
                  context.l10n.pickBusToCrane,
                  style: const TextStyle(
                    color: Colors.black87,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextButton(
                  onPressed: onCancel,
                  child: Text(context.l10n.cancel),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
