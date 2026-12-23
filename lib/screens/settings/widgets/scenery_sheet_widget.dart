import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/l10n_ext.dart';
import '../../../data/settings.dart';
import '../../../l10n/app_localizations.dart';
import '../../../settings/settings_cubit.dart';
import '../../../widgets/pixel_button_widget.dart';
import '../../../widgets/pixel_palette.dart';
import '../../../widgets/pixel_pressable_widget.dart';
import '../../../widgets/pixel_sheet_widget.dart';

/// Picks the scenery (roadmap 6.2): the time of day and the weather the
/// home screen and the levels are drawn in, each automatic or fixed. A
/// choice applies at once, so the scene behind the sheets changes.
class ScenerySheetWidget extends StatelessWidget {
  const ScenerySheetWidget({super.key, required this.cubit});

  final SettingsCubit cubit;

  static Future<void> show(BuildContext context, SettingsCubit cubit) =>
      PixelSheetWidget.show<void>(
        context,
        (_) => ScenerySheetWidget(cubit: cubit),
        barrierColor: Colors.transparent,
      );

  /// What the player reads for each scenery name; `null` is automatic.
  static String labelOf(AppLocalizations l10n, String? name) => switch (name) {
    'day' => l10n.sceneryDay,
    'dusk' => l10n.sceneryDusk,
    'night' => l10n.sceneryNight,
    'clear' => l10n.sceneryClear,
    'rain' => l10n.sceneryRain,
    'snow' => l10n.scenerySnow,
    _ => l10n.sceneryAuto,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<SettingsCubit, Settings>(
      bloc: cubit,
      builder: (context, settings) => PixelSheetWidget(
        title: l10n.settingsScenery,
        children: [
          _group(
            context,
            'scenery-time',
            l10n.sceneryTime,
            Settings.scenePhases,
            settings.scenePhase,
            cubit.setScenePhase,
          ),
          const SizedBox(height: 12),
          _group(
            context,
            'scenery-weather',
            l10n.sceneryWeather,
            Settings.sceneWeathers,
            settings.sceneWeather,
            cubit.setSceneWeather,
          ),
          const SizedBox(height: 10),
          Text(
            l10n.sceneryAutoHint,
            style: const TextStyle(color: PixelPalette.paperMuted),
          ),
          const SizedBox(height: 12),
          PixelButtonWidget(
            key: const ValueKey('scenery-done'),
            label: l10n.settingsDone,
            onPressed: () => Navigator.maybePop(context),
          ),
        ],
      ),
    );
  }

  /// A titled row of four choices: automatic, then [names].
  Widget _group(
    BuildContext context,
    String id,
    String title,
    List<String> names,
    String? picked,
    Future<void> Function(String? name) onPick,
  ) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          textAlign: TextAlign.start,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            for (final name in <String?>[null, ...names])
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: _choice(
                    ValueKey('$id-${name ?? 'auto'}'),
                    labelOf(l10n, name),
                    selected: name == picked,
                    onTap: () => onPick(name),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _choice(
    Key key,
    String label, {
    required bool selected,
    required VoidCallback onTap,
  }) {
    return PixelPressableWidget(
      key: key,
      color: selected ? PixelPressableWidget.pickedColor : null,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
