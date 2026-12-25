import 'dart:ui';

import '../../engine/model/barrier.dart';
import '../../engine/model/bus.dart';
import '../../engine/model/lock_kind.dart';
import '../../engine/rules/board.dart';
import '../../engine/rules/board_event.dart';
import '../layout/scene_layout.dart';
import '../painters/barrier_painter.dart';
import 'hop.dart';
import 'key_flight.dart';
import 'scene_effects.dart';

/// Barriers and cards as the screen shows them (roadmap 4.12). The engine
/// opens a barrier as soon as its card gets on a bus; the screen keeps it
/// shut until the card has flown from that bus to its post, unless a bus
/// drives through first.
final class SceneBarriers {
  SceneBarriers(Board board)
    : cards = [
        for (final column in board.columns)
          [for (final passenger in column.passengers) passenger.card],
      ],
      barriers = {
        for (final barrier in board.lot.barriers) barrier.lock: barrier,
      },
      _width = board.lot.width,
      _height = board.lot.height;

  /// Seconds a barrier takes to lift, and a tapped barrier shakes.
  static const double liftSeconds = 0.35;
  static const double nudgeSeconds = 0.9;

  /// The card each passenger holds as shown, column by column from the
  /// curb out, like `LotScene.columns`.
  final List<List<LockKind?>> cards;

  /// Every barrier of the level, shut or open, by kind.
  final Map<LockKind, Barrier> barriers;

  /// Cards in the air, flying to their post (a [KeyFlight] with no bus).
  final List<KeyFlight> flights = [];

  final int _width;
  final int _height;

  /// When each barrier started to lift, by kind.
  final Map<LockKind, double> _liftedAt = {};

  /// Barriers the engine has opened whose card has not arrived yet.
  final Set<LockKind> _opening = {};

  /// When a bus stuck behind a barrier was last tapped, by kind.
  final Map<LockKind, double> _nudges = {};

  /// Shows the barriers of [level] that were open before this scene began
  /// (an unfinished level) lifted.
  void addOpen(Iterable<Barrier> level) {
    for (final barrier in level) {
      if (barriers.containsKey(barrier.lock)) continue;
      barriers[barrier.lock] = barrier;
      _liftedAt[barrier.lock] = -liftSeconds;
    }
  }

  /// Plays a barrier event of a command.
  void play(BoardEvent event) {
    if (event is BarrierOpened) _opening.add(event.barrier.lock);
  }

  /// [bus] drove off at [now]: a barrier in its way that the engine has
  /// opened lifts at once, card or not.
  void passing(Bus bus, double now) {
    for (final lock in _opening.toList()) {
      if (_crosses(bus, barriers[lock]!)) _lift(lock, now);
    }
  }

  /// The player tapped a bus stuck behind the barrier of [lock] at [now].
  void nudge(LockKind lock, double now) => _nudges[lock] = now;

  /// Share of the call-out left for [lock] at [now], 0 when none.
  double nudgeOf(LockKind lock, double now) {
    final at = _nudges[lock];
    if (at == null) return 0;
    final k = (now - at) / nudgeSeconds;
    return k < 0 || k >= 1 ? 0 : 1 - k;
  }

  /// How far the barrier of [lock] has lifted at [now], from 0 (shut) to
  /// 1 (open).
  double liftOf(LockKind lock, double now) {
    final at = _liftedAt[lock];
    if (at == null) return 0;
    return ((now - at) / liftSeconds).clamp(0.0, 1.0);
  }

  /// The passenger of [hop] holding a card landed at [at]: the card flies
  /// to the post of its barrier.
  void landed(Hop hop, Offset at, SceneLayout layout, double now) {
    final card = hop.card;
    if (card == null || !_opening.contains(card)) return;
    flights.add(
      KeyFlight(
        lock: card,
        busId: -1,
        from: at,
        to: BarrierPainter.postCenter(barriers[card]!, layout),
        startAt: now,
      ),
    );
  }

  /// Cards that arrived lift their barrier with a green flash.
  void update(double now, SceneEffects effects, double tile) {
    for (final flight in flights) {
      if (flight.progressAt(now) < 1) continue;
      if (_opening.contains(flight.lock)) _lift(flight.lock, now);
      effects
        ..burst(flight.to, SceneEffects.gold, 12, tile * 4)
        ..pop(flight.to, const Color(0xFF3CCB5A), tile * 0.9, now);
    }
    flights.removeWhere((flight) => flight.progressAt(now) >= 1);
  }

  void _lift(LockKind lock, double now) {
    _opening.remove(lock);
    _liftedAt[lock] ??= now;
  }

  /// Whether [bus], from where it stood in the lot, drives across [barrier]
  /// on its way out.
  bool _crosses(Bus bus, Barrier barrier) {
    var (x, y) = bus.front;
    while (x >= 0 && y >= 0 && x < _width && y < _height) {
      if (barrier.stops(x, y, bus.heading)) return true;
      x += bus.heading.dx;
      y += bus.heading.dy;
    }
    return false;
  }
}
