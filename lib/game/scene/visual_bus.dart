import '../../engine/model/bus.dart';
import '../motion/path_track.dart';
import '../motion/pose.dart';
import 'bus_phase.dart';

/// A bus the engine sent to the station, as the screen shows it: it may
/// still be waiting in the lot, on the road, at the gate, parked or driving
/// off while the engine has long moved on (roadmap 4.8).
final class VisualBus {
  VisualBus({
    required this.bus,
    required this.bay,
    required this.from,
    required this.drive,
    required this.cruise,
    required this.craned,
    required this.launchAt,
    this.lotWay,
  });

  final Bus bus;

  /// The bay place it is drawn in: a place free on screen, which may
  /// differ from the engine's bay (where a bus parks never changes the
  /// rules, roadmap 4.3).
  final int bay;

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

  /// For a bus that waits in the lot for its whole way (facing up or
  /// right, roadmap 4.8): that way out of the lot, which buses sent after
  /// it keep clear of until it goes.
  final List<Pose>? lotWay;

  /// From the gate into the bay, planned when the bus turns in.
  PathTrack? enter;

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

  /// Seconds into [phase] at scene time [now].
  double elapsed(double now) => now - phaseAt;
}
