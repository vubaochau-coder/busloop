import 'update_snooze.dart';

/// Where the last "not now" to an update is kept (`busloop_update_v1`).
abstract interface class UpdateSnoozeStore {
  /// The saved snooze, or `null`.
  Future<UpdateSnooze?> load();

  Future<void> save(UpdateSnooze snooze);
}
