import 'app_update_download.dart';
import 'app_update_gateway.dart';
import 'app_update_offer.dart';

/// No Play Store (web, iOS for now, tests): never an update.
final class NoAppUpdateGateway implements AppUpdateGateway {
  const NoAppUpdateGateway();

  @override
  Future<AppUpdateOffer?> check() async => null;

  @override
  Future<AppUpdateDownload> downloadFlexible() async =>
      AppUpdateDownload.failed;

  @override
  Future<void> updateImmediately() async {}

  @override
  void install() {}
}
