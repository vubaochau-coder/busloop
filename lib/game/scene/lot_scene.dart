import 'dart:math' as math;
import 'dart:ui';

import '../../engine/model/bus.dart';
import '../../engine/model/bus_color.dart';
import '../../engine/rules/board.dart';
import '../../engine/rules/board_event.dart';
import '../bus_palette.dart';
import '../lot_cue.dart';
import '../motion/easing.dart';
import '../motion/pose.dart';
import '../motion/route_planner.dart';
import 'bus_phase.dart';
import 'bus_poser.dart';
import 'hop.dart';
import 'scene_effects.dart';
import 'traffic_guard.dart';
import 'visual_bus.dart';
import '../lot_texts.dart';

/// What the screen shows of a level: the engine has already resolved every
/// command, and the scene plays its events out in time. A tapped bus starts
/// off at once; it waits at the gate beside its bay only while another bus
/// is still in the way (roadmap 3.4, 4.8).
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

  /// Longest a tapped bus waits in the lot for the road to clear.
  static const double maxHold = 0.6;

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

  /// Bays as shown (the engine may already have more).
  int bayCount;

  final List<VisualBus> buses = [];
  final List<Hop> hops = [];
  final SceneEffects effects = SceneEffects();

  /// Scene seconds since the level started.
  double clock = 0;
  double _lastLaunch = -10;
  double _lastBoarding = -10;

  TrafficGuard get _guard =>
      TrafficGuard(tile: planner.layout.tile, ahead: _ahead);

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
    for (final event in events) {
      switch (event) {
        case BusParked():
          _park(event.bus, event.bay, event.craned);
        case PassengerBoarded():
          final bus = _active(event.busId)..pendingHops += 1;
          hops.add(Hop(column: event.column, color: event.color, bus: bus));
        case BusLeft():
          _active(event.busId)
            ..full = true
            ..combo = event.combo;
        case BayAdded():
          _addBays(event.bayCount);
        case BusesRecolored():
          for (final bus in event.buses) {
            effects.sparkle(bus.id, clock);
          }
      }
    }
  }

  void _park(Bus bus, int bay, bool craned) {
    final launch = math.max(clock, _lastLaunch + launchGap);
    _lastLaunch = launch;
    final drive = planner.drive(bus, bay, bayCount);
    buses.add(
      VisualBus(
        bus: bus,
        bay: bay,
        from: planner.lotPose(bus),
        drive: drive,
        driveSeconds: planner.driveSeconds(drive),
        craned: craned,
        launchAt: launch,
      ),
    );
  }

  void _addBays(int count) {
    final layout = planner.layout;
    for (final bus in buses) {
      final before = layout.bayX(bus.bay, bayCount);
      bus.slide += before - layout.bayX(bus.bay, count);
    }
    bayCount = count;
  }

  VisualBus _active(int busId) => buses.lastWhere((bus) => bus.bus.id == busId);

  /// Where [bus] is drawn now.
  Pose poseOf(VisualBus bus) => _poser.at(bus, bus.elapsed(clock));

  BusPoser get _poser => BusPoser(planner, bayCount);

  /// Where a bus turning in or driving off will be in [seconds].
  Pose? _ahead(VisualBus bus, double seconds) {
    final t = bus.elapsed(clock) + seconds;
    final limit = switch (bus.phase) {
      BusPhase.driving => bus.driveSeconds,
      BusPhase.entering => RoutePlanner.enterSeconds,
      BusPhase.leaving => RoutePlanner.leaveSeconds,
      _ => 0.0,
    };
    return t < limit ? _poser.at(bus, t) : null;
  }

  void update(double dt) {
    clock += dt;
    for (final bus in buses) {
      bus.slide *= math.max(0, 1 - dt * 8);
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

  void _advance(VisualBus bus) {
    final t = bus.elapsed(clock);
    final next = switch (bus.phase) {
      BusPhase.waiting when clock >= bus.launchAt =>
        bus.craned ? _liftIfClear(bus) : _driveIfClear(bus),
      BusPhase.driving when t >= bus.driveSeconds => BusPhase.atGate,
      BusPhase.atGate => _enterIfClear(bus),
      BusPhase.entering when t >= RoutePlanner.enterSeconds => BusPhase.parked,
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
    if (next == BusPhase.atGate) _advance(bus);
  }

  /// Starts [bus] off unless it would run into a bus already on the road;
  /// it never waits more than [maxHold] seconds for that.
  BusPhase _driveIfClear(VisualBus bus) {
    if (clock - bus.launchAt >= maxHold) return BusPhase.driving;
    Pose path(double t) {
      final k = (t / bus.driveSeconds).clamp(0.0, 1.0);
      return bus.drive.poseAt(bus.drive.length * Easing.inOut(k));
    }

    final clash = _guard.clashes(
      bus,
      path,
      bus.driveSeconds,
      buses,
      watch: TrafficGuard.driving,
    );
    return clash ? BusPhase.waiting : BusPhase.driving;
  }

  BusPhase _liftIfClear(VisualBus bus) =>
      _bayClear(bus) ? BusPhase.lifting : BusPhase.waiting;

  BusPhase _enterIfClear(VisualBus bus) {
    if (!_bayClear(bus)) return BusPhase.atGate;
    final gate = bus.drive.poseAt(bus.drive.length).center;
    final enter = planner.enter(gate, bus.bay, bayCount, bus.bus.length);
    Pose path(double t) {
      final k = (t / RoutePlanner.enterSeconds).clamp(0.0, 1.0);
      return enter.poseAt(enter.length * Easing.inOut(k));
    }

    if (_guard.clashes(bus, path, RoutePlanner.enterSeconds, buses)) {
      return BusPhase.atGate;
    }
    bus.enter = enter;
    return BusPhase.entering;
  }

  BusPhase _leaveIfReady(VisualBus bus) {
    if (!bus.full || bus.pendingHops > 0) return BusPhase.parked;
    final leaveAt = bus.leaveAt ??= clock + leaveDelay;
    if (clock < leaveAt) return BusPhase.parked;
    Pose path(double t) => planner.leavePose(
      bus.bay,
      bayCount,
      bus.bus.length,
      t / RoutePlanner.leaveSeconds,
    );
    final clash = _guard.clashes(bus, path, RoutePlanner.leaveSeconds, buses);
    return clash ? BusPhase.parked : BusPhase.leaving;
  }

  /// Whether every bus sent earlier to [bus]'s bay has backed out of it.
  bool _bayClear(VisualBus bus) {
    for (final other in buses) {
      if (identical(other, bus)) return true;
      if (other.bay != bus.bay) continue;
      if (other.phase != BusPhase.leaving) return false;
      final k = other.elapsed(clock) / RoutePlanner.leaveSeconds;
      if (k < RoutePlanner.backingShare) return false;
    }
    return true;
  }

  /// Starts the next passenger of each column once their bus stands in its
  /// bay, one passenger every [boardGap] seconds across the station.
  void _startHops() {
    final blocked = <int>{};
    for (final hop in hops) {
      if (hop.started || !blocked.add(hop.column)) continue;
      if (hop.bus.phase != BusPhase.parked) continue;
      if (clock < _lastBoarding + boardGap) return;
      _lastBoarding = clock;
      hop.startedAt = clock;
      columns[hop.column].removeAt(0);
      drops[hop.column] += 1;
    }
  }

  void _land(Hop hop) {
    hop.bus
      ..seats += 1
      ..pendingHops -= 1;
    effects.burst(
      poseOf(hop.bus).center,
      const Color(0xFFFFF3D6),
      3,
      planner.layout.tile * 2,
    );
    onCue?.call(LotCue.board);
  }

  void _announceFull(VisualBus bus) {
    final at = poseOf(bus).center;
    final combo = bus.combo > 1;
    effects
      ..say(
        combo ? texts.combo(bus.combo) : texts.full,
        at,
        clock,
        color: combo ? const Color(0xFFFFE36B) : const Color(0xFFFFFFFF),
        fontSize: combo ? 18 : 15,
      )
      ..burst(at, bus.bus.color.fill, 18, planner.layout.tile * 4);
    onCue?.call(LotCue.busFull);
  }
}
