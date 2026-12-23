import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/l10n_ext.dart';
import '../../../data/settings.dart';
import '../../../l10n/app_localizations.dart';
import '../../../settings/scene_choice.dart';
import '../../../settings/settings_cubit.dart';
import '../../../widgets/pixel_button_widget.dart';
import '../../../widgets/pixel_palette.dart';
import '../../../widgets/pixel_sheet_widget.dart';
import 'scenery_tile_widget.dart';

/// Picks the scenery (roadmap 6.2): the time of day and the weather the
/// home screen and the levels are drawn in, each automatic or fixed. Each
/// choice is a still of the scene it gives: the times in clear weather,
/// whatever the weather picked; the weathers at the time picked.
class ScenerySheetWidget extends StatelessWidget {
  const ScenerySheetWidget({super.key, required this.cubit});

  final SettingsCubit cubit;

  /// Widest a tile gets, on tablets.
  static const double _maxTile = 96;

  static Future<void> show(BuildContext context, SettingsCubit cubit) =>
      PixelSheetWidget.show<void>(
        context,
        (_) => ScenerySheetWidget(cubit: cubit),
      );

  /// What the player reads for each scenery name; `null` is automatic.
  static String labelOf(AppLocalizations l10n, String? name) => switch (name) {
    'day' => l10n.sceneryDay,
    'dusk' => l10n.sceneryDusk,
    'night' => l10n.sceneryNight,
    'clear' => l10n.sceneryClear,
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
            (name) => settings.copyWith(
              scenePhase: () => name,
              sceneWeather: () => 'clear',
            ),
          ),
          const SizedBox(height: 12),
          _group(
            context,
            'scenery-weather',
            l10n.sceneryWeather,
            Settings.sceneWeathers,
            settings.sceneWeather,
            cubit.setSceneWeather,
            (name) => settings.copyWith(sceneWeather: () => name),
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
    Settings Function(String? name) withChoice,
  ) {
    final l10n = context.l10n;
    final now = DateTime.now();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          textAlign: TextAlign.start,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        LayoutBuilder(
          builder: (context, box) {
            // Four tiles fit a row; a shorter row keeps the same size.
            final side = (box.maxWidth / 4).clamp(0.0, _maxTile);
            return Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final name in <String?>[null, ...names])
                  SizedBox(
                    width: side,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: SceneryTileWidget(
                        key: ValueKey('$id-${name ?? 'auto'}'),
                        ambience: withChoice(name).ambienceAt(now),
                        label: labelOf(l10n, name),
                        selected: name == picked,
                        onTap: () => onPick(name),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
