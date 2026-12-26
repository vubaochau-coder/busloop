import 'package:busloop/engine/difficulty/lock_trap_check.dart';
import 'package:busloop/engine/generator/level_generator.dart';
import 'package:busloop/engine/level/daily_level.dart';
import 'package:busloop/engine/level/level_spec.dart';
import 'package:busloop/engine/model/barrier.dart';
import 'package:busloop/engine/model/card_spot.dart';
import 'package:busloop/engine/model/heading.dart';
import 'package:busloop/engine/model/lock_kind.dart';
import 'package:test/test.dart';

/// Locks and barriers never trap the player (roadmap 8.4).
void main() {
  /// The daily challenge of 2026-12-24, whose seed is 5.
  LevelSpec christmasEve() {
    final day = DateTime.utc(2026, 12, 24).difference(DateTime.utc(1970));
    final levelNumber = DailyLevel.levelNumberOf(day.inDays);
    return const LevelGenerator().generate(levelNumber, 5)!.level;
  }

  LevelSpec withBarriers(
    LevelSpec level,
    List<Barrier> barriers,
    List<CardSpot> cards,
  ) => LevelSpec(
    width: level.width,
    height: level.height,
    buses: level.buses,
    columns: level.columns,
    bayCount: level.bayCount,
    seed: level.seed,
    barriers: barriers,
    cards: cards,
  );

  test('finds the trap 2026-12-24 had: the yellow card holder needs a yellow '
      'bus kept in by the barrier', () {
    final level = withBarriers(
      christmasEve(),
      const [
        Barrier(x: 10, y: 3, side: Heading.right, lock: LockKind.gold),
        Barrier(x: 8, y: 4, side: Heading.up, lock: LockKind.silver),
      ],
      const [
        CardSpot(column: 8, row: 7, lock: LockKind.gold),
        CardSpot(column: 7, row: 5, lock: LockKind.silver),
      ],
    );
    expect(level.problems(), isEmpty);
    expect(const LockTrapCheck().traps(level), isTrue);
  });

  test('a level without locks and barriers has no trap', () {
    final level = withBarriers(christmasEve(), const [], const []);
    expect(const LockTrapCheck().traps(level), isFalse);
  });

  test('2026-12-24 is now built with its barriers and no trap', () {
    final level = christmasEve();
    expect(level.barriers, hasLength(2));
    // More plays than the generator makes.
    const check = LockTrapCheck(plays: 1000, stubbornPlays: 100);
    expect(check.traps(level), isFalse);
  });
}
