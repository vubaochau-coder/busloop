import 'package:flutter/material.dart';

import '../../../core/l10n_ext.dart';
import '../../../data/mechanic.dart';
import '../../../widgets/pixel_button_widget.dart';
import 'barrier_demo_painter.dart';
import 'hidden_bus_demo_painter.dart';
import 'locked_bus_demo_painter.dart';
import 'sheet_overlay_widget.dart';

/// Explains a mechanic the first time a level brings it (roadmap 4.9):
/// a "New mechanic" tag, its name, a picture of how it works and a line
/// of help.
class MechanicWidget extends StatelessWidget {
  const MechanicWidget({
    super.key,
    required this.mechanic,
    required this.onDone,
  });

  final Mechanic mechanic;
  final VoidCallback onDone;

  static const _tagColor = Color(0xFFE0760D);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (title, help, hint, picture) = switch (mechanic) {
      Mechanic.hiddenBus => (
        l10n.hiddenBusTitle,
        l10n.hiddenBusHelp,
        l10n.hiddenBusHint,
        const HiddenBusDemoPainter(),
      ),
      Mechanic.lockedBus => (
        l10n.lockedBusTitle,
        l10n.lockedBusHelp,
        l10n.lockedBusHint,
        const LockedBusDemoPainter(),
      ),
      Mechanic.barrier => (
        l10n.barrierTitle,
        l10n.barrierHelp,
        l10n.barrierHint,
        const BarrierDemoPainter(),
      ),
    };
    return SheetOverlayWidget(
      leading: _tag(l10n.mechanicNew),
      title: title,
      children: [
        SizedBox(height: 132, child: CustomPaint(painter: picture)),
        const SizedBox(height: 12),
        Text(
          help,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text(hint),
        const SizedBox(height: 16),
        PixelButtonWidget(label: l10n.boosterHelpOk, onPressed: onDone),
      ],
    );
  }

  Widget _tag(String text) => Container(
    margin: const EdgeInsets.only(bottom: 6),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
    color: _tagColor,
    child: Text(
      text.toUpperCase(),
      style: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w900,
        fontSize: 13,
        letterSpacing: 1,
      ),
    ),
  );
}
