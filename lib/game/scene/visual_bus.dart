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
    required this.driveSeconds,
    required this.craned,
    required this.launchAt,
  });

  final Bus bus;
  final int bay;

  /// Where it stood in the lot.
  final Pose from;

  /// The road to the gate beside the bay; unused when [craned].
  final PathTrack drive;
  final double driveSeconds;
  final bool craned;

  /// Scene seconds when it may leave the lot.
  final double launchAt;

  BusPhase phase = BusPhase.waiting;

  /// Scene seconds when [phase] began.
  double phaseAt = 0;

  /// From the gate into the bay, planned when the bus turns in.
  PathTrack? enter;

  /// Passengers already sitting.
  int seats = 0;

  /// Passengers on their way to this bus, not landed yet.
  int pendingHops = 0;

  /// Whether the engine filled it: it leaves once its passengers landed.
  bool full = false;

  /// How it ranks among the buses filled by one command (1, 2…).
  int combo = 1;

  /// When it starts to leave, once full and seated.
  double? leaveAt;

  /// Drawn x offset while sliding to a new bay place (bays added).
  double slide = 0;

  /// Seconds into [phase] at scene time [now].
  double elapsed(double now) => now - phaseAt;
}
