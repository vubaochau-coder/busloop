import 'update_snooze.dart';
import 'update_snooze_store.dart';

/// Keeps the snooze in memory (tests, and when the box cannot be opened).
final class MemoryUpdateSnoozeStore implements UpdateSnoozeStore {
  MemoryUpdateSnoozeStore([this.saved]);

  UpdateSnooze? saved;

  @override
  Future<UpdateSnooze?> load() async => saved;

  @override
  Future<void> save(UpdateSnooze snooze) async => saved = snooze;
}
