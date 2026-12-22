import 'package:flutter/material.dart';

import '../../core/l10n_ext.dart';
import '../../widgets/pixel_button_variant.dart';
import '../../widgets/pixel_button_widget.dart';
import '../../widgets/pixel_palette.dart';
import '../../widgets/pixel_sheet_widget.dart';

/// A new version was downloaded by Google Play: restart now, or later
/// (installed on the next start).
class UpdateReadySheetWidget extends StatelessWidget {
  const UpdateReadySheetWidget({
    super.key,
    required this.onRestart,
    required this.onLater,
  });

  final VoidCallback onRestart;
  final VoidCallback onLater;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PixelSheetWidget(
      title: l10n.updateReadyTitle,
      children: [
        Text(l10n.updateReadyBody),
        const SizedBox(height: 2),
        Text(
          l10n.updateReadyNote,
          style: const TextStyle(color: PixelPalette.paperMuted),
        ),
        const SizedBox(height: 12),
        PixelButtonWidget(
          key: const ValueKey('update-restart'),
          label: l10n.updateRestart,
          onPressed: onRestart,
        ),
        PixelButtonWidget(
          key: const ValueKey('update-later'),
          label: l10n.updateLater,
          variant: PixelButtonVariant.link,
          onPressed: onLater,
        ),
      ],
    );
  }
}
