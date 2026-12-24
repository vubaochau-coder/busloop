import 'package:busloop/engine/commands/crane_command.dart';
import 'package:busloop/engine/commands/recolor_command.dart';
import 'package:busloop/engine/level/level_hash.dart';
import 'package:busloop/engine/level/level_spec.dart';
import 'package:busloop/engine/level/level_spec_codec.dart';
import 'package:busloop/engine/model/bus.dart';
import 'package:busloop/engine/model/heading.dart';
import 'package:busloop/engine/model/lot.dart';
import 'package:busloop/engine/rules/board.dart';
import 'package:busloop/engine/rules/board_event.dart';
import 'package:busloop/engine/rules/tap_result.dart';
import 'package:test/test.dart';

import '../lot_test_helpers.dart';

/// Hidden buses (roadmap 4.11): gray while a bus stands in their way.
void main() {
  /// [sampleLevel] with B1 (blocked by R2) hidden; R2 hidden too, though
  /// its way is clear, so it never hides.
  LevelSpec hiddenLevel() {
    final sample = sampleLevel();
    return level(
      buses: [
        for (final bus in sample.buses) bus.id == 1 ? bus : bus.asHidden(),
      ],
      columns: sample.columns,
      bayCount: sample.bayCount,
    );
  }

  List<BoardEvent> eventsOf(TapResult result) => (result as TapAccepted).events;

  test('a hidden bus hides only while a bus is in its way', () {
    final lot = Board.fromLevel(hiddenLevel()).lot;
    expect(lot.isHidden(lot.busById(2)!), isTrue);
    expect(lot.isHidden(lot.busById(3)!), isFalse);
    expect(lot.isHidden(lot.busById(1)!), isFalse);
    expect(lot.hiddenBuses.map((bus) => bus.id), [2]);
  });

  test('a plain bus never hides', () {
    final lot = Lot(
      width: 1,
      height: 4,
      buses: [
        bus(1, 0, 2, 2, Heading.up, red),
        bus(2, 0, 0, 2, Heading.up, red),
      ],
    );
    expect(lot.isHidden(lot.busById(1)!), isFalse);
  });

  test('tapping a hidden blocked bus is refused like any blocked bus', () {
    final board = Board.fromLevel(hiddenLevel());
    expect(board.tapBus(2), isA<TapBlocked>());
    expect(board.moves, 0);
  });

  test('the bus in the way leaves: the hidden bus is revealed', () {
    final board = Board.fromLevel(hiddenLevel());
    final events = eventsOf(board.tapBus(3));
    expect(events[0], isA<BusParked>());
    expect(
      events[1],
      isA<BusesRevealed>().having((e) => e.buses.map((bus) => bus.id), 'ids', [
        2,
      ]),
    );
    expect(events.whereType<BusesRevealed>(), hasLength(1));
    expect(board.lot.hiddenBuses, isEmpty);
  });

  test('no reveal event when nothing was revealed', () {
    final board = Board.fromLevel(hiddenLevel());
    expect(eventsOf(board.tapBus(1)).whereType<BusesRevealed>(), isEmpty);
  });

  test('Crane lifts a hidden bus and it leaves in its color', () {
    final board = Board.fromLevel(hiddenLevel());
    final events = eventsOf(CraneCommand.apply(board, 2));
    expect(
      events.first,
      isA<BusParked>()
          .having((e) => e.bus.id, 'bus', 2)
          .having((e) => e.bus.color, 'color', blue),
    );
    expect(events.whereType<BusesRevealed>(), isEmpty);
  });

  test('Crane on the bus in the way reveals the hidden bus', () {
    final board = Board.fromLevel(hiddenLevel());
    final events = eventsOf(CraneCommand.apply(board, 3));
    expect(events.whereType<BusesRevealed>().single.buses.single.id, 2);
  });

  test('Recolor keeps a hidden bus hidden, with a new color', () {
    final board = Board.fromLevel(hiddenLevel());
    RecolorCommand.apply(board);
    final hidden = board.lot.busById(2)!;
    expect(hidden.hidden, isTrue);
    expect(board.lot.isHidden(hidden), isTrue);
  });

  test('copies keep the hidden flag', () {
    final board = Board.fromLevel(hiddenLevel());
    expect(board.copy().lot.hiddenBuses.map((bus) => bus.id), [2]);
    final recolored = board.lot.busById(2)!.withColor(red);
    expect(recolored.hidden, isTrue);
    expect(recolored.toString(), contains('red?'));
  });

  test('hand-drawn levels read and write hidden buses', () {
    const codec = LevelSpecCodec();
    final decoded = codec.decode(codec.encode(hiddenLevel()));
    expect(
      [for (final Bus bus in decoded.buses) bus.hidden],
      [false, true, true],
    );
    expect(codec.encode(sampleLevel()), isNot(contains('hidden')));
  });

  test('hidden buses change the level hash, plain levels keep theirs', () {
    const hash = LevelHash();
    expect(hash.of(hiddenLevel()), isNot(hash.of(sampleLevel())));
    expect(hash.of(sampleLevel()), hash.of(sampleLevel()));
  });
}
