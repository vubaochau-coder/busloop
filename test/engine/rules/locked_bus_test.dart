import 'package:busloop/engine/commands/crane_command.dart';
import 'package:busloop/engine/commands/open_bay_command.dart';
import 'package:busloop/engine/commands/recolor_command.dart';
import 'package:busloop/engine/commands/revive_command.dart';
import 'package:busloop/engine/level/level_hash.dart';
import 'package:busloop/engine/level/level_spec.dart';
import 'package:busloop/engine/level/level_spec_codec.dart';
import 'package:busloop/engine/model/key_spot.dart';
import 'package:busloop/engine/model/lock_kind.dart';
import 'package:busloop/engine/rules/board.dart';
import 'package:busloop/engine/rules/board_event.dart';
import 'package:busloop/engine/rules/board_status.dart';
import 'package:busloop/engine/rules/jam_cause.dart';
import 'package:busloop/engine/rules/tap_result.dart';
import 'package:test/test.dart';

import '../lot_test_helpers.dart';

/// Locked buses and keys (roadmap 4.12).
void main() {
  /// [sampleLevel] with some buses locked and the keys in [keys].
  LevelSpec lockedLevel(Map<int, LockKind> locks, List<KeySpot> keys) {
    final sample = sampleLevel();
    return LevelSpec(
      width: sample.width,
      height: sample.height,
      buses: [
        for (final bus in sample.buses)
          locks.containsKey(bus.id) ? bus.withLock(locks[bus.id]) : bus,
      ],
      columns: sample.columns,
      bayCount: sample.bayCount,
      keys: keys,
    );
  }

  /// R2 (bus 3) locked gold, its key with the red passenger at the curb
  /// of column 0.
  LevelSpec oneLock() => lockedLevel(
    {3: LockKind.gold},
    const [KeySpot(column: 0, row: 0, lock: LockKind.gold)],
  );

  /// Both free buses locked, their keys deep in the columns: nothing can
  /// move from the start.
  LevelSpec allLocked() => lockedLevel(
    {1: LockKind.gold, 3: LockKind.silver},
    const [
      KeySpot(column: 1, row: 2, lock: LockKind.gold),
      KeySpot(column: 2, row: 3, lock: LockKind.silver),
    ],
  );

  List<BoardEvent> eventsOf(TapResult result) => (result as TapAccepted).events;

  test('tapping a locked bus is refused and is not a move', () {
    final board = Board.fromLevel(oneLock());
    final result = board.tapBus(3);
    expect(result, isA<TapLocked>().having((r) => r.bus.id, 'bus', 3));
    expect(board.moves, 0);
    expect(board.lot.busById(3), isNotNull);
    expect(board.station.bays, everyElement(isNull));
  });

  test('a locked bus still blocks the buses behind it', () {
    final board = Board.fromLevel(oneLock());
    final blocked = board.tapBus(2);
    expect(blocked, isA<TapBlocked>().having((r) => r.blocker.id, 'by', 3));
  });

  test('the key holder gets on: the lock opens right after', () {
    final board = Board.fromLevel(oneLock());
    final events = eventsOf(board.tapBus(1)).map((e) => '$e').toList();
    final boarded = events.indexOf('PassengerBoarded(column 0 -> bus 1)');
    expect(boarded, greaterThanOrEqualTo(0));
    expect(events[boarded + 1], 'BusUnlocked(3, gold)');
    expect(board.lot.busById(3)!.lock, isNull);
    expect(board.tapBus(3), isA<TapAccepted>());
  });

  test('only the passenger with the key opens the lock', () {
    final board = Board.fromLevel(
      lockedLevel(
        {3: LockKind.gold},
        const [KeySpot(column: 1, row: 3, lock: LockKind.gold)],
      ),
    );
    final events = eventsOf(board.tapBus(1));
    // Bus 1 takes four red passengers, none of them the fourth of column 1.
    expect(events.whereType<BusUnlocked>(), isEmpty);
    expect(board.lot.busById(3)!.lock, LockKind.gold);
  });

  test('every free bus locked and nobody can get on is a jam', () {
    final board = Board.fromLevel(allLocked());
    expect(board.station.isFull, isFalse);
    expect(board.status, BoardStatus.jammed);
    expect(board.jamCause, JamCause.locked);
    expect(board.lot.tappableBuses, isEmpty);
  });

  test('a lock jam is not revived and no bay is opened for it', () {
    final board = Board.fromLevel(allLocked());
    expect(ReviveCommand.canApply(board), isFalse);
    expect(OpenBayCommand.canApply(board), isFalse);
    expect(CraneCommand.canApply(board), isTrue);
  });

  test('the Crane lifts a locked bus: its lock and key are gone', () {
    final board = Board.fromLevel(allLocked());
    final events = eventsOf(CraneCommand.apply(board, 3));
    expect(events.first, isA<BusParked>().having((e) => e.craned, 'cr', true));
    expect((events.first as BusParked).bus.lock, isNull);
    expect(
      events.whereType<KeyDropped>().single,
      isA<KeyDropped>()
          .having((e) => e.lock, 'lock', LockKind.silver)
          .having((e) => e.column, 'column', 2)
          .having((e) => e.row, 'row', 3),
    );
    expect(
      board.columns.expand((column) => column.passengers).map((p) => p.key),
      isNot(contains(LockKind.silver)),
    );
    // Bus 2 is free now that bus 3 left.
    expect(board.status, BoardStatus.playing);
  });

  test('a level with locks is won through its keys', () {
    final board = Board.fromLevel(oneLock());
    for (final id in [1, 3, 2]) {
      expect(board.tapBus(id), isA<TapAccepted>(), reason: 'bus $id');
    }
    expect(board.status, BoardStatus.won);
  });

  test('Recolor keeps the locks where they are', () {
    final board = Board.fromLevel(allLocked());
    RecolorCommand.apply(board);
    expect(board.lot.busById(1)!.lock, LockKind.gold);
    expect(board.lot.busById(3)!.lock, LockKind.silver);
  });

  test('a lock needs exactly one key, in the zone', () {
    final sample = sampleLevel();
    LevelSpec with_(List<KeySpot> keys) => LevelSpec(
      width: sample.width,
      height: sample.height,
      buses: [
        for (final bus in sample.buses)
          bus.id == 3 ? bus.withLock(LockKind.gold) : bus,
      ],
      columns: sample.columns,
      bayCount: sample.bayCount,
      keys: keys,
    );
    expect(with_(const []).problems(), isNotEmpty);
    expect(
      with_(const [KeySpot(column: 9, row: 0, lock: LockKind.gold)]).problems(),
      isNotEmpty,
    );
    expect(
      with_(const [KeySpot(column: 0, row: 0, lock: LockKind.gold)]).problems(),
      isEmpty,
    );
  });

  test('locks and keys survive the level file and change the hash', () {
    const codec = LevelSpecCodec();
    final locked = allLocked();
    final back = codec.decode(codec.encode(locked));
    expect(back.buses.map((bus) => bus.lock), [
      LockKind.gold,
      null,
      LockKind.silver,
    ]);
    expect(back.keys.map((spot) => '$spot'), locked.keys.map((s) => '$s'));
    const hash = LevelHash();
    expect(hash.of(codec.decode(codec.encode(back))), hash.of(back));
    expect(hash.of(locked), isNot(hash.of(sampleLevel())));
    expect(codec.encode(sampleLevel()), isNot(contains('keys')));
  });
}
