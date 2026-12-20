/// Asks for ad consent.
abstract class ConsentGate {
  /// Refreshes the status and shows the form if required (only when not
  /// asked yet).
  Future<void> gather();

  Future<bool> canRequestAds();

  /// The user must be able to change the choice (needs a settings entry).
  Future<bool> privacyOptionsRequired();

  Future<void> showPrivacyOptions();
}
