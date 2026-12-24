import '../model/barrier.dart';
import '../model/bus.dart';
import '../model/bus_color.dart';
import '../model/lock_kind.dart';

part 'bus_parked.dart';
part 'passenger_boarded.dart';
part 'bus_left.dart';
part 'bay_added.dart';
part 'buses_recolored.dart';
part 'buses_revealed.dart';
part 'bus_unlocked.dart';
part 'key_dropped.dart';
part 'barrier_opened.dart';

/// Something that happened during a command, in order, for `lib/game/` to
/// replay as animation (roadmap 3.4).
sealed class BoardEvent {
  const BoardEvent();
}
