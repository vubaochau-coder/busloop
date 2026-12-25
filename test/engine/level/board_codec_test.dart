import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:busloop/engine/commands/crane_command.dart';
import 'package:busloop/engine/commands/open_bay_command.dart';
import 'package:busloop/engine/commands/recolor_command.dart';
import 'package:busloop/engine/level/board_codec.dart';
import 'package:busloop/engine/level/level_hash.dart';
import 'package:busloop/engine/level/level_source.dart';
import 'package:busloop/engine/level/level_spec.dart';
import 'package:busloop/engine/level/level_spec_codec.dart';
import 'package:busloop/engine/level/seed_list.dart';
import 'package:busloop/engine/rules/board.dart';
import 'package:busloop/engine/rules/board_status.dart';
import 'package:test/test.dart';

String _saved(Board board) => jsonEncode(BoardCodec.toJson(board));

Board _reopened(Board board) =>
    BoardCodec.fromJson(jsonDecode(_saved(board)) as Map<String, dynamic>);

/// One random move: mostly a tap, sometimes a booster or a locked bay.
void Function(Board)? _randomMove(Board board, Random random) {
  final roll = random.nextInt(20);
  if (roll == 0 && RecolorCommand.canApply(board)) return RecolorCommand.apply;
  if (roll == 1 && OpenBayCommand.canApply(board)) return OpenBayCommand.apply;
  if (roll == 2) return (board) => board.openVipBay();
  if (roll < 5 && CraneCommand.canApply(board)) {
    final buses = board.lot.buses;
    final id = buses[random.nextInt(buses.length)].id;
    return (board) => CraneCommand.apply(board, id);
  }
  final buses = board.lot.tappableBuses;
  if (board.station.isFull || buses.isEmpty) {
    return OpenBayCommand.canApply(board) ? OpenBayCommand.apply : null;
  }
  final id = buses[random.nextInt(buses.length)].id;
  return (board) => board.tapBus(id);
}

/// Plays [level] to its end on two boards, one saved and opened again
/// after every move; the moves made.
int _playTwice(LevelSpec level, Random random) {
  final board = Board.fromLevel(level);
  var reopened = _reopened(board);
  var moves = 0;
  while (board.status != BoardStatus.won) {
    final move = _randomMove(board, random);
    if (move == null) break;
    move(board);
    move(reopened);
    expect(_saved(reopened), _saved(board));
    expect(reopened.status, board.status);
    expect(reopened.jamCause, board.jamCause);
    reopened = _reopened(reopened);
    moves++;
  }
  return moves;
}

void main() {
  final source = LevelSource(
    seeds: SeedList.decode(File('assets/levels/seeds.json').readAsStringSync()),
  );

  test('a board saved after any move goes on the same', () {
    // Hidden buses from 30, locks from 35, barriers from 40.
    for (final levelNumber in [1, 7, 30, 35, 40, 48, 61, 200]) {
      final level = source.specFor(levelNumber);
      for (var seed = 0; seed < 5; seed++) {
        expect(_playTwice(level, Random(seed)), greaterThan(0));
      }
    }
  });

  test('a level saved keeps everything, to restart it', () {
    const codec = LevelSpecCodec();
    for (final levelNumber in [1, 30, 35, 40, 48, 200]) {
      final level = source.specFor(levelNumber);
      final reopened = codec.decode(codec.encode(level));
      expect(const LevelHash().of(reopened), const LevelHash().of(level));
    }
  });
}
