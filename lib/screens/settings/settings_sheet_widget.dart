import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app_services.dart';
import '../../audio/audio_gain.dart';
import '../../audio/game_sound.dart';
import '../../core/app_locale.dart';
import '../../core/l10n_ext.dart';
import '../../data/settings.dart';
import '../../settings/settings_cubit.dart';
import '../../widgets/pixel_button_variant.dart';
import '../../widgets/pixel_button_widget.dart';
import '../../widgets/pixel_icon.dart';
import '../../widgets/pixel_icon_widget.dart';
import '../../widgets/pixel_palette.dart';
import '../../widgets/pixel_pressable_widget.dart';
import '../../widgets/pixel_sheet_widget.dart';
import '../../widgets/pixel_toggle_widget.dart';
import 'widgets/language_dialog_widget.dart';
import 'widgets/scenery_sheet_widget.dart';
import 'widgets/volume_row_widget.dart';

/// Settings (roadmap 5), the same sheet from the home screen and from the
/// play screen: music and sound effects volumes (the icon turns each off or
/// back on), vibration, language, the scenery (time of day and weather)
/// and, where consent rules apply, the ad
/// privacy choices.
class SettingsSheetWidget extends StatelessWidget {
  const SettingsSheetWidget({super.key, required this.services});

  final AppServices services;

  /// Opens the sheet; picking the scenery closes it so the screen behind
  /// shows each choice clearly, then it comes back.
  static Future<void> show(BuildContext context, AppServices services) async {
    while (true) {
      if (!context.mounted) return;
      final next = await PixelSheetWidget.show<String>(
        context,
        (_) => SettingsSheetWidget(services: services),
      );
      if (next != _sceneryRoute || !context.mounted) return;
      await ScenerySheetWidget.show(context, services.settings);
    }
  }

  static const _sceneryRoute = 'scenery';

  SettingsCubit get _cubit => services.settings;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsCubit, Settings>(
      bloc: _cubit,
      builder: (context, settings) => PixelSheetWidget(
        title: context.l10n.settingsTitle,
        children: [
          _music(context, settings),
          _sound(context, settings),
          _haptics(context, settings),
          _language(context, settings),
          _scenery(context, settings),
          _privacy(context),
          const SizedBox(height: 12),
          PixelButtonWidget(
            key: const ValueKey('settings-done'),
            label: context.l10n.settingsDone,
            onPressed: () => Navigator.maybePop(context),
          ),
        ],
      ),
    );
  }

  Widget _music(BuildContext context, Settings settings) {
    final l10n = context.l10n;
    return VolumeRowWidget(
      id: 'settings-music',
      label: l10n.settingsMusic,
      iconOn: PixelIcon.musicOn,
      iconOff: PixelIcon.musicOff,
      tooltipOn: l10n.settingsMusicOn,
      tooltipOff: l10n.settingsMusicOff,
      level: settings.musicLevel,
      onToggle: _cubit.toggleMusic,
      onChanged: (volume) => _cubit.setMusicVolume(volume, save: false),
      onChangeEnd: _cubit.setMusicVolume,
    );
  }

  Widget _sound(BuildContext context, Settings settings) {
    final l10n = context.l10n;
    return VolumeRowWidget(
      id: 'settings-sound',
      label: l10n.settingsSound,
      iconOn: PixelIcon.soundOn,
      iconOff: PixelIcon.soundOff,
      tooltipOn: l10n.settingsSoundOn,
      tooltipOff: l10n.settingsSoundOff,
      level: settings.soundLevel,
      onToggle: () async {
        await _cubit.toggleSound();
        _preview();
      },
      onChanged: (volume) => _cubit.setSoundVolume(volume, save: false),
      onChangeEnd: (volume) async {
        await _cubit.setSoundVolume(volume);
        _preview();
      },
    );
  }

  /// One pop at the new effects volume, so the player hears it.
  void _preview() {
    final level = _cubit.state.soundLevel;
    if (level > 0) {
      services.sound?.play(GameSound.board2, gain: audioGain(level));
    }
  }

  Widget _haptics(BuildContext context, Settings settings) {
    return _row(
      key: const ValueKey('settings-haptics'),
      icon: PixelIcon.vibrate,
      label: context.l10n.settingsHaptics,
      onTap: _cubit.toggleHaptics,
      trailing: PixelToggleWidget(
        value: settings.haptics,
        onChanged: (_) => _cubit.toggleHaptics(),
      ),
    );
  }

  Widget _language(BuildContext context, Settings settings) {
    final shown = appLanguageOf(Localizations.localeOf(context));
    return _row(
      key: const ValueKey('settings-language'),
      icon: PixelIcon.language,
      label: context.l10n.settingsLanguage,
      onTap: () async {
        final picked = await LanguageDialogWidget.show(
          context,
          settings.language,
        );
        if (picked == null) return;
        await _cubit.setLanguage(picked.isEmpty ? null : picked);
      },
      trailing: _chosen(shown.nativeName),
    );
  }

  Widget _scenery(BuildContext context, Settings settings) {
    final l10n = context.l10n;
    final auto = settings.scenePhase == null && settings.sceneWeather == null;
    final shown = auto
        ? l10n.sceneryAuto
        : [
            ScenerySheetWidget.labelOf(l10n, settings.scenePhase),
            ScenerySheetWidget.labelOf(l10n, settings.sceneWeather),
          ].join(' · ');
    return _row(
      key: const ValueKey('settings-scenery'),
      icon: PixelIcon.scenery,
      label: l10n.settingsScenery,
      onTap: () => Navigator.pop(context, _sceneryRoute),
      trailing: _chosen(shown),
    );
  }

  /// The current choice of a row that opens a list, and its arrow.
  Widget _chosen(String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 116),
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: PixelPalette.paperMuted),
          ),
        ),
        const SizedBox(width: 4),
        const PixelIconWidget(PixelIcon.next, size: 32),
      ],
    );
  }

  /// A setting on one line: icon, name, then [trailing] at the end.
  Widget _row({
    required Key key,
    required PixelIcon icon,
    required String label,
    required VoidCallback onTap,
    required Widget trailing,
  }) {
    return PixelPressableWidget(
      key: key,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Row(
          children: [
            const SizedBox(width: 8),
            PixelIconWidget(icon, size: 32),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                textAlign: TextAlign.start,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }

  Widget _privacy(BuildContext context) {
    final ads = services.ads;
    return ValueListenableBuilder(
      valueListenable: ads.privacyOptionsRequired,
      builder: (context, required, _) => required
          ? PixelButtonWidget(
              label: context.l10n.shopAdPrivacy,
              variant: PixelButtonVariant.link,
              onPressed: ads.showPrivacyOptions,
            )
          : const SizedBox.shrink(),
    );
  }
}
