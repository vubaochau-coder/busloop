import 'package:busloop/engine/legacy/commands/booster_commands.dart';
import 'package:busloop/engine/legacy/commands/booster_kind.dart';
import 'package:busloop/engine/legacy/commands/clear_curb_command.dart';
import 'package:busloop/engine/legacy/commands/extra_loop_place_command.dart';
import 'package:busloop/engine/legacy/commands/revive_command.dart';
import 'package:busloop/engine/legacy/commands/shuffle_lanes_command.dart';
import 'package:busloop/engine/legacy/level/level_spec.dart';
import 'package:busloop/engine/legacy/simulation/game_status.dart';
import 'package:busloop/engine/legacy/simulation/world.dart';
import 'package:test/test.dart';

import '../simulation/world_test_helpers.dart';

/// Red is buried behind blue and only one bus fits on the loop: sending red
/// first jams.
World jammedWorld() {
  final world = worldOf(
    columns: [
      [...n(b, 2), ...n(r, 2)],
      [...n(b, 2), ...n(r, 2)],
    ],
    lanes: [
      [r, b],
    ],
    maxLoopBuses: 1,
  );
  world.tapLane(0);
  runUntil(world, () => world.status != GameStatus.playing);
  return world;
}

void main() {
  group('Hốt Hàng Đáy', () {
    test('every column loses its curb passenger and starts falling', () {
      final world = worldOf(
        columns: [
          [r, b, ...n(r, 3), ...n(b, 3)],
          [b, r, ...n(r, 3), ...n(b, 3)],
        ],
        lanes: [
          [r, r, b, b],
        ],
      );
      expect(const ClearCurbCommand().apply(world), isTrue);
      expect(world.columns[0].passengers.first.color, b);
      expect(world.columns[1].passengers.first.color, r);
      expect(world.columns.every((column) => column.isFalling), isTrue);
      expect(world.remaining[r], 7);
      expect(world.remaining[b], 7);
    });

    test('ends a jam, and buses of an emptied color go home', () {
      final world = jammedWorld();
      expect(world.status, GameStatus.jammed);
      // Take the blue rows away: twice, as the curb shows blue.
      for (var i = 0; i < 2; i++) {
        expect(const ClearCurbCommand().apply(world), isTrue);
      }
      expect(world.status, GameStatus.playing);
      expect(world.remaining[b], 0);
      world.step();
      expect(world.depot.busCount, 0, reason: 'blue buses leave the depot');
      runUntil(world, () => world.status != GameStatus.playing);
      expect(world.status, GameStatus.won);
    });

    test('cannot be used once the level is won', () {
      final world = worldOf(
        columns: [n(r, 4)],
        lanes: [
          [r],
        ],
      );
      world.tapLane(0);
      runUntil(world, () => world.status == GameStatus.won);
      expect(const ClearCurbCommand().canApply(world), isFalse);
    });
  });

  group('+1 Xe Vòng', () {
    test('adds one loop place once per level and ends a jam', () {
      final world = jammedWorld();
      expect(const ExtraLoopPlaceCommand().apply(world), isTrue);
      expect(world.maxLoopBuses, 2);
      expect(world.status, GameStatus.playing);
      expect(const ExtraLoopPlaceCommand().apply(world), isFalse);
      expect(world.maxLoopBuses, 2);
      // A blue bus can now go and clear the way for red.
      world.tapLane(0);
      runUntil(world, () => world.status != GameStatus.playing);
      expect(world.status, GameStatus.won);
    });
  });

  group('Xáo Làn', () {
    LevelSpec spec(int seed) => LevelSpec(
      columns: [
        for (var c = 0; c < 4; c++) [...n(r, 4), ...n(b, 4), ...n(y, 4)],
      ],
      lanes: [
        [r, r, r, r],
        [b, b, b, b],
        [y, y, y, y],
      ],
      capacity: 4,
      seed: seed,
    );

    List<String> lanes(World world) => [
      for (final lane in world.depot.lanes)
        lane.map((bus) => bus.color.name[0]).join(),
    ];

    test('keeps every bus and the length of every lane', () {
      final world = World.fromSpec(spec(3));
      expect(const ShuffleLanesCommand().apply(world), isTrue);
      final after = lanes(world);
      expect(after.map((lane) => lane.length), [4, 4, 4]);
      expect(after.join().split('')..sort(), 'rrrrbbbbyyyy'.split('')..sort());
      expect(after, isNot(['rrrr', 'bbbb', 'yyyy']));
      expect(world.shuffleCount, 1);
    });

    test('is deterministic: same seed and count, same lanes', () {
      List<String> twice(int seed) {
        final world = World.fromSpec(spec(seed));
        const ShuffleLanesCommand()
          ..apply(world)
          ..apply(world);
        return lanes(world);
      }

      expect(twice(5), twice(5));
      expect(twice(5), isNot(twice(6)));
    });

    test('is refused while jammed: it cannot free the loop', () {
      final world = jammedWorld();
      expect(const ShuffleLanesCommand().canApply(world), isFalse);
    });
  });

  group('Hồi sinh', () {
    test('only after a jam; clears the curb and plays on', () {
      final world = jammedWorld();
      final curb = [
        for (final column in world.columns) column.passengers.length,
      ];
      expect(const ReviveCommand().apply(world), isTrue);
      expect(world.status, GameStatus.playing);
      expect(world.stuckTicks, 0);
      for (var c = 0; c < curb.length; c++) {
        expect(world.columns[c].passengers.length, curb[c] - 1);
      }
      expect(const ReviveCommand().canApply(world), isFalse);
    });
  });

  test('BoosterCommands runs the command of each kind', () {
    final world = jammedWorld();
    const commands = BoosterCommands();
    expect(commands.canApply(world, BoosterKind.shuffleLanes), isFalse);
    expect(commands.apply(world, BoosterKind.extraLoopPlace), isTrue);
    expect(world.active.first.state.occupiesLoop, isTrue);
    expect(commands.apply(world, BoosterKind.clearCurb), isTrue);
    expect(world.extraLoopPlaces, 1);
  });
}
