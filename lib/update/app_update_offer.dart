/// A newer version of the app on Google Play, as the store reports it.
final class AppUpdateOffer {
  const AppUpdateOffer({
    required this.versionCode,
    this.priority = 0,
    this.flexibleAllowed = false,
    this.immediateAllowed = false,
    this.downloaded = false,
  });

  /// The build number (`+n`) of the newer version.
  final int versionCode;

  /// 0–5, set per release when it is uploaded (`IN_APP_UPDATE_PRIORITY`
  /// of `play_upload.py`); 0 when not set.
  final int priority;

  /// Whether Play can download it in the background while the player plays.
  final bool flexibleAllowed;

  /// Whether Play can take over the screen until it is installed.
  final bool immediateAllowed;

  /// Already downloaded by an earlier flexible update, waiting for a
  /// restart.
  final bool downloaded;
}
