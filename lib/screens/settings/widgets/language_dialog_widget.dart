import 'package:flutter/material.dart';

import '../../../core/app_locale.dart';
import '../../../core/l10n_ext.dart';

/// Picks the app language, or "phone language" (the empty tag), as in
/// Pixel Akari: the current one is bold with a check mark. [show] returns
/// the picked tag (`''` for the phone), or `null` when closed.
class LanguageDialogWidget extends StatelessWidget {
  const LanguageDialogWidget({super.key, required this.selected});

  /// The saved tag; `null` follows the phone.
  final String? selected;

  static Future<String?> show(BuildContext context, String? selected) =>
      showDialog<String>(
        context: context,
        builder: (_) => LanguageDialogWidget(selected: selected),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final options = {
      '': l10n.languageSystem,
      for (final language in appLanguages) language.tag: language.nativeName,
    };
    final current = selected ?? '';
    final primary = Theme.of(context).colorScheme.primary;
    return AlertDialog(
      title: Text(l10n.settingsLanguage),
      // The list of 16 scrolls on small screens.
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final MapEntry(key: tag, value: label) in options.entries)
            ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text(
                label,
                style: TextStyle(
                  fontWeight: tag == current
                      ? FontWeight.bold
                      : FontWeight.normal,
                ),
              ),
              trailing: tag == current
                  ? Icon(Icons.check, color: primary)
                  : null,
              onTap: () => Navigator.pop(context, tag),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
      ],
    );
  }
}
