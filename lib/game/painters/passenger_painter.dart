import 'dart:math' as math;
import 'dart:ui';

import '../layout/scene_layout.dart';
import '../scene/lot_scene.dart';
import '../sprites/sprite_sheet.dart';

/// Draws the passenger columns, curb first, and the passengers jumping onto
/// buses (roadmap 4.8, 5): six rows in full, a seventh faded.
final class PassengerPainter {
  const PassengerPainter(this.layout);

  final SceneLayout layout;

  void paintColumns(Canvas canvas, LotScene scene) {
    final l = layout;
    final z = l.zoneTile;
    final sheet = SpriteSheet.instance;
    canvas
      ..save()
      ..clipRect(Rect.fromLTRB(0, 0, l.size.width, l.curbY));
    for (var c = 0; c < scene.columns.length; c++) {
      final column = scene.columns[c];
      final shown = math.min(column.length, SceneLayout.visibleRows + 1);
      for (var row = 0; row < shown; row++) {
        final top = l.curbY - (row + 1 + scene.drops[c]) * z;
        final faded = row >= SceneLayout.visibleRows;
        canvas.drawImageRect(
          sheet.passengers[column[row]]!,
          const Rect.fromLTWH(0, 0, 16, 16),
          Rect.fromLTWH(l.columnX(c) - z / 2, top, z, z),
          SpriteSheet.paintFor(faded ? 0.35 : 1),
        );
      }
    }
    canvas.restore();
  }

  void paintHops(Canvas canvas, LotScene scene) {
    final l = layout;
    final sheet = SpriteSheet.instance;
    for (final hop in scene.hops) {
      if (!hop.started) continue;
      final k = ((scene.clock - hop.startAt) / 0.3).clamp(0.0, 1.0);
      final from = Offset(l.columnX(hop.column), l.curbY - l.zoneTile / 2);
      final to = scene.poseOf(hop.bus).center;
      final size = l.zoneTile + (l.tile - l.zoneTile) * k;
      final at =
          Offset.lerp(from, to, k)! -
          Offset(0, math.sin(k * math.pi) * l.zoneTile * 0.9);
      canvas.drawImageRect(
        sheet.passengers[hop.color]!,
        const Rect.fromLTWH(0, 0, 16, 16),
        Rect.fromCenter(center: at, width: size, height: size),
        SpriteSheet.paintFor(),
      );
    }
  }
}
