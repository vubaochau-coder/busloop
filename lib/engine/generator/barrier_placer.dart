import '../difficulty/solution_check.dart';
import '../level/level_spec.dart';
import '../math/rng.dart';
import '../model/barrier.dart';
import '../model/bus.dart';
import '../model/card_spot.dart';
import '../model/heading.dart';
import '../model/lock_kind.dart';
import '../model/lot.dart';
import '../rules/board.dart';
import '../rules/board_event.dart';
import '../rules/tap_result.dart';
import 'generated_level.dart';

/// An edge, the tap of the first bus that drives across it, and the ids
/// of every bus that does.
typedef _Edge = ({Barrier barrier, int first, Set<int> users});

/// What playing the reference solution showed: the edges buses drive
/// across, and who had boarded before each tap.
typedef _Play = ({
  Map<String, _Edge> edges,
  List<List<(int, int)>> boardedBefore,
});

/// Puts barriers on lot edges of a built level (roadmap 4.12). A barrier
/// goes on an edge that two or more buses of the reference solution drive
/// across, and its card to a passenger who boards before the first of
/// them leaves, so the solution still wins and the level keeps its lot,
/// columns, locks and seed.
final class BarrierPlacer {
  const BarrierPlacer();

  /// [generated] with up to [count] barriers, chosen with [rng]; as it
  /// was when no edge fits.
  GeneratedLevel place(GeneratedLevel generated, int count, Rng rng) {
    if (count == 0) return generated;
    final level = generated.level;
    final play = _play(level, generated.solution);
    if (play == null) return generated;
    final candidates = _candidates(level, play, generated.solution.length);
    rng.shuffle(candidates);
    final barriers = <Barrier>[];
    final cards = <CardSpot>[];
    final used = <int>{};
    final taken = {for (final spot in level.keys) (spot.column, spot.row)};
    for (final edge in candidates) {
      if (barriers.length == count) break;
      if (edge.users.any(used.contains)) continue;
      final spot = _holder(play.boardedBefore[edge.first], taken, rng);
      if (spot == null) continue;
      final lock = LockKind.values[barriers.length];
      final at = edge.barrier;
      barriers.add(Barrier(x: at.x, y: at.y, side: at.side, lock: lock));
      cards.add(CardSpot(column: spot.$1, row: spot.$2, lock: lock));
      taken.add(spot);
      used.addAll(edge.users);
    }
    if (barriers.isEmpty) return generated;
    final barred = LevelSpec(
      width: level.width,
      height: level.height,
      buses: level.buses,
      columns: level.columns,
      bayCount: level.bayCount,
      seed: level.seed,
      keys: level.keys,
      barriers: barriers,
      cards: cards,
    );
    if (!const SolutionCheck().wins(barred, generated.solution)) {
      return generated;
    }
    return GeneratedLevel(level: barred, solution: generated.solution);
  }

  /// Edges two or more buses drive across, the first of them not in the
  /// first quarter of the solution (a barrier there would open almost at
  /// once), with somebody boarding before it, and not inside a bus.
  List<_Edge> _candidates(LevelSpec level, _Play play, int tapCount) {
    final inside = <String>{for (final bus in level.buses) ..._bodyEdges(bus)};
    return [
      for (final edge in play.edges.values)
        if (edge.users.length >= 2 &&
            edge.first >= tapCount ~/ 4 &&
            play.boardedBefore[edge.first].isNotEmpty &&
            !inside.contains(_key(edge.barrier)))
          edge,
    ];
  }

  /// A passenger of [boarded] holding nothing yet, preferring one who does
  /// not start at the curb, so the card is not used at once.
  (int, int)? _holder(
    List<(int, int)> boarded,
    Set<(int, int)> taken,
    Rng rng,
  ) {
    final free = [
      for (final spot in boarded)
        if (!taken.contains(spot)) spot,
    ];
    final back = [
      for (final spot in free)
        if (spot.$2 > 0) spot,
    ];
    final any = back.isNotEmpty ? back : free;
    if (any.isEmpty) return null;
    return any[rng.nextInt(any.length)];
  }

  /// Plays [taps] on [level]: the edges each bus drives across and, for
  /// each tap, the passengers (column, row from the curb at the start)
  /// who got on before it; null when the taps do not play out.
  _Play? _play(LevelSpec level, List<int> taps) {
    final board = Board.fromLevel(level);
    final gone = List.filled(level.columns.length, 0);
    final boarded = <(int, int)>[];
    final _Play play = (edges: {}, boardedBefore: []);
    for (var t = 0; t < taps.length; t++) {
      play.boardedBefore.add(List.of(boarded));
      final bus = board.lot.busById(taps[t]);
      if (bus == null) return null;
      for (final barrier in _wayOut(board.lot, bus)) {
        play.edges
            .putIfAbsent(
              _key(barrier),
              () => (barrier: barrier, first: t, users: <int>{}),
            )
            .users
            .add(bus.id);
      }
      final tap = board.tapBus(taps[t]);
      if (tap is! TapAccepted) return null;
      for (final event in tap.events.whereType<PassengerBoarded>()) {
        boarded.add((event.column, gone[event.column]++));
      }
    }
    return play;
  }

  /// The edges [bus] drives across from its front to the lot edge.
  static List<Barrier> _wayOut(Lot lot, Bus bus) {
    final edges = <Barrier>[];
    var (x, y) = bus.front;
    while (lot.contains(x, y)) {
      edges.add(_at(x, y, bus.heading));
      x += bus.heading.dx;
      y += bus.heading.dy;
    }
    return edges;
  }

  /// The edges between the tiles of [bus].
  static Iterable<String> _bodyEdges(Bus bus) {
    final tiles = bus.tiles;
    final step = bus.heading.isHorizontal ? Heading.right : Heading.down;
    return [
      for (var i = 0; i + 1 < tiles.length; i++)
        _key(_at(tiles[i].$1, tiles[i].$2, step)),
    ];
  }

  static Barrier _at(int x, int y, Heading side) =>
      Barrier(x: x, y: y, side: side, lock: LockKind.gold);

  /// The same name for both sides of an edge.
  static String _key(Barrier edge) => switch (edge.side) {
    Heading.right || Heading.down => '${edge.x},${edge.y},${edge.side.name}',
    Heading.left => '${edge.x - 1},${edge.y},right',
    Heading.up => '${edge.x},${edge.y - 1},down',
  };
}
