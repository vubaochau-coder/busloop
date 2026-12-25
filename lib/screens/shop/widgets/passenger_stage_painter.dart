import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

import '../../../economy/passenger_skin.dart';
import '../../../engine/model/bus_color.dart';
import 'passenger_skin_preview_painter.dart';

/// The passenger skin tried on the stage of the shop (roadmap 10): one
/// passenger of each bus color waiting on the pavement, hopping one after
/// the other. [seconds] is the clock of the stage.
class PassengerStagePainter extends CustomPainter {
  PassengerStagePainter(this.skin, this.seconds, {required this.dpr})
    : super(repaint: seconds);

  final PassengerSkin skin;
  final ValueListenable<double> seconds;
  final double dpr;

  static const _grass = Color(0xFF6FAE4E);
  static const _pavement = Color(0xFFD9D4C6);
  static const _joint = Color(0xFFC4BEAE);
  static const _shadow = Color(0x33000000);
  static const double _margin = 12;

  /// Seconds between two hops, the length of one and its height.
  static const double _gap = 0.35;
  static const double _hop = 0.45;
  static const double _height = 12;

  /// How high passenger [index] is at [now].
  static double heightOf(int index, double now) {
    final round = (BusColor.values.length + 2) * _gap;
    final since = now % round - index * _gap;
    if (since < 0 || since > _hop) return 0;
    return math.sin(since / _hop * math.pi) * _height;
  }

  @override
  void paint(Canvas canvas, Size size) {
    _ground(canvas, size);
    final shadow = Paint()..color = _shadow;
    const colors = BusColor.values;
    // Whole pixels, as big as six passengers side by side can be.
    final pixel = (size.width / (colors.length * 17)).floorToDouble().clamp(
      1.0,
      4.0,
    );
    for (var i = 0; i < colors.length; i++) {
      final center = Offset(
        size.width / 2 + (i - (colors.length - 1) / 2) * pixel * 17,
        size.height / 2 + 6,
      );
      canvas.drawRect(
        Rect.fromCenter(
          center: center + Offset(0, 7.5 * pixel),
          width: 9 * pixel,
          height: 2 * pixel,
        ),
        shadow,
      );
      PassengerSkinPreviewPainter.paintAt(
        canvas,
        skin,
        colors[i],
        center - Offset(0, heightOf(i, seconds.value)),
        pixel,
        dpr: dpr,
      );
    }
  }

  void _ground(Canvas canvas, Size size) {
    final fill = Paint()..color = _grass;
    canvas.drawRect(Offset.zero & size, fill);
    final pavement = Rect.fromLTRB(
      0,
      _margin,
      size.width,
      size.height - _margin,
    );
    canvas.drawRect(pavement, fill..color = _pavement);
    fill.color = _joint;
    for (var x = 36.0; x < size.width; x += 36) {
      canvas.drawRect(Rect.fromLTWH(x, _margin, 2, pavement.height), fill);
    }
    canvas.drawRect(Rect.fromLTWH(0, size.height / 2 - 1, size.width, 2), fill);
  }

  @override
  bool shouldRepaint(PassengerStagePainter oldDelegate) =>
      oldDelegate.skin != skin || oldDelegate.dpr != dpr;
}
