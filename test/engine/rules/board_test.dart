import 'package:busloop/engine/level/level_spec.dart';
import 'package:busloop/engine/model/heading.dart';
import 'package:busloop/engine/model/bus_color.dart';
import 'package:busloop/engine/rules/board.dart';
import 'package:busloop/engine/rules/board_event.dart';
import 'package:busloop/engine/rules/board_status.dart';
import 'package:busloop/engine/rules/tap_result.dart';
import 'package:test/test.dart';

import '../lot_test_helpers.dart';

List<String> eventsOf(TapResult result) => [
  for (final e in (result as TapAccepted).events) e.toString(),
];

void main() {
  group('tapBus', () {
    test('a blocked bus stays and names the first blocker', () {
      final board = Board.fromLevel(sampleLevel());
      final result = board.tapBus(2);
      expect(
        result,
        isA<TapBlocked>().having((r) => r.blocker.id, 'blocker', 3),
      );
      expect(board.lot.busById(2), isNotNull);
      expect(board.moves, 0);
    });

    test(
      'a free bus parks in the leftmost empty bay and boards passengers',
      () {
        final board = Board.fromLevel(sampleLevel());
        // Bay 0 anchors column 0: red from column 0 first, then column 1.
        expect(eventsOf(board.tapBus(1)), [
          'BusParked(1 -> 0)',
          'PassengerBoarded(column 0 -> bus 1)',
          'PassengerBoarded(column 0 -> bus 1)',
          'PassengerBoarded(column 1 -> bus 1)',
          'PassengerBoarded(column 1 -> bus 1)',
          'BusLeft(1 from 0, combo 1)',
        ]);
        expect(board.lot.busById(1), isNull);
        expect(board.station.isEmpty, isTrue);
        expect(board.moves, 1);
        // Columns fell: column 0 now shows blue at the curb.
        expect(board.columns[0].curbPassenger?.color, blue);
        expect(board.columns[1].length, 2);
      },
    );

    test('the earliest-arrived bus boards first; full buses chain a combo', () {
      // Seven columns, so bay i anchors column i.
      final spec = sampleLevel();
      final board = Board.fromLevel(
        level(
          buses: spec.buses,
          columns: [
            [red, red, blue, blue],
            [blue, blue, red, red],
            [red, red, red, red],
            for (var i = 0; i < 4; i++) <BusColor>[],
          ],
          bayCount: 2,
        ),
      )..tapBus(1);
      expect(eventsOf(board.tapBus(3)), [
        'BusParked(3 -> 0)',
        'PassengerBoarded(column 2 -> bus 3)',
        'PassengerBoarded(column 2 -> bus 3)',
      ]);
      expect(board.station.bayAt(0)!.passengerCount, 2);
      // Bus 2 is free now. It takes blue from column 1 (its anchor); when a
      // red reaches that curb, bus 3 (arrived first) takes it before bus 2
      // goes on with column 0.
      expect(eventsOf(board.tapBus(2)), [
        'BusParked(2 -> 1)',
        'PassengerBoarded(column 1 -> bus 2)',
        'PassengerBoarded(column 1 -> bus 2)',
        'PassengerBoarded(column 1 -> bus 3)',
        'PassengerBoarded(column 1 -> bus 3)',
        'BusLeft(3 from 0, combo 1)',
        'PassengerBoarded(column 0 -> bus 2)',
        'PassengerBoarded(column 0 -> bus 2)',
        'BusLeft(2 from 1, combo 2)',
      ]);
      expect(board.status, BoardStatus.won);
      expect(board.passengerCount, 0);
    });

    test('nearest column to the anchor, left on a tie', () {
      final board = Board.fromLevel(
        level(
          width: 2,
          height: 2,
          buses: [
            bus(1, 0, 0, 2, Heading.up, red),
            bus(2, 1, 0, 2, Heading.up, blue),
          ],
          columns: [
            [red, red],
            [blue, blue, blue, blue],
            [red, red],
          ],
          bayCount: 1,
        ),
      );
      final events = eventsOf(board.tapBus(1));
      expect(events.sublist(1), [
        'PassengerBoarded(column 0 -> bus 1)',
        'PassengerBoarded(column 0 -> bus 1)',
        'PassengerBoarded(column 2 -> bus 1)',
        'PassengerBoarded(column 2 -> bus 1)',
        'BusLeft(1 from 0, combo 1)',
      ]);
    });
  });

  group('jam', () {
    LevelSpec jamLevel() => level(
      width: 2,
      height: 2,
      buses: [
        bus(1, 0, 0, 2, Heading.up, red),
        bus(2, 1, 0, 2, Heading.up, yellow),
      ],
      columns: [
        [yellow, yellow, yellow, yellow, red, red, red, red],
      ],
      bayCount: 1,
    );

    test('every bay taken and nobody can board is a jam', () {
      final board = Board.fromLevel(jamLevel());
      expect(board.status, BoardStatus.playing);
      expect(eventsOf(board.tapBus(1)), ['BusParked(1 -> 0)']);
      expect(board.status, BoardStatus.jammed);
      expect(board.tapBus(2), isA<TapStationFull>());
      expect(board.lot.busById(2), isNotNull);
      expect(board.moves, 1);
    });

    test('a full station where a bus can still board is not a jam', () {
      final board = Board.fromLevel(jamLevel())..tapBus(2);
      // Yellow filled and left at once, so the bay is free again.
      expect(board.station.isEmpty, isTrue);
      expect(board.status, BoardStatus.playing);
    });
  });

  test('copy is independent', () {
    final board = Board.fromLevel(sampleLevel());
    final copy = board.copy()..tapBus(1);
    expect(board.lot.busById(1), isNotNull);
    expect(board.columns[0].length, 4);
    expect(copy.moves, 1);
    expect(copy.copy().tapBus(3), isA<TapAccepted>());
  });

  test('an invalid level is refused', () {
    expect(
      () => Board.fromLevel(
        level(
          buses: const [],
          columns: const [
            [red],
          ],
        ),
      ),
      throwsArgumentError,
    );
  });

  test('BoardEvent subclasses are exhaustive', () {
    String name(BoardEvent e) => switch (e) {
      BusParked() => 'parked',
      PassengerBoarded() => 'boarded',
      BusLeft() => 'left',
      BayAdded() => 'bay',
      BusesRecolored() => 'recolored',
    };
    expect(name(const BayAdded(6)), 'bay');
  });
}
