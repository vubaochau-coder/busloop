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
import 'hop.dart';
import 'scene_effects.dart';
import 'visual_bus.dart';

/// What the screen shows of a level: the engine has already resolved every
/// command, and the scene replays its events in time (roadmap 3.4, 4.8).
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

  /// Passengers not seated yet, as shown.
  int get passengersLeft =>
      columns.fold(0, (sum, column) => sum + column.length) +
      hops.where((hop) => hop.started).length;

  /// Whether every event has played out: nothing moving, nobody jumping.
  bool get isSettled =>
      hops.isEmpty &&
      buses.every((bus) => bus.phase == BusPhase.parked && bus.leaveAt == null);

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
          _board(event);
        case BusLeft():
          _leave(event.busId, event.combo);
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
    final track = planner.arrival(bus, bay, bayCount);
    final seconds = craned
        ? RoutePlanner.craneSeconds
        : planner.driveSeconds(track);
    var launch = math.max(clock, _lastLaunch + launchGap);
    final before = _lastIn(bay)?.leaveEndAt;
    if (before != null && launch + seconds < before + 0.05) {
      launch = before + 0.05 - seconds;
    }
    _lastLaunch = launch;
    buses.add(
      VisualBus(
        bus: bus,
        bay: bay,
        from: planner.lotPose(bus),
        track: track,
        craned: craned,
        launchAt: launch,
        arriveAt: launch + seconds,
      ),
    );
  }

  void _board(PassengerBoarded event) {
    final bus = _active(event.busId);
    final start = math.max(
      math.max(clock, _lastBoarding + boardGap),
      bus.arriveAt,
    );
    _lastBoarding = start;
    final hop = Hop(
      column: event.column,
      color: event.color,
      bus: bus,
      startAt: start,
    );
    hops.add(hop);
    bus.lastLandingAt = hop.landAt;
  }

  void _leave(int busId, int combo) {
    final bus = _active(busId)..combo = combo;
    bus.leaveAt = math.max(bus.lastLandingAt, bus.arriveAt) + leaveDelay;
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

  VisualBus? _lastIn(int bay) {
    for (final bus in buses.reversed) {
      if (bus.bay == bay) return bus;
    }
    return null;
  }

  /// Where [bus] is drawn now.
  Pose poseOf(VisualBus bus) {
    final park = planner.parkPose(bus.bay, bayCount, bus.bus.length);
    switch (bus.phase) {
      case BusPhase.waiting:
        return bus.from;
      case BusPhase.arriving:
        final k = (clock - bus.launchAt) / (bus.arriveAt - bus.launchAt);
        if (bus.craned) return planner.cranePose(bus.from, park, k);
        return bus.track.poseAt(bus.track.length * Easing.inOut(k));
      case BusPhase.parked:
        return Pose(park.center + Offset(bus.slide, 0), 0);
      case BusPhase.leaving || BusPhase.gone:
        final k = (clock - bus.leaveAt!) / RoutePlanner.leaveSeconds;
        return planner.leavePose(bus.bay, bayCount, bus.bus.length, k);
    }
  }

  void update(double dt) {
    clock += dt;
    for (final bus in buses) {
      _advance(bus, dt);
    }
    buses.removeWhere((bus) => bus.phase == BusPhase.gone);
    for (final hop in hops) {
      _hop(hop);
    }
    hops.removeWhere((hop) => clock >= hop.landAt);
    for (var c = 0; c < drops.length; c++) {
      drops[c] = math.max(0, drops[c] - dt * 8);
    }
    effects.update(dt, clock, planner.layout.tile * 30);
  }

  void _advance(VisualBus bus, double dt) {
    bus.slide *= math.max(0, 1 - dt * 8);
    if (bus.phase == BusPhase.waiting && clock >= bus.launchAt) {
      bus.phase = BusPhase.arriving;
    }
    if (bus.phase == BusPhase.arriving && clock >= bus.arriveAt) {
      bus.phase = BusPhase.parked;
    }
    final leaveAt = bus.leaveAt;
    if (bus.phase == BusPhase.parked && leaveAt != null && clock >= leaveAt) {
      bus.phase = BusPhase.leaving;
      _announceFull(bus);
    }
    if (bus.phase == BusPhase.leaving && clock >= bus.leaveEndAt!) {
      bus.phase = BusPhase.gone;
    }
  }

  void _announceFull(VisualBus bus) {
    final at = poseOf(bus).center;
    final combo = bus.combo > 1;
    effects
      ..say(
        combo ? 'COMBO x${bus.combo}!' : 'ĐẦY!',
        at,
        clock,
        color: combo ? const Color(0xFFFFE36B) : const Color(0xFFFFFFFF),
        fontSize: combo ? 18 : 15,
      )
      ..burst(at, bus.bus.color.fill, 18, planner.layout.tile * 4);
    onCue?.call(LotCue.busFull);
  }

  void _hop(Hop hop) {
    if (!hop.started && clock >= hop.startAt) {
      hop.started = true;
      columns[hop.column].removeAt(0);
      drops[hop.column] += 1;
    }
    if (clock >= hop.landAt) {
      hop.bus.seats++;
      effects.burst(
        poseOf(hop.bus).center,
        const Color(0xFFFFF3D6),
        3,
        planner.layout.tile * 2,
      );
      onCue?.call(LotCue.board);
    }
  }
}
