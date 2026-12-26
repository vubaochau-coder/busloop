import 'dart:math' as math;

import '../../engine/model/bus.dart';
import '../../engine/model/bus_color.dart';
import '../../engine/rules/board.dart';
import '../../engine/rules/board_event.dart';
import '../bus_palette.dart';
import '../lot_cue.dart';
import '../motion/pose.dart';
import '../motion/route_planner.dart';
import 'bus_phase.dart';
import 'bay_places.dart';
import 'bus_poser.dart';
import 'road_driver.dart';
import 'hidden_buses.dart';
import 'hop.dart';
import 'lot_scene_landing.dart';
import 'scene_effects.dart';
import 'traffic_guard.dart';
import 'visual_bus.dart';
import '../lot_texts.dart';
import 'scene_barriers.dart';
import 'scene_locks.dart';
import 'skin_sway.dart';
import 'skin_trails.dart';

export 'lot_scene_status.dart';

/// What the screen shows of a level: the engine has already resolved every
/// command, and the scene plays its events out in time. A tapped bus starts
/// off at once and drives like traffic, queueing behind buses in its way;
/// buses take bay places in the order tapped, each once a place shows
/// free (roadmap 3.4, 4.8).
final class LotScene {
  LotScene({required Board board, required this.planner, this.onCue})
    : columns = [
        for (final column in board.columns)
          [for (final passenger in column.passengers) passenger.color],
      ],
      bayCount = board.station.bayCount,
      buses = BayPlaces.standing(board, planner),
      locks = SceneLocks(board),
      barriers = SceneBarriers(board) {
    drops = List.filled(columns.length, 0);
  }

  /// Seconds between two buses starting off, between two passengers.
  static const double launchGap = 0.26;
  static const double boardGap = 0.11;

  /// Pause between the last passenger and a full bus leaving.
  static const double leaveDelay = 0.22;

  RoutePlanner planner;
  void Function(LotCue cue)? onCue;

  /// Words drawn over the game.
  LotTexts texts = LotTexts.english;

  /// Passenger colors per column as shown, from the curb out.
  final List<List<BusColor>> columns;

  /// How far each column still has to fall, in zone tiles.
  late final List<double> drops;

  /// Bays open as shown (the engine may already have more).
  int bayCount;

  final List<VisualBus> buses;
  final List<Hop> hops = [];
  final SceneEffects effects = SceneEffects();

  /// Dust and tire marks of race cars (roadmap 10), moved on by the game.
  final SkinTrails trails = SkinTrails();

  /// How the bodies lean, drift and hover (roadmap 10).
  final SkinSway sway = SkinSway();

  /// When hidden buses show their color (roadmap 4.11).
  final HiddenBuses hidden = HiddenBuses();

  /// Locks, keys and keys in flight (roadmap 4.12).
  final SceneLocks locks;

  /// Barriers, cards and cards in flight (roadmap 4.12).
  final SceneBarriers barriers;

  /// Scene seconds since the level started.
  double clock = 0;
  double _lastLaunch = -10;
  double _lastBoarding = -10;

  /// Commands played so far, and buses of each that already drove off.
  int _chains = 0;
  final Map<int, int> _chainLeft = {};

  TrafficGuard get _guard =>
      TrafficGuard(tile: planner.layout.tile, ahead: _ahead);

  RoadDriver get _driver => RoadDriver(
    tile: planner.layout.tile,
    footprint: (bus) => bus.phase == BusPhase.leaving
        ? planner.leaveWay(
            bus.bay,
            bus.bus.length,
            bus.elapsed(clock) / RoutePlanner.leaveSeconds,
          )
        : [poseOf(bus)],
    inLotAt: (bus, pose) => planner.layout.lotHolds(pose, bus.bus.length),
  );

  /// Schedules [events] after everything already playing.
  void play(List<BoardEvent> events) {
    _chains++;
    for (final event in events) {
      switch (event) {
        case BusParked():
          barriers.passing(event.bus, clock);
          _park(event.bus, event.craned);
        case PassengerBoarded():
          final bus = _active(event.busId)..pendingHops += 1;
          hops.add(Hop.boarding(event, bus));
        case BusLeft():
          _active(event.busId)
            ..full = true
            ..chain = _chains;
        case BayAdded():
          for (var bay = bayCount; bay < event.bayCount; bay++) {
            final frame = planner.layout.bayFrame(bay);
            effects.unlock(frame, clock, planner.layout.tile * 4);
          }
          bayCount = event.bayCount;
        case BusesRecolored():
          for (final bus in event.buses) {
            effects.sparkle(bus.id, clock);
          }
        case BusesRevealed():
          hidden.reveal(event.buses, math.max(clock, _lastLaunch), effects);
        case BusUnlocked() || KeyDropped():
          locks.play(event, hops);
        case BarrierOpened():
          barriers.play(event);
      }
    }
  }

  void _park(Bus bus, bool craned) {
    final launch = math.max(clock, _lastLaunch + launchGap);
    _lastLaunch = launch;
    buses.add(
      VisualBus.driving(bus, planner, craned: craned, launchAt: launch),
    );
  }

  VisualBus _active(int busId) => buses.lastWhere((bus) => bus.bus.id == busId);

  /// Where [bus] is drawn now.
  Pose poseOf(VisualBus bus) => _poser.at(bus, bus.elapsed(clock));

  /// How fast [bus] turns now (see [BusPoser.turnRate]).
  double turnOf(VisualBus bus) => _poser.turnRate(bus, bus.elapsed(clock));

  BusPoser get _poser => BusPoser(planner);

