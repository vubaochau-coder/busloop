import 'dart:ui';

import '../layout/scene_layout.dart';

/// The floor passengers stand on (roadmap 6.2): light grey paving tiles,
/// every other column a shade darker so columns stay easy to tell apart,
/// and a metal railing on each side, set apart from the grass.
final class ZoneFloorPainter {
  const ZoneFloorPainter(this.layout);

  final SceneLayout layout;

  static const _paving = Color(0xFFCDD1D6);
  static const _pavingLight = Color(0xFFDADDE1);
  static const _grout = Color(0x1A000000);
  static const _stripe = Color(0x0F000000);
  static const _railBase = Color(0xFF5B616B);
  static const _rail = Color(0xFFB9C0C9);
  static const _railShine = Color(0xFFE6EAEE);
  static const _post = Color(0xFF3E434B);
  static const _shadow = Color(0x33000000);

  /// One sprite pixel of the zone.
  double get _px => layout.zoneTile / 16;

  void paint(Canvas canvas) {
    final floor = layout.zoneFloor;
    final fill = Paint();
    canvas
      ..save()
      ..clipRect(floor);
    canvas.drawRect(floor, fill..color = _paving);
    _tiles(canvas, floor, fill);
    _stripes(canvas, floor, fill);
    canvas.restore();
    _railing(
      canvas,
      Rect.fromLTRB(floor.left, floor.top, layout.zoneLeft, floor.bottom),
      fill,
    );
    final right = layout.zoneLeft + layout.zoneWidth;
    _railing(
      canvas,
      Rect.fromLTRB(right, floor.top, floor.right, floor.bottom),
      fill,
    );
  }

  /// Square paving tiles half a zone tile wide, lined up with the columns,
  /// in a checker of two greys with thin grout lines.
  void _tiles(Canvas canvas, Rect floor, Paint fill) {
    final size = layout.zoneTile / 2;
    final rows = ((floor.height) / size).ceil();
    final first = ((floor.left - layout.zoneLeft) / size).floor();
    final last = ((floor.right - layout.zoneLeft) / size).ceil();
    for (var row = 0; row < rows; row++) {
      final top = floor.bottom - (row + 1) * size;
      for (var x = first; x < last; x++) {
        final left = layout.zoneLeft + x * size;
        if ((row + x).isEven) {
          canvas.drawRect(
            Rect.fromLTWH(left, top, size, size),
            fill..color = _pavingLight,
          );
        }
        canvas.drawRect(
          Rect.fromLTWH(left, top, _px, size),
          fill..color = _grout,
        );
      }
      canvas.drawRect(Rect.fromLTWH(floor.left, top, floor.width, _px), fill);
    }
  }

  void _stripes(Canvas canvas, Rect floor, Paint fill) {
    fill.color = _stripe;
    for (var c = 0; c < layout.columnCount; c += 2) {
      final left = layout.zoneLeft + c * layout.zoneTile;
      canvas.drawRect(
        Rect.fromLTRB(left, floor.top, left + layout.zoneTile, floor.bottom),
        fill,
      );
    }
  }

  /// A railing seen from above in [strip]: a dark base, a metal rail with
  /// a shine line, posts every half zone tile and a shadow on the grass.
  void _railing(Canvas canvas, Rect strip, Paint fill) {
    if (strip.width < _px * 2) return;
    final mid = strip.center.dx;
    final base = Rect.fromCenter(
      center: Offset(mid, strip.center.dy),
      width: _px * 4,
      height: strip.height,
    );
    canvas
      ..drawRect(base.shift(Offset(_px, 0)), fill..color = _shadow)
      ..drawRect(base, fill..color = _railBase);
    final rail = Rect.fromLTWH(mid - _px, strip.top, _px * 2, strip.height);
    canvas
      ..drawRect(rail, fill..color = _rail)
      ..drawRect(
        Rect.fromLTWH(rail.left, rail.top, _px, rail.height),
        fill..color = _railShine,
      );
    final step = layout.zoneTile / 2;
    fill.color = _post;
    for (var y = strip.bottom - step / 2; y > strip.top; y -= step) {
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(mid, y),
          width: _px * 4,
          height: _px * 3,
        ),
        fill,
      );
    }
  }
}
