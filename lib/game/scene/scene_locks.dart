import 'dart:ui';

import '../../engine/model/bus.dart';
import '../../engine/model/lock_kind.dart';
import '../../engine/rules/board.dart';
import '../../engine/rules/board_event.dart';
import '../motion/route_planner.dart';
import '../painters/lock_painter.dart';
import 'hop.dart';
import 'key_flight.dart';
import 'lock_burst.dart';
import 'scene_effects.dart';

/// Locks and keys as the screen shows them (roadmap 4.12). The engine
/// opens a lock as soon as its key gets on a bus; the screen keeps the
/// lock until the key has flown from that bus to it.
final class SceneLocks {
  SceneLocks(Board board)
    : keys = [
        for (final column in board.columns)
          [for (final passenger in column.passengers) passenger.key],
      ],
      shown = {
        for (final bus in board.lot.buses)
          if (bus.lock != null) bus.id: bus.lock!,
      };

  /// Seconds a tapped locked bus calls out its key.
  static const double nudgeSeconds = 0.9;

  /// The key each passenger holds as shown, column by column from the
  /// curb out, like `LotScene.columns`.
  final List<List<LockKind?>> keys;

  /// Locks still drawn on buses in the lot, by bus id.
  final Map<int, LockKind> shown;

  final List<KeyFlight> flights = [];
  final List<LockBurst> bursts = [];

  /// Buses the engine has opened, by lock, until their key flies.
  final Map<LockKind, Bus> _opening = {};

  /// When a locked bus was last tapped, by lock.
  final Map<LockKind, double> _nudges = {};

  /// Plays the lock events of a command; [hops] are the passengers still
  /// to jump, to find where a dropped key stands on screen.
  void play(BoardEvent event, List<Hop> hops) {
    switch (event) {
      case BusUnlocked():
        _opening[event.lock] = event.bus;
      case KeyDropped():
        final waiting = hops.where(
          (hop) => !hop.started && hop.column == event.column,
        );
        final row = event.row + waiting.length;
        final column = keys[event.column];
        if (row < column.length) column[row] = null;
        shown.removeWhere((_, lock) => lock == event.lock);
      default:
    }
  }

  /// The player tapped the bus locked with [lock] at [now].
  void nudge(LockKind lock, double now) => _nudges[lock] = now;

  /// Share of the call-out left for [lock] at [now], 0 when none.
  double nudgeOf(LockKind lock, double now) {
    final at = _nudges[lock];
    if (at == null) return 0;
    final k = (now - at) / nudgeSeconds;
    return k < 0 || k >= 1 ? 0 : 1 - k;
  }

  /// The passenger of [hop] holding a key landed at [at]: the key flies
  /// to the lock it opens.
  void landed(Hop hop, Offset at, RoutePlanner planner, double now) {
    final key = hop.key;
    final bus = key == null ? null : _opening.remove(key);
    if (key == null || bus == null) return;
    final to = LockPainter.lockCenter(
      planner.lotPose(bus),
      bus.length,
      planner.layout.busTile,
    );
    flights.add(
      KeyFlight(lock: key, busId: bus.id, from: at, to: to, startAt: now),
    );
  }

  /// Keys that arrived open their lock: it springs off with chain links,
  /// sparks and a ring, and the bus bounces.
  void update(double now, SceneEffects effects, double tile) {
    for (final flight in flights) {
      if (flight.progressAt(now) < 1) continue;
      shown.remove(flight.busId);
      bursts.add(LockBurst(lock: flight.lock, at: flight.to, startAt: now));
      effects
        ..burst(flight.to, SceneEffects.piece, 10, tile * 3)
        ..burst(flight.to, SceneEffects.gold, 12, tile * 4)
        ..pop(flight.to, SceneEffects.gold, tile * 0.9, now)
        ..bounce(flight.busId, now, strength: 1.3, seconds: 0.4)
        ..sparkle(flight.busId, now);
    }
    flights.removeWhere((flight) => flight.progressAt(now) >= 1);
    bursts.removeWhere((burst) => burst.progressAt(now) >= 1);
  }
}