  /// Where a bus turning in or driving off will be in [seconds].
  Pose? _ahead(VisualBus bus, double seconds) {
    final t = bus.elapsed(clock) + seconds;
    if (bus.phase != BusPhase.leaving) return null;
    return t < RoutePlanner.leaveSeconds ? _poser.at(bus, t) : null;
  }

  void update(double dt) {
    clock += dt;
    final driver = _driver;
    for (final bus in buses) {
      _move(driver, bus, dt);
      _advance(bus);
    }
    buses.removeWhere((bus) => bus.phase == BusPhase.gone);
    _startHops();
    for (final hop in hops) {
      if (hop.started && hop.progressAt(clock) >= 1) landHop(hop);
    }
    hops.removeWhere((hop) => hop.started && hop.progressAt(clock) >= 1);
    for (var c = 0; c < drops.length; c++) {
      drops[c] = math.max(0, drops[c] - dt * 8);
    }
    locks.update(clock, effects, planner.layout.tile);
    barriers.update(clock, effects, planner.layout.tile);
    effects.update(dt, clock, planner.layout.tile * 30);
  }

  void _move(RoadDriver driver, VisualBus bus, double dt) {
    if (bus.phase == BusPhase.driving) {
      final stop = !BayPlaces.turnOf(buses, bus) || _freePlace == null;
      driver.move(bus, buses, dt, top: bus.cruise, stop: stop);
    } else if (bus.phase == BusPhase.entering) {
      driver.move(bus, buses, dt, top: planner.enterSpeed, stop: true);
    }
  }

  void _advance(VisualBus bus) {
    final t = bus.elapsed(clock);
    final next = switch (bus.phase) {
      BusPhase.waiting when clock >= bus.launchAt => _start(bus),
      BusPhase.driving when bus.travelled >= bus.drive.length =>
        BusPhase.atGate,
      BusPhase.atGate => _enterIfClear(bus),
      BusPhase.entering when bus.travelled >= bus.track.length =>
        BusPhase.parked,
      BusPhase.lifting when t >= RoutePlanner.craneSeconds => BusPhase.parked,
      BusPhase.parked => _leaveIfReady(bus),
      BusPhase.leaving when t >= RoutePlanner.leaveSeconds => BusPhase.gone,
      _ => bus.phase,
    };
    if (next == bus.phase) return;
    bus
      ..phase = next
      ..phaseAt = clock;
    if (next == BusPhase.leaving) _announceFull(bus);
    if (next == BusPhase.parked) effects.parked(bus.bus.id, clock);
    if (next == BusPhase.atGate) _advance(bus);
  }

  /// A tapped bus sets off at once, or waits for the crane.
  BusPhase _start(VisualBus bus) =>
      bus.craned ? _liftIfClear(bus) : BusPhase.driving;

  BusPhase _liftIfClear(VisualBus bus) {
    final place = BayPlaces.turnOf(buses, bus) ? _freePlace : null;
    if (place == null) return BusPhase.waiting;
    bus.bay = place;
    return BusPhase.lifting;
  }

  /// Turns [bus] from the gate towards its bay once the bay is clear,
  /// going on at the speed it has.
  BusPhase _enterIfClear(VisualBus bus) {
    final place = BayPlaces.turnOf(buses, bus) ? _freePlace : null;
    if (place == null) return BusPhase.atGate;
    final gate = bus.drive.poseAt(bus.drive.length);
    final enter = planner.enter(gate, place, bus.bus.length);
    final way = enter.posesFrom(0, planner.layout.tile / 8);
    if (!_driver.clear(bus, way, buses, ways: true)) return BusPhase.atGate;
    bus
      ..bay = place
      ..plan = enter
      ..route = null
      ..enter = enter
      ..travelled = 0;
    return BusPhase.entering;
  }

  BusPhase _leaveIfReady(VisualBus bus) {
    if (!bus.full || bus.pendingHops > 0) return BusPhase.parked;
    final leaveAt = bus.leaveAt ??= clock + leaveDelay;
    if (clock < leaveAt) return BusPhase.parked;
    Pose path(double t) => planner.leavePose(
      bus.bay,
      bus.bus.length,
      t / RoutePlanner.leaveSeconds,
    );
    final clash = _guard.clashes(bus, path, RoutePlanner.leaveSeconds, buses);
    if (clash) return BusPhase.parked;
    final way = planner.leaveWay(bus.bay, bus.bus.length, 0);
    final coming = buses.where((other) => other.phase == BusPhase.entering);
    return _driver.clear(bus, way, coming) ? BusPhase.leaving : BusPhase.parked;
  }

  int? get _freePlace => BayPlaces.free(buses, bayCount, clock);

  /// Starts the next passenger of each column once their bus stands in its
  /// bay, one passenger every [boardGap] seconds across the station.
  void _startHops() {
    final blocked = <int>{};
    for (final hop in hops) {
      if (hop.started || !blocked.add(hop.column)) continue;
      if (hop.bus.phase != BusPhase.parked) continue;
      if (clock < _lastBoarding + boardGap) return;
      _lastBoarding = clock;
      hop.start(clock, hop.column * 997 + columns[hop.column].length);
      columns[hop.column].removeAt(0);
      locks.keys[hop.column].removeAt(0);
      barriers.cards[hop.column].removeAt(0);
      drops[hop.column] += 1;
    }
  }

  void _announceFull(VisualBus bus) {
    final at = poseOf(bus).center;
    final count = _chainLeft[bus.chain] = (_chainLeft[bus.chain] ?? 0) + 1;
    final combo = count > 1;
    final text = combo ? texts.combo(count) : texts.full;
    final speed = planner.layout.tile * 4;
    effects.full(text, at, clock, bus.bus.color.fill, speed, combo: combo);
    onCue?.call(LotCue.busFull);
  }
}
