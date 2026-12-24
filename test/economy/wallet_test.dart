import 'package:busloop/data/inventory.dart';
import 'package:busloop/data/inventory_store.dart';
import 'package:busloop/data/memory_game_store.dart';
import 'package:busloop/economy/wallet.dart';
import 'package:busloop/economy/wallet_change.dart';
import 'package:busloop/engine/commands/booster_kind.dart';
import 'package:flutter_test/flutter_test.dart';

/// A store whose reads and saves take a while, so that changes asked at
/// once really overlap (a read-change-save without turns would lose one).
class _SlowStore implements InventoryStore {
  _SlowStore({Inventory savedInventory = const Inventory()})
    : _saved = savedInventory;

  Inventory _saved;
  Inventory get savedInventory => _saved;

  @override
  Future<Inventory> inventory() async {
    await Future<void>.delayed(const Duration(milliseconds: 2));
    return _saved;
  }

  @override
  Future<void> saveInventory(Inventory inventory) async {
    await Future<void>.delayed(const Duration(milliseconds: 2));
    _saved = inventory;
  }
}

const crane = BoosterKind.crane;

void main() {
  group('WalletChange', () {
    test('adds and spends coins and boosters, marks gifts', () {
      const before = Inventory(coins: 100, boosters: {crane: 1});
      final after = const WalletChange(
        coins: -40,
        boosters: {crane: 2},
        gifted: {crane},
      ).applyTo(before)!;
      expect(after.coins, 60);
      expect(after.countOf(crane), 3);
      expect(after.gifted, {crane});
    });

    test('notes deliveries, never counts one down', () {
      const before = Inventory(received: {'booster_pack': 2});
      final after = const WalletChange(
        coins: 300,
        received: {'booster_pack': 3},
      ).applyTo(before)!;
      expect(after.receivedOf('booster_pack'), 3);
      expect(
        const WalletChange(received: {'booster_pack': 1}).applyTo(before),
        isNull,
      );
    });

    test('never leaves coins or a booster below 0', () {
      const before = Inventory(coins: 10, boosters: {crane: 1});
      expect(const WalletChange(coins: -11).applyTo(before), isNull);
      expect(const WalletChange(boosters: {crane: -2}).applyTo(before), isNull);
      expect(const WalletChange(coins: -10).applyTo(before)!.coins, 0);
    });
  });

  test('reads the saved inventory and saves every change', () async {
    final store = MemoryGameStore(savedInventory: const Inventory(coins: 5));
    final wallet = Wallet(store);
    expect((await wallet.load()).coins, 5);
    final after = await wallet.apply(const WalletChange(coins: 300));
    expect(after!.coins, 305);
    expect(wallet.inventory.coins, 305);
    expect(store.savedInventory.coins, 305);
  });

  test('a change spending more than owned changes nothing', () async {
    final store = MemoryGameStore(savedInventory: const Inventory(coins: 50));
    final wallet = Wallet(store);
    expect(await wallet.apply(const WalletChange(coins: -100)), isNull);
    expect(store.savedInventory.coins, 50);
  });

  test('changes asked at once all count, none overwrites another', () async {
    final store = _SlowStore(savedInventory: const Inventory(coins: 0));
    final wallet = Wallet(store);
    await Future.wait([
      for (var i = 0; i < 20; i++) wallet.apply(const WalletChange(coins: 10)),
      wallet.apply(const WalletChange(boosters: {crane: 3})),
    ]);
    expect(store.savedInventory.coins, 200);
    expect(store.savedInventory.countOf(crane), 3);
  });

  test('two spends at once never spend the same coins twice', () async {
    final store = _SlowStore(savedInventory: const Inventory(coins: 100));
    final wallet = Wallet(store);
    final paid = await Future.wait([
      wallet.apply(const WalletChange(coins: -100)),
      wallet.apply(const WalletChange(coins: -100)),
    ]);
    expect(paid.where((p) => p != null), hasLength(1));
    expect(store.savedInventory.coins, 0);
  });

  test('a decision sees the inventory the change before it left', () async {
    final store = _SlowStore(savedInventory: const Inventory(coins: 100));
    final wallet = Wallet(store);
    // Use a booster if one is owned, else pay 100 coins: the second one
    // must see the booster bought by the first change.
    WalletChange useOrPay(Inventory i) => i.countOf(crane) > 0
        ? const WalletChange(boosters: {crane: -1})
        : const WalletChange(coins: -100);
    final results = await Future.wait([
      wallet.apply(const WalletChange(boosters: {crane: 1})),
      wallet.update(useOrPay),
      wallet.update(useOrPay),
    ]);
    expect(results.every((r) => r != null), isTrue);
    expect(store.savedInventory.coins, 0);
    expect(store.savedInventory.countOf(crane), 0);
  });

  test('beforeSave and afterSave run in the same turn, in order', () async {
    final wallet = Wallet(_SlowStore());
    final log = <String>[];
    await Future.wait([
      wallet.update(
        (_) => const WalletChange(coins: 1),
        beforeSave: () async => log.add('a before'),
        afterSave: () async {
          await Future<void>.delayed(const Duration(milliseconds: 5));
          log.add('a after');
        },
      ),
      wallet.update((_) {
        log.add('b decides');
        return const WalletChange(coins: 1);
      }),
    ]);
    expect(log, ['a before', 'a after', 'b decides']);
  });

  test('a failing change does not block the next ones', () async {
    final store = MemoryGameStore();
    final wallet = Wallet(store);
    final failed = wallet.update((_) => throw StateError('broken'));
    await expectLater(failed, throwsStateError);
    expect(await wallet.apply(const WalletChange(coins: 7)), isNotNull);
    expect(store.savedInventory.coins, 7);
  });

  test('every saved change is announced', () async {
    final wallet = Wallet(MemoryGameStore());
    final seen = <int>[];
    final sub = wallet.changes.listen((i) => seen.add(i.coins));
    await wallet.apply(const WalletChange(coins: 3));
    await wallet.apply(const WalletChange(coins: -100));
    await wallet.apply(const WalletChange(coins: 4));
    await Future<void>.delayed(Duration.zero);
    await sub.cancel();
    expect(seen, [3, 7]);
  });
}
