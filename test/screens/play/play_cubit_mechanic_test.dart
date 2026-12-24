import 'package:busloop/data/mechanic.dart';
import 'package:busloop/data/memory_game_store.dart';
import 'package:busloop/data/progress.dart';
import 'package:busloop/engine/level/level_spec.dart';
import 'package:busloop/screens/play/play_state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../engine/lot_test_helpers.dart';
import 'play_cubit_test.dart' show loaded;

/// The card of a mechanic met for the first time (roadmap 4.9).
void main() {
  LevelSpec withHidden({required bool hidden}) {
    final sample = sampleLevel();
    return level(
      buses: [
        for (final bus in sample.buses)
          hidden && bus.id == 2 ? bus.asHidden() : bus,
      ],
      columns: sample.columns,
      bayCount: sample.bayCount,
    );
  }

  test('a level with hidden buses shows their card once, saved', () async {
    final store = MemoryGameStore();
    final cubit = await loaded(store);
    await cubit.meet(withHidden(hidden: true));
    expect(cubit.state.mechanic, Mechanic.hiddenBus);
    expect(cubit.state.introducing, isTrue);
    expect(store.savedProgress.mechanicsSeen, {Mechanic.hiddenBus});
    cubit.mechanicSeen();
    expect(cubit.state.mechanic, isNull);
    await cubit.meet(withHidden(hidden: true));
    expect(cubit.state.mechanic, isNull);
  });

  test('a plain level shows no card', () async {
    final cubit = await loaded(MemoryGameStore());
    await cubit.meet(withHidden(hidden: false));
    expect(cubit.state.mechanic, isNull);
    expect(cubit.state.introducing, isFalse);
  });

  test('mechanics seen are saved and read back', () {
    const progress = Progress(mechanicsSeen: {Mechanic.hiddenBus});
    expect(Progress.fromJson(progress.toJson()), progress);
    final old = Map.of(progress.toJson())..remove('mechanicsSeen');
    expect(Progress.fromJson(old)!.mechanicsSeen, isEmpty);
    final newer = Map.of(progress.toJson())
      ..['mechanicsSeen'] = ['hiddenBus', 'lockedBus'];
    expect(Progress.fromJson(newer)!.mechanicsSeen, {Mechanic.hiddenBus});
  });

  test('the phase stays playing while the card shows', () async {
    final cubit = await loaded(MemoryGameStore());
    await cubit.meet(withHidden(hidden: true));
    expect(cubit.state.phase, PlayPhase.playing);
  });
}
