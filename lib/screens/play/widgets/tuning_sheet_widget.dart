import 'package:flutter/material.dart';

import '../prototype_tuning.dart';

/// Sliders to tune the feel while testing the prototype; "Áp dụng" restarts
/// the level with the new values.
class TuningSheetWidget extends StatefulWidget {
  const TuningSheetWidget({super.key, required this.initial});

  final PrototypeTuning initial;

  @override
  State<TuningSheetWidget> createState() => _TuningSheetWidgetState();
}

class _TuningSheetWidgetState extends State<TuningSheetWidget> {
  late PrototypeTuning _tuning = widget.initial;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _slider(
              'Tốc độ xe: ${_tuning.busTilesPerSecond.toStringAsFixed(1)} ô/giây',
              _tuning.busTilesPerSecond,
              2,
              8,
              (v) => _tuning = _tuning.copyWith(busTilesPerSecond: v),
            ),
            _slider(
              'Trọng lực: ${_tuning.gravityTilesPerSecond2.round()} ô/giây²',
              _tuning.gravityTilesPerSecond2,
              10,
              100,
              (v) => _tuning = _tuning.copyWith(gravityTilesPerSecond2: v),
            ),
            _slider(
              'Nhịp đón: ${_tuning.boardIntervalTicks} tick '
              '(${(_tuning.boardIntervalTicks * 1000 / 60).round()} ms)',
              _tuning.boardIntervalTicks.toDouble(),
              2,
              12,
              (v) => _tuning = _tuning.copyWith(boardIntervalTicks: v.round()),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () =>
                      setState(() => _tuning = const PrototypeTuning()),
                  child: const Text('Mặc định'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(context, _tuning),
                  child: const Text('Áp dụng'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _slider(
    String label,
    double value,
    double min,
    double max,
    void Function(double) apply,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label),
      Slider(
        value: value.clamp(min, max),
        min: min,
        max: max,
        onChanged: (v) => setState(() => apply(v)),
      ),
    ],
  );
}
