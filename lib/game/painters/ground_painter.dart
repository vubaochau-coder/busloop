import 'dart:ui';

import '../layout/scene_layout.dart';
import 'fence_painter.dart';
import 'station_painter.dart';

/// The ground of the scene (roadmap 5, 6.2): grass zone with column
/// stripes, curb line, station with its bay frames, roads, the lot grid
/// and the fence between the road and the ring.
final class GroundPainter {
  const GroundPainter(this.layout);

  final SceneLayout layout;

  static const _background = Color(0xFF2A2F36);
  static const _grass = Color(0xFF3D6B4F);
  static const _stripe = Color(0x1F000000);
  static const _curb = Color(0xFFC9B98F);
  static const _stationColor = Color(0xFF4A4F57);
  static const _road = Color(0xFF30343B);
  static const _dash = Color(0x8CE8E2CF);
  static const _lot = Color(0xFF3A3F47);
  static const _grid = Color(0x14FFFFFF);

  void paint(Canvas canvas, int bayCount, Color bayLine) {
    final l = layout;
    final width = l.size.width;
    final fill = Paint();
    canvas.drawRect(Offset.zero & l.size, fill..color = _background);
    canvas.drawRect(Rect.fromLTRB(0, 0, width, l.curbY), fill..color = _grass);
    fill.color = _stripe;
    for (var c = 0; c < l.columnCount; c += 2) {
      final left = l.zoneLeft + c * l.zoneTile;
      canvas.drawRect(
        Rect.fromLTWH(left, l.zoneTop, l.zoneTile, l.curbY - l.zoneTop),
        fill,
      );
    }
    _paintStation(canvas, bayCount, bayLine);
    canvas.drawRect(
      Rect.fromLTWH(0, l.curbY, width, l.zoneTile * 0.15),
      fill..color = _curb,
    );
    _roads(canvas);
    _lotGrid(canvas);
    FencePainter(l).paint(canvas);
  }

  void _paintStation(Canvas canvas, int bayCount, Color line) {
    final l = layout;
    canvas.drawRect(
      Rect.fromLTRB(0, l.curbY, l.size.width, l.stationBottom),
      Paint()..color = _stationColor,
    );
    StationPainter(l).paint(canvas, bayCount, line);
  }

  /// The road Đ across the screen and the ring T, R, B, L around the lot.
  void _roads(Canvas canvas) {
    final l = layout;
    final paint = Paint()..color = _road;
    final half = l.ring / 2;
    final left = l.ringLeftX - half;
    final right = l.ringRightX + half;
    final top = l.roadBottom;
    final bottom = l.lotBottom + l.ring;
    canvas
      ..drawRect(Rect.fromLTWH(0, l.roadTop, l.size.width, l.roadHeight), paint)
      ..drawRect(Rect.fromLTRB(left, top, right, top + l.ring), paint)
      ..drawRect(Rect.fromLTRB(left, l.lotBottom, right, bottom), paint)
      ..drawRect(Rect.fromLTRB(left, top, left + l.ring, bottom), paint)
      ..drawRect(Rect.fromLTRB(right - l.ring, top, right, bottom), paint);
    paint.color = _dash;
    final y = l.roadCenterY - 1;
    for (var x = 6.0; x < l.size.width; x += 22) {
      canvas.drawRect(Rect.fromLTWH(x, y, 10, 2), paint);
    }
  }

  void _lotGrid(Canvas canvas) {
    final l = layout;
    final lot = Rect.fromLTWH(
      l.lotLeft,
      l.lotTop,
      l.lotWidth * l.tile,
      l.lotHeight * l.tile,
    );
    final paint = Paint()..color = _lot;
    canvas.drawRect(lot, paint);
    paint.color = _grid;
    for (var x = 1; x < l.lotWidth; x++) {
      canvas.drawRect(
        Rect.fromLTWH(lot.left + x * l.tile, lot.top, 1, lot.height),
        paint,
      );
    }
    for (var y = 1; y < l.lotHeight; y++) {
      canvas.drawRect(
        Rect.fromLTWH(lot.left, lot.top + y * l.tile, lot.width, 1),
        paint,
      );
    }
  }
}
