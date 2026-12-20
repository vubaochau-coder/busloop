import 'dart:math' as math;
import 'dart:ui';

import '../../engine/legacy/model/bus_state.dart';
import '../../engine/legacy/simulation/boarding_event.dart';
import '../../engine/legacy/simulation/world.dart';
import '../painters/bus_painter.dart';
import 'jump.dart';
import 'puff.dart';

/// Short animations drawn on top of the engine state (roadmap 6.4): the
/// passenger jump, the bus squash, the idle bob at the curb, exhaust puffs
/// and the loop badge shake. Only drawn, never fed back to the engine.
final class ArenaEffects {
  ArenaEffects(this.buses);

  final BusPainter buses;

  static const jumpSeconds = 0.2;
  static const squashSeconds = 0.16;
  static const puffSeconds = 0.55;
  static const puffEvery = 0.06;
  static const shakeSeconds = 0.35;

  /// Seconds since the level was shown, for looping animations.
  double time = 0;

  final List<Jump> jumps = [];
  final List<Puff> puffs = [];
  final Map<int, double> _squash = {};
  double _puffClock = 0;
  double _shake = 0;

  /// Starts the jump and squash of [event].
  void board(World world, BoardingEvent event) {
    final bus = world.active.where((bus) => bus.id == event.busId).firstOrNull;
    if (bus == null) return;
    jumps.add(Jump(busId: bus.id, column: event.column, color: bus.color));
    _squash[bus.id] = squashSeconds;
  }

  /// Shakes the loop badge (a refused tap).
  void shakeBadge() => _shake = shakeSeconds;

  void update(double dt, World world) {
    time += dt;
    _shake = math.max(0, _shake - dt);
    for (final jump in jumps) {
      jump.age += dt;
    }
    jumps.removeWhere((jump) => jump.age >= jumpSeconds);
    _squash.updateAll((_, left) => left - dt);
    _squash.removeWhere((_, left) => left <= 0);
    _updatePuffs(dt, world);
  }

  void _updatePuffs(double dt, World world) {
    for (final puff in puffs) {
      puff.age += dt;
      puff.position += Offset(0, -0.6 * dt);
    }
    puffs.removeWhere((puff) => puff.age >= puffSeconds);
    _puffClock += dt;
    if (_puffClock < puffEvery) return;
    _puffClock = 0;
    for (final bus in world.active) {
      if (bus.state != BusState.exiting) continue;
      final rear = buses.rearOf(world, bus);
      if (rear != null) puffs.add(Puff(rear));
    }
  }

  /// 1 right after [busId] took a passenger, down to 0.
  double squashOf(int busId) => (_squash[busId] ?? 0) / squashSeconds;

  /// Horizontal offset of the loop badge, in tiles.
  double get badgeShake {
    if (_shake <= 0) return 0;
    return math.sin(_shake * 60) * 0.2 * (_shake / shakeSeconds);
  }

  /// 1 (pixel up) or 0: curb passengers bob in turn, column by column.
  int bobOf(int column) => ((time * 3 + column * 0.45).floor()).isOdd ? 1 : 0;
}
