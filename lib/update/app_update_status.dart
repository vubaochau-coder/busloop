/// What the home screen shows about a Google Play update.
enum AppUpdateStatus {
  /// Nothing: no update, or Play is still handling it.
  none,

  /// Downloaded: ask the player to restart.
  ready,

  /// Downloaded, and the player already answered this session (restart,
  /// or "Later": installed on the next start).
  answered,
}
