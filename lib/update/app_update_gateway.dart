import 'app_update_download.dart';
import 'app_update_offer.dart';

/// Google Play's in-app updates, behind an interface for tests and for
/// the builds that have no Play Store (web, iOS, App Distribution).
abstract interface class AppUpdateGateway {
  /// The newer version on the store; `null` when there is none or the
  /// store cannot be asked (offline, app not installed from Play).
  Future<AppUpdateOffer?> check();

  /// Shows Play's dialog, then downloads in the background. Completes when
  /// the download is over or the player said no.
  Future<AppUpdateDownload> downloadFlexible();

  /// Play takes over the screen and installs the update (the app restarts);
  /// completes only if the player backed out.
  Future<void> updateImmediately();

  /// Installs a downloaded flexible update: the app restarts.
  void install();
}
