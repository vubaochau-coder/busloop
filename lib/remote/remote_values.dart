/// Numbers that Remote Config can change without a release (roadmap 10:
/// ads, prices and economy only, never the difficulty).
abstract interface class RemoteValues {
  /// The value of [key], or its packaged default (`RemoteKeys.defaults`).
  int intOf(String key);
}
