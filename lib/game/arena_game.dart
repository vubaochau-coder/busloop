import 'dart:math' as math;

import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import '../engine/legacy/level/level_spec.dart';
import '../engine/legacy/model/bus_state.dart';
import '../engine/legacy/simulation/game_status.dart';
import '../engine/legacy/simulation/sim_config.dart';
import '../engine/legacy/simulation/tap_result.dart';
import '../engine/legacy/simulation/world.dart' as sim;
import 'arena_component.dart';
import 'arena_cue.dart';

/// The Flame game: runs the engine at 60 ticks per second (twice as fast at
/// 2x) and draws it, zoomed to whole multiples of 16 px per tile (roadmap
/// 6.2). All rules live in the engine.
class ArenaGame extends FlameGame {
  ArenaGame({required LevelSpec spec, required SimConfig config, this.onCue})
    : level = sim.World.fromSpec(spec, config: config) {
    totalPassengers = level.remainingPassengers;
  }

  /// Called for every sound or vibration moment.
  void Function(ArenaCue cue)? onCue;

  /// Taps that sent a bus since the level started (for analytics).
  int taps = 0;

  /// Buses already announced as full.
  final Set<int> _full = {};

  /// The level being played (engine state).
  sim.World level;

  /// Passengers at the start of the level.
  late int totalPassengers;
  ArenaComponent? _arena;
  double _pending = 0;

  /// 1 or 2: engine ticks per real tick.
  int speed = 1;

  /// Physical pixels per logical pixel, for whole-number zoom.
  double devicePixelRatio = 1;

  /// Bumped after every batch of ticks and every tap, for the HUD.
  final ValueNotifier<int> revision = ValueNotifier(0);

  /// The last refused tap, for the HUD to flash the loop badge.
  final ValueNotifier<TapResult?> lastRefusal = ValueNotifier(null);

  @override
  Color backgroundColor() => const Color(0xFF9CC57A);

  @override
  Future<void> onLoad() async => _attach(notify: false);

  /// Starts [spec] from the beginning with [config].
  void start(LevelSpec spec, SimConfig config) {
    level = sim.World.fromSpec(spec, config: config);
    totalPassengers = level.remainingPassengers;
    _attach();
  }

  /// Shows [level]. [notify] is false while Flutter is building (onLoad).
  void _attach({bool notify = true}) {
    _arena?.removeFromParent();
    _pending = 0;
    _full.clear();
    taps = 0;
    level.recordBoardings = true;
    final arena = ArenaComponent(world: level, onLaneTap: _tap);
    _arena = arena;
    add(arena);
    if (hasLayout) _fit(size);
    if (notify) revision.value++;
  }

  void _tap(int lane) {
    final result = level.tapLane(lane);
    if (result == TapResult.accepted) {
      taps++;
      onCue?.call(ArenaCue.tap);
    } else if (result != TapResult.notPlaying) {
      lastRefusal.value = result;
      _arena?.effects.shakeBadge();
      onCue?.call(ArenaCue.refused);
    }
    revision.value++;
  }

  /// Hands the boardings of the last ticks to the effects and the screen,
  /// and announces buses that just got full.
  void _drainEvents() {
    final effects = _arena?.effects;
    for (final event in level.boardings) {
      effects?.board(level, event);
      onCue?.call(ArenaCue.board);
    }
    level.boardings.clear();
    for (final bus in level.active) {
      if (bus.state != BusState.leaving || !_full.add(bus.id)) continue;
      onCue?.call(ArenaCue.busFull);
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (level.status != GameStatus.playing) return;
    _pending = math.min(_pending + dt * speed, 0.25);
    const tickSeconds = 1 / 60;
    var stepped = false;
    while (_pending >= tickSeconds) {
      level.step();
      _pending -= tickSeconds;
      stepped = true;
    }
    if (!stepped) return;
    _drainEvents();
    revision.value++;
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    if (_arena != null) _fit(size);
  }

  /// Largest zoom of whole 16-physical-pixel steps at which the loop and
  /// two buses per lane fit; centered across, at the top, and the depot
  /// fills the rest of the height.
  void _fit(Vector2 available) {
    final arena = _arena!;
    final ratio = devicePixelRatio;
    final needed = arena.arena.minSize;
    final fit = math.min(
      available.x * ratio / (needed.width * 16),
      available.y * ratio / (needed.height * 16),
    );
    final tile = fit >= 1 ? fit.floor() * 16 / ratio : fit * 16 / ratio;
    arena
      ..scale = Vector2.all(tile)
      ..position = Vector2((available.x - needed.width * tile) / 2, tile / 2)
      ..fillDownTo(available.y / tile - 0.5);
  }
}
