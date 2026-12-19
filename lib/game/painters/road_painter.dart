import 'dart:ui';

import '../rect_road_geometry.dart';

/// Draws the zone floor, the 2-tile road (loop, entry and exit) with dashed
/// center lines, and the bus-stop box where buses pick passengers up.
/// Placeholder shapes until stage 6.
final class RoadPainter {
  RoadPainter(this.geometry);

  final RectRoadGeometry geometry;

  static const _road = Color(0xFF30343C);
  static const _zone = Color(0xFF7C8494);
  static const _grid = Color(0xFF8B93A1);
  static const _lineColor = Color(0xB3FFFFFF);
  static const _stop = Color(0x80F2C14E);
  static const _stopFloor = Color(0xFF34373C);

  void paint(Canvas canvas) {
    final layout = geometry.layout;
    final w = layout.columnCount.toDouble();
    final h = layout.visibleRows.toDouble();
    _paintRoad(canvas, h);
    _paintZone(canvas, w, h);
    _dashed(canvas, geometry.loopOutline(160), _lineColor, 0.08);
    _dashed(canvas, geometry.entryOutline(24), _lineColor, 0.08);
    final exitStart = geometry.onExit(0).position;
    _dashed(
      canvas,
      [exitStart, exitStart + Offset(geometry.width, 0)],
      _lineColor,
      0.08,
    );
    _paintStop(canvas, w, h);
  }

  void _paintRoad(Canvas canvas, double h) {
    final road = Paint()
      ..color = _road
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawPath(_path(geometry.entryOutline(24)), road);
    final exitStart = geometry.onExit(0).position;
    canvas.drawLine(exitStart, exitStart + Offset(geometry.width, 0), road);
    canvas.drawPath(_path(geometry.loopOutline(160))..close(), road);
    // The entry joins the loop at its bottom-left corner: fill the square
    // so the joint has no cut corner.
    canvas.drawRect(Rect.fromLTWH(0, h + 2, 2, 2), Paint()..color = _road);
  }

  static void _paintZone(Canvas canvas, double w, double h) {
    canvas.drawRect(Rect.fromLTWH(2, 2, w, h), Paint()..color = _zone);
    final grid = Paint()
      ..color = _grid
      ..strokeWidth = 0.05;
    for (var c = 1; c < w; c++) {
      canvas.drawLine(Offset(2.0 + c, 2), Offset(2.0 + c, 2 + h), grid);
    }
    for (var r = 1; r < h; r++) {
      canvas.drawLine(Offset(2, 2.0 + r), Offset(2 + w, 2.0 + r), grid);
    }
  }

  /// The bus stop: a faint yellow box on the bottom road, under the curb
  /// row, with hatched ends, like a bus bay painted on a real street.
  static void _paintStop(Canvas canvas, double w, double h) {
    final box = Rect.fromLTWH(2, h + 2.15, w, 1.7);
    canvas.drawRect(box, Paint()..color = _stopFloor);
    final line = Paint()
      ..color = _stop
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.08;
    canvas.drawRect(box, line);
    for (final left in [box.left, box.right - 0.8]) {
      canvas.save();
      canvas.clipRect(Rect.fromLTWH(left, box.top, 0.8, box.height));
      for (var x = -2.0; x < 1; x += 0.4) {
        canvas.drawLine(
          Offset(left + x, box.bottom),
          Offset(left + x + box.height, box.top),
          line,
        );
      }
      canvas.restore();
    }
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
