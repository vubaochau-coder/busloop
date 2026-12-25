import 'dart:math' as math;
import 'dart:ui';

import '../../economy/passenger_skin.dart';

import '../layout/scene_layout.dart';
import '../scene/lot_scene.dart';
import '../sprites/sprite_sheet.dart';
import 'barrier_painter.dart';
import 'lock_painter.dart';
import 'winter_wear_painter.dart';

/// Draws the passenger columns, curb first, and the passengers jumping onto
/// buses (roadmap 4.8, 5): six rows in full, a seventh faded.
final class PassengerPainter {
  const PassengerPainter(
    this.layout, {
    this.winter = false,
    this.holiday = false,
    this.skin = PassengerSkin.classic,
  });

  final SceneLayout layout;

  /// Snowing: passengers wear hats and scarves (roadmap 6.2).
  final bool winter;

  /// Christmas: some of the hats are Santa hats.
  final bool holiday;

  /// The outfit passengers are drawn in (roadmap 10).
  final PassengerSkin skin;

  WinterWearPainter get _wear =>
      WinterWearPainter(holiday: holiday, hats: !skin.helmet);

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
        final opacity = row >= SceneLayout.visibleRows ? 0.35 : 1.0;
        final box = Rect.fromLTWH(l.columnX(c) - z / 2, top, z, z);
        canvas.drawImageRect(
          sheet.passengers[skin]![column[row]]!,
          const Rect.fromLTWH(0, 0, 16, 16),
          box,
          SpriteSheet.paintFor(opacity),
        );
        if (winter) {
          _wear.paint(canvas, c * 997 + column.length - row, box, opacity);
        }
        _held(canvas, scene, c, row, box, opacity);
      }
    }
    canvas.restore();
  }

  void paintHops(Canvas canvas, LotScene scene) {
    final l = layout;
    final sheet = SpriteSheet.instance;
    for (final hop in scene.hops) {
      if (!hop.started) continue;
      final k = hop.progressAt(scene.clock);
      final from = Offset(l.columnX(hop.column), l.curbY - l.zoneTile / 2);
      final to = scene.poseOf(hop.bus).center;
      final size = l.zoneTile + (l.busTile - l.zoneTile) * k;
      final at =
          Offset.lerp(from, to, k)! -
          Offset(0, math.sin(k * math.pi) * l.zoneTile * 0.9);
      final box = Rect.fromCenter(center: at, width: size, height: size);
      canvas.drawImageRect(
        sheet.passengers[skin]![hop.color]!,
        const Rect.fromLTWH(0, 0, 16, 16),
        box,
        SpriteSheet.paintFor(),
      );
      if (winter) {
        _wear.paint(canvas, hop.passenger, box);
      }
      final key = hop.key;
      if (key != null) {
        LockPainter(l.busTile).paintKeyOver(canvas, box, key, scene.clock);
      }
      final card = hop.card;
      if (card != null) {
        BarrierPainter.of(l).paintCardOver(canvas, box, card, scene.clock);
      }
    }
  }

  /// The key or card held by the passenger at [row] of [column], if any,
  /// floating over their head; it rings while their locked bus, or a bus
  /// behind their barrier, is tapped.
  void _held(
    Canvas canvas,
    LotScene scene,
    int column,
    int row,
    Rect box,
    double opacity,
  ) {
    final card = scene.barriers.cards[column][row];
    if (card != null) {
      BarrierPainter.of(layout).paintCardOver(
        canvas,
        box,
        card,
        scene.clock,
        glow: scene.barriers.nudgeOf(card, scene.clock),
        opacity: opacity,
      );
    }
    final key = scene.locks.keys[column][row];
    if (key == null) return;
    LockPainter(layout.busTile).paintKeyOver(
      canvas,
      box,
      key,
      scene.clock,
      glow: scene.locks.nudgeOf(key, scene.clock),
      opacity: opacity,
    );
  }
}
