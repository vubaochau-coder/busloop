import 'package:flutter/painting.dart';

import '../../engine/model/station.dart';
import '../layout/scene_layout.dart';
import '../station/bay_lock.dart';
import '../station/station_look.dart';
import '../../widgets/pixel_icon.dart';
import '../../widgets/pixel_icon_painter.dart';

/// The bay places of the station (roadmap 4.10): all [Station.maxBays]
/// are drawn. Open bays are dashed frames in the warning color of the
/// station (the VIP one with a crown); locked bays show a padlock and
/// their price, or an ad when the player is short of coins; the VIP place
/// shows a crown until the Premium pack is bought.
final class StationPainter {
  const StationPainter(this.layout);

  final SceneLayout layout;

  static const _lockedFill = Color(0xFF3F434B);
  static const _lockedLine = Color(0xFF7E848E);
  static const _vipFill = Color(0xFF3A3346);
  static const _gold = Color(0xFFF2C94C);

  static final Map<String, TextPainter> _texts = {};

  double get _pixel => layout.tile / 16;

  void paint(Canvas canvas, StationLook look, Color line) {
    for (var bay = 0; bay < Station.maxBays; bay++) {
      final frame = layout.bayFrame(bay);
      switch (look.lockOf(bay)) {
        case BayLock.open:
          if (bay == look.vipBay) _icon(canvas, PixelIcon.crown, frame, 26, 12);
          _dashed(canvas, frame, line);
        case BayLock.paid:
          _locked(canvas, frame, _lockedFill, _lockedLine);
          _icon(canvas, PixelIcon.lock, frame, 14, 11);
          if (look.byAd) {
            _icon(canvas, PixelIcon.ad, frame, 32, 14);
          } else {
            _icon(canvas, PixelIcon.coin, frame, 28, 11);
            _text(canvas, '${look.price}', frame, 40, const Color(0xFFFFFFFF));
          }
        case BayLock.premium:
          _locked(canvas, frame, _vipFill, _gold);
          _icon(canvas, PixelIcon.crown, frame, 20, 14);
          _text(canvas, 'VIP', frame, 33, _gold);
        case BayLock.closed:
          _locked(canvas, frame, _lockedFill, _lockedLine);
          _icon(canvas, PixelIcon.lock, frame, 26, 11);
      }
    }
  }

  void _locked(Canvas canvas, Rect frame, Color fill, Color line) {
    canvas.drawRect(frame, Paint()..color = fill);
    _dashed(canvas, frame, line);
  }

  /// A frame of dashes 3 sprite pixels long, 2 apart, 1 pixel thick.
  void _dashed(Canvas canvas, Rect frame, Color color) {
    final pixel = _pixel;
    final paint = Paint()..color = color;
    final thick = pixel < 1.5 ? 1.5 : pixel;
    void run(Offset from, Offset step, double length) {
      for (var at = 0.0; at < length; at += 5 * pixel) {
        final dash = (length - at).clamp(0.0, 3 * pixel);
        final start = from + step * at;
        final end = start + step * dash;
        canvas.drawRect(
          Rect.fromPoints(start, end + Offset(thick, thick)),
          paint,
        );
      }
    }

    final w = frame.width - thick;
    final h = frame.height - thick;
    run(frame.topLeft, const Offset(1, 0), w);
    run(frame.topLeft + Offset(0, h), const Offset(1, 0), w);
    run(frame.topLeft, const Offset(0, 1), h);
    run(frame.topLeft + Offset(w, 0), const Offset(0, 1), h);
  }

  /// Paints [icon], [size] sprite pixels square, centered across [frame],
  /// its middle [y] sprite pixels below the top of the frame.
  void _icon(Canvas canvas, PixelIcon icon, Rect frame, double y, double size) {
    final side = size * _pixel;
    canvas
      ..save()
      ..translate(
        frame.center.dx - side / 2,
        frame.top + y * _pixel - side / 2,
      );
    PixelIconPainter(icon).paint(canvas, Size(side, side));
    canvas.restore();
  }

  /// [text] in Nunito ExtraBold, centered across [frame], its middle [y]
  /// sprite pixels below the top. Laid-out texts are kept for reuse.
  void _text(Canvas canvas, String text, Rect frame, double y, Color color) {
    final size = (_pixel * 7).roundToDouble();
    final painter = _texts.putIfAbsent(
      '$text|$size|${color.toARGB32()}',
      () => TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontFamily: 'Nunito',
            fontWeight: FontWeight.w800,
            fontSize: size,
            height: 1,
            color: color,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(),
    );
    painter.paint(
      canvas,
      Offset(
        frame.center.dx - painter.width / 2,
        frame.top + y * _pixel - painter.height / 2,
      ),
    );
  }
}
