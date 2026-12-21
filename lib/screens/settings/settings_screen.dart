import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app_services.dart';
import '../../core/app_locale.dart';
import '../../core/l10n_ext.dart';
import '../../data/settings.dart';
import '../../settings/settings_cubit.dart';
import '../../widgets/pixel_icon.dart';
import '../../widgets/pixel_icon_widget.dart';
import 'widgets/language_dialog_widget.dart';

/// Settings (roadmap 5): sound, vibration, language and, where consent
/// rules apply, the ad privacy choices.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) {
    final cubit = services.settings;
    return Theme(
      data: ThemeData(
        brightness: Brightness.dark,
        colorSchemeSeed: const Color(0xFFF2A900),
        fontFamily: 'Nunito',
        scaffoldBackgroundColor: const Color(0xFF2A2F36),
        appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF2A2F36)),
      ),
      child: _scaffold(context, cubit),
    );
  }

  Widget _scaffold(BuildContext context, SettingsCubit cubit) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: BlocBuilder<SettingsCubit, Settings>(
        bloc: cubit,
        builder: (context, settings) => ListView(
          children: [
            SwitchListTile(
              key: const ValueKey('settings-sound'),
              secondary: PixelIconWidget(
                settings.sound ? PixelIcon.soundOn : PixelIcon.soundOff,
              ),
              title: Text(l10n.settingsSound),
              value: settings.sound,
              onChanged: (_) => cubit.toggleSound(),
            ),
            SwitchListTile(
              key: const ValueKey('settings-haptics'),
              secondary: const Icon(Icons.vibration),
              title: Text(l10n.settingsHaptics),
              value: settings.haptics,
              onChanged: (_) => cubit.toggleHaptics(),
            ),
            _language(context, settings),
            _privacy(),
          ],
        ),
      ),
    );
  }

  Widget _language(BuildContext context, Settings settings) {
    final l10n = context.l10n;
    final shown = appLanguageOf(Localizations.localeOf(context));
    return ListTile(
      key: const ValueKey('settings-language'),
      leading: const Icon(Icons.language),
      title: Text(l10n.settingsLanguage),
      subtitle: Text(
        settings.language == null
            ? '${l10n.languageSystem} · ${shown.nativeName}'
            : shown.nativeName,
      ),
      onTap: () async {
        final picked = await LanguageDialogWidget.show(
          context,
          settings.language,
        );
        if (picked == null) return;
        await services.settings.setLanguage(picked.isEmpty ? null : picked);
      },
    );
  }

  Widget _privacy() {
    final ads = services.ads;
    return ValueListenableBuilder(
      valueListenable: ads.privacyOptionsRequired,
      builder: (context, required, _) => required
          ? ListTile(
              leading: const Icon(Icons.privacy_tip_outlined),
              title: Text(context.l10n.shopAdPrivacy),
              onTap: ads.showPrivacyOptions,
            )
          : const SizedBox.shrink(),
    );
  }
}
