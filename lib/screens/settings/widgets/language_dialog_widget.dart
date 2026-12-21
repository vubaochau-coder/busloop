import 'package:flutter/material.dart';

import '../../../core/app_locale.dart';
import '../../../core/l10n_ext.dart';
import '../../../widgets/pixel_button_variant.dart';
import '../../../widgets/pixel_button_widget.dart';
import '../../../widgets/pixel_palette.dart';
import '../../../widgets/pixel_sheet_widget.dart';

/// Picks the app language, or "phone language" (the empty tag), as in
/// Pixel Akari: the current one is bold with a check mark. [show] returns
/// the picked tag (`''` for the phone), or `null` when closed.
class LanguageDialogWidget extends StatelessWidget {
  const LanguageDialogWidget({super.key, required this.selected});

  /// The saved tag; `null` follows the phone.
  final String? selected;

  static Future<String?> show(BuildContext context, String? selected) =>
      PixelSheetWidget.show<String>(
        context,
        (_) => LanguageDialogWidget(selected: selected),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final options = {
      '': l10n.languageSystem,
      for (final language in appLanguages) language.tag: language.nativeName,
    };
    final current = selected ?? '';
    return PixelSheetWidget(
      title: l10n.settingsLanguage,
      children: [
        // The list of 16 scrolls on small screens.
        ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.6,
          ),
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final MapEntry(key: tag, value: label) in options.entries)
                _option(context, label, selected: tag == current, tag: tag),
            ],
          ),
        ),
        PixelButtonWidget(
          label: l10n.cancel,
          variant: PixelButtonVariant.link,
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }

  Widget _option(
    BuildContext context,
    String label, {
    required bool selected,
    required String tag,
  }) {
    return ListTile(
      dense: true,
      title: Text(
        label,
        style: TextStyle(
          color: PixelPalette.paperInk,
          fontSize: 16,
          fontWeight: selected ? FontWeight.w800 : FontWeight.normal,
        ),
      ),
      trailing: selected
          ? const Icon(Icons.check, color: Color(0xFF2E7D32))
          : null,
      onTap: () => Navigator.pop(context, tag),
    );
  }
}
