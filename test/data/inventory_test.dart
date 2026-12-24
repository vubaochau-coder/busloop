import 'package:busloop/data/inventory.dart';
import 'package:busloop/engine/commands/booster_kind.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('coins, boosters, gifts and deliveries survive JSON', () {
    const inventory = Inventory(
      coins: 42,
      boosters: {BoosterKind.crane: 2},
      gifted: {BoosterKind.crane},
      received: {'booster_pack': 3, 'premium_coins': 1},
    );
    expect(Inventory.fromJson(inventory.toJson()), inventory);
    expect(Inventory.fromJson(inventory.toJson())!.receivedOf('x'), 0);
  });

  test('saves from before deliveries were noted have received none', () {
    final inventory = Inventory.fromJson({
      'v': 1,
      'coins': 5,
      'boosters': <String, Object?>{},
      'gifted': <Object?>[],
    });
    expect(inventory, const Inventory(coins: 5));
    expect(inventory!.received, isEmpty);
  });

  test('unreadable deliveries make the save unreadable', () {
    expect(
      Inventory.fromJson({
        'v': 1,
        'coins': 5,
        'boosters': <String, Object?>{},
        'gifted': <Object?>[],
        'received': 3,
      }),
      isNull,
    );
  });
}
