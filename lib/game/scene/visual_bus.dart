import '../../engine/model/bus.dart';
import '../motion/path_track.dart';
import '../motion/pose.dart';
import '../motion/route_planner.dart';
import 'bus_phase.dart';

/// A bus the engine sent to the station, as the screen shows it: it may
/// still be waiting in the lot, on the road, at the gate, parked or driving
/// off while the engine has long moved on (roadmap 4.8).
final class VisualBus {
  VisualBus({
    required this.bus,
    required this.from,
    required this.drive,
    required this.cruise,
    required this.craned,
    required this.launchAt,
    required this.plan,
  });

  /// [bus] about to leave its place in the lot, at [launchAt].
  factory VisualBus.driving(
    Bus bus,
    RoutePlanner planner, {
    required bool craned,
    double launchAt = 0,
  }) {
    final drive = planner.drive(bus);
    final gate = drive.poseAt(drive.length);
    return VisualBus(
      bus: bus,
      from: planner.lotPose(bus),
      drive: drive,
      cruise: planner.cruiseSpeed(drive),
      craned: craned,
      launchAt: launchAt,
      plan: planner.enter(gate, 0, bus.length),
    );
  }

  final Bus bus;

  /// The bay place it is drawn in, or -1 until its turn comes: the first
  /// place free on screen, which may differ from the engine's bay (where a
  /// bus parks never changes the rules, roadmap 4.3).
  int bay = -1;

  /// Where it stood in the lot.
  final Pose from;

  /// The road to the gate beside the bay; unused when [craned].
  final PathTrack drive;

  /// Top speed on the road, in logical pixels a second.
  final double cruise;

  /// How far along [drive] it is, and how fast it goes now.
  double travelled = 0;
  double speed = 0;
  final bool craned;

  /// Scene seconds when it may leave the lot.
  final double launchAt;

  BusPhase phase = BusPhase.waiting;

  /// Scene seconds when [phase] began.
  double phaseAt = 0;

  /// From where it waits (the end of [drive]) into its bay; until it has
  /// one, up through the opening into the first bay.
  PathTrack plan;

  /// From the gate into the bay, once the bus turns in: [plan].
  PathTrack? enter;

  /// Where it goes from the lot into its bay ([drive], then [plan]), in
  /// steps, as worked out once by the road driver.
  List<Pose>? route;

  /// The road it is on: to the gate, then into the bay.
  PathTrack get track => enter ?? drive;

  /// Passengers already sitting.
  int seats = 0;

  /// Passengers on their way to this bus, not landed yet.
  int pendingHops = 0;

  /// Whether the engine filled it: it leaves once its passengers landed.
  bool full = false;

  /// The command that filled it: buses filled by one command make a
  /// combo, counted in the order they drive off on screen.
  int chain = 0;

  /// When it starts to leave, once full and seated.
  double? leaveAt;

  /// How far it still drives along [track].
  double get left => track.length - travelled;

  /// Turning into a bay or driving off: its way is kept clear.
  bool get turning => phase == BusPhase.entering || phase == BusPhase.leaving;

  /// On its own wheels on the way to its bay.
  bool get moves =>
      phase == BusPhase.driving ||
      phase == BusPhase.entering ||
      phase == BusPhase.waiting;

  /// On its way to its bay, not yet turning in (nor lifted by the crane).
  bool get queued =>
      !craned &&
      (phase == BusPhase.waiting ||
          phase == BusPhase.driving ||
          phase == BusPhase.atGate);

  /// Taking up room on the ground: not in the air nor gone.
  bool get onGround => phase != BusPhase.lifting && phase != BusPhase.gone;

  /// Seconds into [phase] at scene time [now].
  double elapsed(double now) => now - phaseAt;
}
