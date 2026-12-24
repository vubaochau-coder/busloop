import '../model/barrier.dart';
import '../model/bus.dart';
import 'board_event.dart';

part 'tap_blocked.dart';
part 'tap_locked.dart';
part 'tap_barred.dart';
part 'tap_station_full.dart';
part 'tap_accepted.dart';

/// What a tap on a bus (or the Crane booster) did (roadmap 4.2).
sealed class TapResult {
  const TapResult();
}
