import 'dart:ui';

import '../rect_road_geometry.dart';

/// Draws the zone floor, the 2-tile road (loop, entry and exit) and the
/// dashed curb line. Placeholder shapes until stage 6.
final class RoadPainter {
  RoadPainter(this.geometry);

  final RectRoadGeometry geometry;

  static const _road = Color(0xFF4A4E5A);
  static const _zone = Color(0xFFEDE3CF);
  static const _lineColor = Color(0xCCFFFFFF);
  static const _curb = Color(0xFFF2C14E);

  void paint(Canvas canvas) {
    final layout = geometry.layout;
    final w = layout.columnCount.toDouble();
    final h = layout.visibleRows.toDouble();
    final road = Paint()
      ..color = _road
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(_path(geometry.entryOutline(24)), road);
    final exitStart = geometry.onExit(0).position;
    canvas.drawLine(exitStart, exitStart + Offset(geometry.width, 0), road);
    canvas.drawPath(_path(geometry.loopOutline(160))..close(), road);
    canvas.drawRect(Rect.fromLTWH(2, 2, w, h), Paint()..color = _zone);
    _dashed(canvas, geometry.loopOutline(160), _lineColor, 0.08);
    _dashed(
      canvas,
      [Offset(2, h + 2.06), Offset(2 + w, h + 2.06)],
      _curb,
      0.12,
    );
  }

  static Path _path(List<Offset> points) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }
    return path;
  }

  /// A dashed polyline: dashes 0.4 tiles long, 0.4 apart.
  static void _dashed(
    Canvas canvas,
    List<Offset> points,
    Color color,
    double width,
  ) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;
    for (final metric in _path(points).computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 0.8) {
        canvas.drawPath(metric.extractPath(d, d + 0.4), paint);
      }
    }
  }
}
