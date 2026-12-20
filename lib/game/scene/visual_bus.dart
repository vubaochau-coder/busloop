import '../../engine/model/bus.dart';
import '../motion/path_track.dart';
import '../motion/pose.dart';
import 'bus_phase.dart';

/// A bus the engine sent to the station, as the screen shows it: it may
/// still be waiting in the lot, on the road, parked or driving off while
/// the engine has long moved on (roadmap 4.8).
final class VisualBus {
  VisualBus({
    required this.bus,
    required this.bay,
    required this.from,
    required this.track,
    required this.craned,
    required this.launchAt,
    required this.arriveAt,
  });

  final Bus bus;
  final int bay;

  /// Where it stood in the lot.
  final Pose from;

  /// The road to the bay; unused when [craned].
  final PathTrack track;
  final bool craned;

  /// Scene seconds when it starts moving and when it is parked.
  final double launchAt;
  final double arriveAt;

  BusPhase phase = BusPhase.waiting;

  /// Passengers already sitting (drawn on the roof).
  int seats = 0;

  /// When the last passenger scheduled for it lands.
  double lastLandingAt = 0;

  /// When it starts to leave, once the engine said it is full.
  double? leaveAt;

  /// How it ranks among the buses filled by one command (1, 2…).
  int combo = 1;

  /// Drawn x offset while sliding to a new bay place (bays added).
  double slide = 0;

  double? get leaveEndAt => leaveAt == null ? null : leaveAt! + 1.3;
}
