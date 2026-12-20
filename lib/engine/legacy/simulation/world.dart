import '../layout/layout.dart';
import '../layout/rect_layout_builder.dart';
import '../level/level_spec.dart';
import '../model/bus.dart';
import '../../model/bus_color.dart';
import '../model/bus_state.dart';
import '../model/column.dart';
import '../model/depot.dart';
import '../../model/passenger.dart';
import 'boarding.dart';
import 'boarding_event.dart';
import 'game_status.dart';
import 'gravity.dart';
import 'outcome.dart';
import 'sim_config.dart';
import 'tap_result.dart';
import 'traffic.dart';

/// The whole state of a level being played, advanced one tick at a time.
///
/// Deterministic: the same level and the same taps on the same ticks always
/// give the same state (roadmap 3.4). The game screen calls [step] 60 times
/// per second at 1x and twice as often at 2x.
final class World {
  World._({
    required this.config,
    required this.layout,
    required this.columns,
    required this.depot,
    required this.maxLoopBuses,
    required this.remaining,
    required this.seed,
  });

  /// Builds the starting state of [spec] on the MVP rectangle layout.
  factory World.fromSpec(
    LevelSpec spec, {
    SimConfig config = const SimConfig(),
  }) {
    final layout = RectLayoutBuilder(
      columnCount: spec.columns.length,
      visibleRows: spec.visibleRows,
    ).build();
    var nextId = 0;
    final lanes = [
      for (final lane in spec.lanes)
        [
          for (final color in lane)
            Bus(id: nextId++, color: color, capacity: spec.capacity),
        ],
    ];
    final remaining = {for (final color in BusColor.values) color: 0};
    for (final column in spec.columns) {
      for (final color in column) {
        remaining[color] = remaining[color]! + 1;
      }
    }
    return World._(
      config: config,
      layout: layout,
      columns: [
        for (var c = 0; c < spec.columns.length; c++)
          Column(
            curbS: layout.curbPositions[c],
            passengers: [for (final color in spec.columns[c]) Passenger(color)],
          ),
      ],
      depot: Depot(lanes),
      maxLoopBuses: spec.maxLoopBuses,
      remaining: remaining,
      seed: spec.seed,
    );
  }

  /// An independent copy of the whole state, for the solver to try moves
  /// without replaying the level from the start.
  World copy() =>
      World._(
          config: config,
          layout: layout,
          columns: [for (final column in columns) column.copy()],
          depot: depot.copy(),
          maxLoopBuses: maxLoopBuses,
          remaining: Map.of(remaining),
          seed: seed,
        )
        ..active.addAll([for (final bus in active) bus.copy()])
        ..status = status
        ..tick = tick
        ..stuckTicks = stuckTicks
        ..shuffleCount = shuffleCount
        ..extraLoopPlaces = extraLoopPlaces;

  final SimConfig config;
  final Layout layout;
  final List<Column> columns;
  final Depot depot;

  /// Buses that may take a place on the loop at once (a booster can raise
  /// it).
  int maxLoopBuses;

  /// Seed of the level, for boosters that need random numbers.
  final int seed;

  /// Times the Shuffle Lanes booster was used in this level.
  int shuffleCount = 0;

  /// Places added to the loop by the +1 Loop Place booster.
  int extraLoopPlaces = 0;

  /// Whether [step] records [boardings]. Off by default (the solver does
  /// not need them); the game turns it on and empties the list each frame.
  bool recordBoardings = false;

  /// Boardings since the list was last emptied, oldest first.
  final List<BoardingEvent> boardings = [];

  /// Passengers of each color still in the columns.
  final Map<BusColor, int> remaining;

  /// Buses that left the depot and are not gone yet, in tap order.
  final List<Bus> active = [];

  GameStatus status = GameStatus.playing;

  /// Ticks played so far.
  int tick = 0;

  /// Consecutive ticks the loop has been stuck (roadmap 4.6).
  int stuckTicks = 0;

  /// Buses taking a place on the loop now.
  int get loopOccupancy => active.where((bus) => bus.state.occupiesLoop).length;

  /// Passengers still in the columns.
  int get remainingPassengers =>
      remaining.values.fold(0, (sum, count) => sum + count);

  /// Sends the front bus of [lane] to the loop, if the rules allow it.
  TapResult tapLane(int lane) {
    if (status != GameStatus.playing) return TapResult.notPlaying;
    if (lane < 0 || lane >= depot.lanes.length || depot.front(lane) == null) {
      return TapResult.laneEmpty;
    }
    if (loopOccupancy >= maxLoopBuses) return TapResult.loopFull;
    final bus = depot.takeFront(lane)
      ..state = BusState.toEntry
      ..s = 0;
    active.add(bus);
    return TapResult.accepted;
  }

  /// Advances the level by one tick. Does nothing once the level is over.
  void step() {
    if (status != GameStatus.playing) return;
    tick++;
    const Traffic().apply(this);
    const Gravity().apply(this);
    const Boarding().apply(this);
    const Outcome().apply(this);
    active.removeWhere((bus) => bus.state == BusState.gone);
  }
}
