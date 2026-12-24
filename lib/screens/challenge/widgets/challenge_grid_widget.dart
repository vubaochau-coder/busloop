import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../economy/challenge_month.dart';
import '../../../widgets/pixel_palette.dart';
import '../challenge_pop.dart';
import 'challenge_day_widget.dart';
import 'challenge_sparks_painter.dart';

/// The days of the month under the weekday names, weeks from Monday
/// (roadmap 9). Rows shrink to fit the room; the day [popping] turns into a
/// star by [pop] (0 to 1) and the ring of [target] pulses with [glow].
class ChallengeGridWidget extends StatelessWidget {
  const ChallengeGridWidget({
    super.key,
    required this.month,
    required this.target,
    required this.glow,
    this.popping,
    this.pop = 1,
    this.ringScale = 1,
  });

  final ChallengeMonth month;
  final int? target;
  final Color glow;
  final int? popping;
  final double pop;

  /// The bounce of the ring as it lands on [target].
  final double ringScale;

  static const _gap = 10.0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _weekdays(context),
        const SizedBox(height: 6),
        Expanded(child: LayoutBuilder(builder: _rows)),
      ],
    );
  }

  Widget _weekdays(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final symbols = DateFormat('EEE', locale).dateSymbols;
    final short = symbols.STANDALONESHORTWEEKDAYS;
    final names = short.every((name) => name.length <= 3)
        ? short
        : symbols.STANDALONENARROWWEEKDAYS;
    // Intl starts the week on Sunday; the calendar on Monday.
    final week = [...names.skip(1), names.first];
    return Row(
      children: [
        for (var i = 0; i < 7; i++)
          Expanded(
            child: Text(
              week[i],
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 13,
                color: i == 6
                    ? const Color(0xFFC0392B)
                    : PixelPalette.paperMuted,
              ),
            ),
          ),
      ],
    );
  }

  Widget _rows(BuildContext context, BoxConstraints box) {
    final lead = month.firstWeekday;
    final rows = (lead + month.days + 6) ~/ 7;
    final width = box.maxWidth / 7 - 6;
    final fit = (box.maxHeight - _gap * rows) / rows;
    final height = math.max(24.0, math.min(width / 0.74, fit));
    return Column(
      children: [
        for (var r = 0; r < rows; r++)
          Padding(
            padding: const EdgeInsets.only(bottom: _gap),
            child: SizedBox(
              height: height,
              child: Row(
                children: [
                  for (var c = 0; c < 7; c++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: _cell(r * 7 + c - lead + 1),
                      ),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _cell(int day) {
    if (day < 1 || day > month.days) return const SizedBox.shrink();
    final popping = day == this.popping;
    final ringed = day == target;
    final starred = popping ? pop >= ChallengePop.flip : month.isSolved(day);
    final sparks = popping ? ChallengePop.sparksAt(pop) : null;
    final cell = ChallengeDayWidget(
      key: ValueKey('challenge-day-$day'),
      day: day,
      solved: starred,
      locked: month.isLocked(day),
      today: day == month.today,
      glow: ringed ? glow : null,
      scale: popping
          ? ChallengePop.scaleAt(pop)
          : ringed
          ? ringScale
          : 1,
    );
    if (sparks == null) return cell;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(child: cell),
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(painter: ChallengeSparksPainter(sparks)),
          ),
        ),
      ],
    );
  }
}
