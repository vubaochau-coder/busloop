import 'package:busloop/engine/level/level_spec.dart';
import 'package:busloop/engine/model/heading.dart';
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
        // Row by row, left to right: columns 0 and 1, then 0 and 1 again.
        expect(eventsOf(board.tapBus(1)), [
          'BusParked(1 -> 0)',
          'PassengerBoarded(column 0 -> bus 1)',
          'PassengerBoarded(column 1 -> bus 1)',
          'PassengerBoarded(column 0 -> bus 1)',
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

    test('one passenger per column per sweep, columns left to right', () {
      final board = Board.fromLevel(
        level(
          width: 2,
          height: 2,
          buses: [
            bus(1, 0, 0, 2, Heading.up, red),
            bus(2, 1, 0, 2, Heading.up, blue),
          ],
          columns: [
            [red, red, red],
            [red],
            [blue, blue, blue, blue],
          ],
          bayCount: 1,
        ),
      );
      // The second red of column 0 waits for the red of column 1.
      expect(eventsOf(board.tapBus(1)).sublist(1), [
        'PassengerBoarded(column 0 -> bus 1)',
        'PassengerBoarded(column 1 -> bus 1)',
        'PassengerBoarded(column 0 -> bus 1)',
        'PassengerBoarded(column 0 -> bus 1)',
        'BusLeft(1 from 0, combo 1)',
      ]);
    });

    test('the earliest-arrived bus of a color boards first; full buses '
        'chain a combo', () {
      final board = Board.fromLevel(
        level(
          width: 3,
          height: 2,
          buses: [
            bus(1, 0, 0, 2, Heading.up, red),
            bus(2, 1, 0, 2, Heading.up, red),
            bus(3, 2, 0, 2, Heading.up, yellow),
          ],
          columns: [
            [
              for (var i = 0; i < 4; i++) yellow,
              for (var i = 0; i < 8; i++) red,
            ],
          ],
          bayCount: 3,
        ),
      )..tapBus(2);
      expect(eventsOf(board.tapBus(1)), ['BusParked(1 -> 1)']);
      final events = eventsOf(board.tapBus(3));
      expect(events.first, 'BusParked(3 -> 2)');
      expect(
        events.where((e) => e.startsWith('BusLeft')),
        [
          'BusLeft(3 from 2, combo 1)',
          'BusLeft(2 from 0, combo 2)',
          'BusLeft(1 from 1, combo 3)',
        ],
        reason: 'bus 2 arrived before bus 1, wherever it parked',
      );
      expect(events[6], 'PassengerBoarded(column 0 -> bus 2)');
      expect(board.status, BoardStatus.won);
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
      BusesRevealed() => 'revealed',
      BusUnlocked() => 'unlocked',
      KeyDropped() => 'dropped',
      BarrierOpened() => 'barrier',
    };
    expect(name(const BayAdded(6)), 'bay');
  });
}
