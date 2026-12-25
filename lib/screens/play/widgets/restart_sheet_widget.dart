import 'package:flutter/material.dart';

import '../../../core/l10n_ext.dart';
import '../../../widgets/pixel_button_variant.dart';
import '../../../widgets/pixel_button_widget.dart';
import '../../../widgets/pixel_sheet_widget.dart';

/// Asks before the level starts over from the HUD (roadmap 5): what was
/// played is lost, and boosters and coins spent do not come back.
class RestartSheetWidget extends StatelessWidget {
  const RestartSheetWidget({super.key});

  /// Whether the player wants to start over.
  static Future<bool> ask(BuildContext context) async =>
      await PixelSheetWidget.show<bool>(
        context,
        (_) => const RestartSheetWidget(),
      ) ??
      false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PixelSheetWidget(
      title: l10n.restartTitle,
      children: [
        Text(l10n.restartBody),
        const SizedBox(height: 16),
        PixelButtonWidget(
          key: const ValueKey('restart-confirm'),
          label: l10n.jamRestart,
          onPressed: () => Navigator.pop(context, true),
        ),
        PixelButtonWidget(
          key: const ValueKey('restart-cancel'),
          label: l10n.cancel,
          variant: PixelButtonVariant.link,
          onPressed: () => Navigator.pop(context, false),
        ),
      ],
    );
  }
}
