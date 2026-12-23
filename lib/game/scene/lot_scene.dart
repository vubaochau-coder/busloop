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
import 'hop.dart';
import 'scene_effects.dart';
import 'traffic_guard.dart';
import 'visual_bus.dart';
import '../lot_texts.dart';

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
      bayCount = board.station.bayCount {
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

  final List<VisualBus> buses = [];
  final List<Hop> hops = [];
  final SceneEffects effects = SceneEffects();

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

  /// Passengers not seated yet, as shown.
  int get passengersLeft =>
      columns.fold(0, (sum, column) => sum + column.length) +
      hops.where((hop) => hop.started).length;

  /// Whether every event has played out: nothing moving, nobody jumping.
  bool get isSettled =>
      hops.isEmpty &&
      buses.every((bus) => bus.phase == BusPhase.parked && !bus.full);

  /// Buses that left the lot in the engine but still stand there on screen.
  Iterable<VisualBus> get waiting =>
      buses.where((bus) => bus.phase == BusPhase.waiting);

  /// Schedules [events] after everything already playing.
  void play(List<BoardEvent> events) {
    _chains++;
    for (final event in events) {
      switch (event) {
        case BusParked():
          _park(event.bus, event.craned);
        case PassengerBoarded():
          final bus = _active(event.busId)..pendingHops += 1;
          hops.add(Hop(column: event.column, color: event.color, bus: bus));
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
      }
    }
  }

  /// Whether one more bus may queue for a place (roadmap 4.8).
  bool get hasRoom => BayPlaces.hasRoom(buses, bayCount);

  void _park(Bus bus, bool craned) {
    final launch = math.max(clock, _lastLaunch + launchGap);
    _lastLaunch = launch;
    final drive = planner.drive(bus);
    final gate = drive.poseAt(drive.length);
    buses.add(
      VisualBus(
        bus: bus,
        from: planner.lotPose(bus),
        drive: drive,
        cruise: planner.cruiseSpeed(drive),
        craned: craned,
        launchAt: launch,
        plan: planner.enter(gate, 0, bus.length),
        lotWay: planner.lotWay(drive, 0, bus.length),
      ),
    );
  }

  VisualBus _active(int busId) => buses.lastWhere((bus) => bus.bus.id == busId);

  /// Where [bus] is drawn now.
  Pose poseOf(VisualBus bus) => _poser.at(bus, bus.elapsed(clock));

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
      if (hop.started && hop.progressAt(clock) >= 1) _land(hop);
    }
    hops.removeWhere((hop) => hop.started && hop.progressAt(clock) >= 1);
    for (var c = 0; c < drops.length; c++) {
      drops[c] = math.max(0, drops[c] - dt * 8);
    }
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

  /// A bus facing up or right waits in its lot spot until it can drive
  /// its whole way at once (roadmap 4.8); others set off for the gate.
  BusPhase _start(VisualBus bus) {
    if (bus.craned) return _liftIfClear(bus);
    if (bus.lotWay == null) return BusPhase.driving;
    final next = _enterIfClear(bus);
    return next == BusPhase.entering ? next : BusPhase.waiting;
  }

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
      drops[hop.column] += 1;
    }
  }

  void _land(Hop hop) {
    hop.bus
      ..seats += 1
      ..pendingHops -= 1;
    effects.landed(hop, poseOf(hop.bus).center, planner.layout.tile, clock);
    onCue?.call(LotCue.board);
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
