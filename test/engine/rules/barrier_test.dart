import 'package:busloop/engine/commands/crane_command.dart';
import 'package:busloop/engine/commands/open_bay_command.dart';
import 'package:busloop/engine/commands/revive_command.dart';
import 'package:busloop/engine/level/level_hash.dart';
import 'package:busloop/engine/level/level_spec.dart';
import 'package:busloop/engine/level/level_spec_codec.dart';
import 'package:busloop/engine/model/barrier.dart';
import 'package:busloop/engine/model/card_spot.dart';
import 'package:busloop/engine/model/heading.dart';
import 'package:busloop/engine/model/lock_kind.dart';
import 'package:busloop/engine/rules/board.dart';
import 'package:busloop/engine/rules/board_event.dart';
import 'package:busloop/engine/rules/board_status.dart';
import 'package:busloop/engine/rules/jam_cause.dart';
import 'package:busloop/engine/rules/tap_result.dart';
import 'package:test/test.dart';

import '../lot_test_helpers.dart';

/// Barriers and the cards that open them (roadmap 4.12).
void main() {
  /// [sampleLevel] with [barriers] and the cards in [cards]; [hide] makes
  /// those buses hidden.
  LevelSpec barredLevel(
    List<Barrier> barriers,
    List<CardSpot> cards, {
    Set<int> hide = const {},
  }) {
    final sample = sampleLevel();
    return LevelSpec(
      width: sample.width,
      height: sample.height,
      buses: [
        for (final bus in sample.buses)
          hide.contains(bus.id) ? bus.asHidden() : bus,
      ],
      columns: sample.columns,
      bayCount: sample.bayCount,
      barriers: barriers,
      cards: cards,
    );
  }

  /// A gold barrier on the bottom lot edge under R2 (bus 3), which B1
  /// (bus 2) also drives through later.
  const bottom = Barrier(x: 1, y: 3, side: Heading.down, lock: LockKind.gold);

  /// A silver barrier on the top lot edge over R1 (bus 1).
  const top = Barrier(x: 0, y: 0, side: Heading.up, lock: LockKind.silver);

  /// The card of [bottom] with the red passenger at the curb of column 0.
  LevelSpec oneBarrier({Set<int> hide = const {}}) => barredLevel(
    const [bottom],
    const [CardSpot(column: 0, row: 0, lock: LockKind.gold)],
    hide: hide,
  );

  List<BoardEvent> eventsOf(TapResult result) => (result as TapAccepted).events;

  test('a barrier stops a bus driving across its edge; not a move', () {
    final board = Board.fromLevel(oneBarrier());
    final result = board.tapBus(3);
    expect(result, isA<TapBarred>().having((r) => r.barrier, 'by', bottom));
    expect(board.moves, 0);
    expect(board.lot.busById(3), isNotNull);
    expect(board.station.bays, everyElement(isNull));
  });

  test('a bus in the way is met before a barrier behind it', () {
    final board = Board.fromLevel(oneBarrier());
    expect(board.tapBus(2), isA<TapBlocked>());
  });

  test('a barrier stands on both sides of its edge', () {
    const inside = Barrier(x: 1, y: 2, side: Heading.up, lock: LockKind.gold);
    const other = Barrier(x: 1, y: 1, side: Heading.down, lock: LockKind.gold);
    expect(inside.sameEdge(other), isTrue);
    expect(other.stops(1, 2, Heading.up), isTrue);
    expect(other.stops(1, 2, Heading.down), isFalse);
  });

  test('the card holder gets on: the barrier opens right after', () {
    final board = Board.fromLevel(oneBarrier());
    final events = eventsOf(board.tapBus(1)).map((e) => '$e').toList();
    final boarded = events.indexOf('PassengerBoarded(column 0 -> bus 1)');
    expect(boarded, greaterThanOrEqualTo(0));
    expect(events[boarded + 1], 'BarrierOpened(gold)');
    expect(board.lot.barriers, isEmpty);
    expect(board.tapBus(3), isA<TapAccepted>());
  });

  test('a hidden bus behind a barrier shows its color when it opens', () {
    final board = Board.fromLevel(oneBarrier(hide: {3}));
    expect(board.lot.isHidden(board.lot.busById(3)!), isTrue);
    final events = eventsOf(board.tapBus(1));
    final opened = events.indexWhere((e) => e is BarrierOpened);
    final revealed = events[opened + 1];
    expect(revealed, isA<BusesRevealed>());
    expect((revealed as BusesRevealed).buses.single.id, 3);
  });

  test('every free bus behind a barrier and nobody boarding is a jam', () {
    final level = barredLevel(
      const [bottom, top],
      const [
        CardSpot(column: 1, row: 2, lock: LockKind.gold),
        CardSpot(column: 2, row: 3, lock: LockKind.silver),
      ],
    );
    final board = Board.fromLevel(level);
    expect(board.status, BoardStatus.jammed);
    expect(board.jamCause, JamCause.barred);
    expect(OpenBayCommand.canApply(board), isFalse);
    expect(ReviveCommand.canApply(board), isFalse);
  });

  test('the Crane lifts a bus over a barrier; the barrier stays', () {
    final board = Board.fromLevel(
      barredLevel(
        const [bottom],
        const [CardSpot(column: 2, row: 3, lock: LockKind.gold)],
      ),
    );
    expect(CraneCommand.canApply(board), isTrue);
    expect(CraneCommand.apply(board, 3), isA<TapAccepted>());
    expect(board.lot.barriers, [bottom]);
  });

  test('a level needs one card for each barrier and room for both', () {
    expect(oneBarrier().problems(), isEmpty);
    expect(barredLevel(const [bottom], const []).problems(), isNotEmpty);
    const twoGold = Barrier(x: 0, y: 0, side: Heading.up, lock: LockKind.gold);
    expect(
      barredLevel(
        const [bottom, twoGold],
        const [
          CardSpot(column: 0, row: 0, lock: LockKind.gold),
          CardSpot(column: 0, row: 1, lock: LockKind.gold),
        ],
      ).problems(),
      isNotEmpty,
    );
    const through = Barrier(
      x: 0,
      y: 0,
      side: Heading.down,
      lock: LockKind.gold,
    );
    expect(
      barredLevel(
        const [through],
        const [CardSpot(column: 0, row: 0, lock: LockKind.gold)],
      ).problems(),
      contains(contains('cuts through')),
    );
  });

  test('hand-drawn levels read and write barriers and cards', () {
    const codec = LevelSpecCodec();
    final level = oneBarrier();
    final copy = codec.decode(codec.encode(level));
    expect(copy.barriers.single.lock, LockKind.gold);
    expect(copy.barriers.single.sameEdge(bottom), isTrue);
    expect(copy.cards.single.column, 0);
    expect(codec.encode(copy), codec.encode(level));
  });

  test('barriers change the level hash, levels without keep theirs', () {
    const hash = LevelHash();
    expect(hash.of(oneBarrier()), isNot(hash.of(sampleLevel())));
    expect(hash.of(barredLevel(const [], const [])), hash.of(sampleLevel()));
  });
}
