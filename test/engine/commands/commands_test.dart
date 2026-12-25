import 'package:busloop/engine/commands/crane_command.dart';
import 'package:busloop/engine/commands/open_bay_command.dart';
import 'package:busloop/engine/commands/recolor_command.dart';
import 'package:busloop/engine/commands/revive_command.dart';
import 'package:busloop/engine/model/bus_color.dart';
import 'package:busloop/engine/model/heading.dart';
import 'package:busloop/engine/rules/board.dart';
import 'package:busloop/engine/rules/board_event.dart';
import 'package:busloop/engine/rules/board_status.dart';
import 'package:busloop/engine/rules/tap_result.dart';
import 'package:test/test.dart';

import '../lot_test_helpers.dart';

Board jammed() {
  final board = Board.fromLevel(
    level(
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
    ),
  )..tapBus(1);
  expect(board.status, BoardStatus.jammed);
  return board;
}

void main() {
  group('Crane', () {
    test('lifts a blocked bus over the bus in its way', () {
      final board = Board.fromLevel(sampleLevel());
      final result = CraneCommand.apply(board, 2);
      final events = (result as TapAccepted).events;
      expect(
        events.first,
        isA<BusParked>().having((e) => e.craned, 'craned', isTrue),
      );
      expect(board.lot.busById(2), isNull);
      expect(board.moves, 1);
    });

    test('needs an empty bay', () {
      final board = jammed();
      expect(CraneCommand.canApply(board), isFalse);
      expect(CraneCommand.apply(board, 2), isA<TapStationFull>());
    });
  });

  group('Locked bay', () {
    test('clears a jam', () {
      final board = jammed();
      expect(OpenBayCommand.canApply(board), isTrue);
      expect(OpenBayCommand.apply(board).first, isA<BayAdded>());
      expect(board.station.bayCount, 2);
      expect(board.status, BoardStatus.playing);
      // Yellow goes to the new bay and fills; then red can board too.
      board.tapBus(2);
      expect(board.status, BoardStatus.won);
      expect(OpenBayCommand.canApply(board), isFalse, reason: 'won');
    });

    test('opens at most two a level, revives included', () {
      final board = jammed();
      expect(board.station.limit, 1 + Board.lockedBays);
      ReviveCommand.apply(board);
      OpenBayCommand.apply(board);
      expect(board.station.bayCount, 3);
      expect(OpenBayCommand.canApply(board), isFalse);
      expect(() => OpenBayCommand.apply(board), throwsStateError);
    });
  });

  test('a board is touched by a bus, a booster or a locked bay', () {
    Board fresh({bool vip = false}) => Board.fromLevel(sampleLevel(), vip: vip);
    expect(fresh().touched, isFalse);
    expect(fresh(vip: true).touched, isFalse);
    expect((fresh()..tapBus(1)).touched, isTrue);
    expect((fresh()..addBay()).touched, isTrue);
    final recolored = fresh();
    RecolorCommand.apply(recolored);
    expect(recolored.touched, isTrue);
  });

  group('VIP bay', () {
    test('starts the level with one more bay and room for it', () {
      final board = Board.fromLevel(sampleLevel(), vip: true);
      final plain = Board.fromLevel(sampleLevel());
      expect(board.station.bayCount, plain.station.bayCount + 1);
      expect(board.station.limit, plain.station.limit + 1);
      expect(board.openVipBay(), isEmpty);
    });

    test('opens during a level, after locked bays too', () {
      final board = jammed();
      OpenBayCommand.apply(board);
      OpenBayCommand.apply(board);
      expect(board.station.canAddBay, isFalse);
      expect(board.openVipBay().first, isA<BayAdded>());
      expect(board.vip, isTrue);
      expect(board.station.bayCount, 4);
      expect(board.station.canAddBay, isFalse);
      expect(board.copy().vip, isTrue);
    });
  });

  group('Revive', () {
    test('only on a jam, opens a locked bay while one is left', () {
      final board = jammed();
      expect(ReviveCommand.canApply(Board.fromLevel(sampleLevel())), isFalse);
      expect(ReviveCommand.apply(board), [isA<BayAdded>()]);
      expect(board.status, BoardStatus.playing);
      expect(ReviveCommand.canApply(board), isFalse);
    });
  });

  group('Recolor', () {
    Board mixed() => Board.fromLevel(
      level(
        width: 6,
        height: 3,
        buses: [
          bus(1, 0, 0, 2, Heading.up, red),
          bus(2, 1, 0, 2, Heading.up, blue),
          bus(3, 2, 0, 2, Heading.up, yellow),
          bus(4, 3, 0, 2, Heading.up, green),
          bus(5, 4, 0, 2, Heading.up, red),
          bus(6, 0, 2, 3, Heading.left, blue),
          bus(7, 3, 2, 3, Heading.right, yellow),
        ],
        columns: [
          [
            ...List.filled(8, red),
            ...List.filled(10, blue),
            ...List.filled(10, yellow),
            ...List.filled(4, green),
          ],
        ],
        seed: 42,
      ),
    );

    List<BusColor> colorsOf(Board board, int length) => [
      for (final b in board.lot.buses)
        if (b.length == length) b.color,
    ]..sort((a, b) => a.index - b.index);

    test('swaps colors only between buses of the same length', () {
      final board = mixed();
      final before2 = colorsOf(board, 2);
      final before3 = colorsOf(board, 3);
      final positions = [for (final b in board.lot.buses) b.tiles];
      final events = RecolorCommand.apply(board);
      expect(events.single, isA<BusesRecolored>());
      expect(colorsOf(board, 2), before2);
      expect(colorsOf(board, 3), before3);
      expect([for (final b in board.lot.buses) b.tiles], positions);
      expect(board.recolorCount, 1);
    });

    test('is deterministic for the same seed and use count', () {
      List<BusColor> after(Board board) {
        RecolorCommand.apply(board);
        RecolorCommand.apply(board);
        return [for (final b in board.lot.buses) b.color];
      }

      expect(after(mixed()), after(mixed()));
    });

    test('needs two buses in the lot', () {
      final board = Board.fromLevel(
        level(
          buses: [bus(1, 0, 0, 2, Heading.up, red)],
          columns: [
            [red, red, red, red],
          ],
        ),
      );
      expect(RecolorCommand.canApply(board), isFalse);
    });
  });
}
