import 'package:flutter/material.dart';

import '../../app_services.dart';
import '../../core/l10n_ext.dart';
import '../../core/title_font.dart';
import '../../economy/challenge_cup.dart';
import '../../economy/challenge_month.dart';
import '../../widgets/pixel_frame_painter.dart';
import '../../widgets/pixel_icon.dart';
import '../../widgets/pixel_icon_button_widget.dart';
import '../../widgets/pixel_icon_widget.dart';
import '../../widgets/pixel_loading_widget.dart';
import '../../widgets/pixel_palette.dart';
import 'widgets/cup_icons.dart';
import 'widgets/cup_month_card_widget.dart';

/// The cups of the daily challenge (roadmap 9): how many of each kind,
/// then a card for this month and every month played, the latest first.
class CupsScreen extends StatefulWidget {
  const CupsScreen({super.key, required this.services});

  final AppServices services;

  @override
  State<CupsScreen> createState() => _CupsScreenState();
}

class _CupsScreenState extends State<CupsScreen> {
  List<ChallengeMonth>? _months;

  @override
  void initState() {
    super.initState();
    widget.services.challenges.months().then((months) {
      if (mounted) setState(() => _months = months);
    });
  }

  @override
  Widget build(BuildContext context) {
    final months = _months;
    return Scaffold(
      backgroundColor: const Color(0xFF2A2F36),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _topBar(context),
            if (months == null)
              const Expanded(child: Center(child: PixelLoadingWidget()))
            else ...[
              _shelf(context, months),
              Expanded(child: _grid(months)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _topBar(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
    child: Row(
      children: [
        PixelIconButtonWidget(
          key: const ValueKey('cups-back'),
          icon: PixelIcon.back,
          tooltip: context.l10n.challengeBack,
          onPressed: () => Navigator.maybePop(context),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            context.l10n.cupsTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TitleFont.of(context, size: 24, color: PixelPalette.paper),
          ),
        ),
      ],
    ),
  );

  /// How many cups of each kind.
  Widget _shelf(BuildContext context, List<ChallengeMonth> months) {
    final l10n = context.l10n;
    int count(ChallengeCup cup) => months.where((m) => m.cup == cup).length;
    final kinds = [
      (ChallengeCup.gold, l10n.cupGold),
      (ChallengeCup.silver, l10n.cupSilver),
      (ChallengeCup.bronze, l10n.cupBronze),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: CustomPaint(
        painter: const PixelFramePainter(
          face: Color(0xFF3A4049),
          highlight: Color(0xFF555C66),
          depth: 2,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              for (final (cup, name) in kinds)
                Expanded(
                  child: Column(
                    children: [
                      PixelIconWidget(CupIcons.of(cup), size: 40),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '$name × ${count(cup)}',
                          style: const TextStyle(
                            color: PixelPalette.paper,
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _grid(List<ChallengeMonth> months) {
    final now = widget.services.clock();
    return GridView.count(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 0.92,
      children: [
        for (final month in months)
          CupMonthCardWidget(
            month: month,
            current: month.year == now.year && month.month == now.month,
          ),
      ],
    );
  }
}
