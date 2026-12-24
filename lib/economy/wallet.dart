import 'dart:async';

import '../data/inventory.dart';
import '../data/inventory_store.dart';
import 'wallet_change.dart';

/// Decides the change to make from the coins and boosters as they are now;
/// `null` changes nothing.
typedef WalletDecision = FutureOr<WalletChange?> Function(Inventory inventory);

/// The one keeper of the player's coins and boosters (roadmap 3.3, 10).
///
/// Every change goes through [apply] or [update], one at a time in the
/// order asked: each one sees the inventory as the previous one left it,
/// checks it, saves the result and only then lets the next one in. So two
/// changes asked at once (a booster used while a pack bought in the Play
/// Store comes in) can neither overwrite each other nor both spend the
/// same coins. Screens read [inventory] and follow [changes]; nothing else
/// saves the inventory (`tools/check_conventions.dart` checks it).
///
/// There is one wallet per saved game: the app keeps it in `AppServices`.
final class Wallet {
  Wallet(this._store);

  final InventoryStore _store;
  final StreamController<Inventory> _changes =
      StreamController<Inventory>.broadcast();
  Inventory _inventory = const Inventory();
  bool _loaded = false;

  /// The end of the line of changes asked: the next one waits for it;
  /// `null` when the line is empty.
  Future<void>? _last;

  /// The coins and boosters after the last change (a new player's before
  /// [load]).
  Inventory get inventory => _inventory;

  /// Every inventory saved from now on.
  Stream<Inventory> get changes => _changes.stream;

  /// Reads the saved inventory (once), after the changes already asked.
  Future<Inventory> load() => _inTurn(() async {
    await _ensureLoaded();
    return _inventory;
  });

  /// Makes [change]; returns the new inventory, or `null` when it would
  /// spend more coins or boosters than owned (nothing changes then).
  Future<Inventory?> apply(WalletChange change) => update((_) => change);

  /// Makes the change [decide] picks from the inventory as it is when this
  /// turn comes. [beforeSave] and [afterSave] run in the same turn, around
  /// saving, for what is saved elsewhere with it (a weekly pack marked
  /// bought, a purchase marked given); they must not use the wallet. Returns
  /// the new inventory, or `null` when nothing changed.
  Future<Inventory?> update(
    WalletDecision decide, {
    Future<void> Function()? beforeSave,
    Future<void> Function()? afterSave,
  }) => _inTurn(() async {
    await _ensureLoaded();
    final change = await decide(_inventory);
    if (change == null || change.isEmpty) return null;
    final next = change.applyTo(_inventory);
    if (next == null) return null;
    if (beforeSave != null) await beforeSave();
    await _store.saveInventory(next);
    _inventory = next;
    _changes.add(next);
    if (afterSave != null) await afterSave();
    return next;
  });

  Future<void> _ensureLoaded() async {
    if (_loaded) return;
    _inventory = await _store.inventory();
    _loaded = true;
  }

  /// Runs [task] once every change asked before it is done, even a failed
  /// one. An empty line starts it at once (no future is kept between
  /// changes, so the wallet works in any zone).
  Future<T> _inTurn<T>(Future<T> Function() task) {
    final previous = _last;
    final result = previous == null ? task() : previous.then((_) => task());
    final done = result.then<void>((_) {}, onError: (Object _) {});
    _last = done;
    unawaited(
      done.then((_) {
        if (identical(_last, done)) _last = null;
      }),
    );
    return result;
  }
}
