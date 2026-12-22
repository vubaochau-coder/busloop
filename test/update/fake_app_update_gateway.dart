import 'package:busloop/update/app_update_download.dart';
import 'package:busloop/update/app_update_gateway.dart';
import 'package:busloop/update/app_update_offer.dart';

/// Play as a test sets it: one [offer], one answer to the flexible dialog.
class FakeAppUpdateGateway implements AppUpdateGateway {
  FakeAppUpdateGateway({
    this.offer,
    this.download = AppUpdateDownload.declined,
  });

  AppUpdateOffer? offer;
  AppUpdateDownload download;
  int flexibleAsked = 0;
  int immediateAsked = 0;
  int installed = 0;

  @override
  Future<AppUpdateOffer?> check() async => offer;

  @override
  Future<AppUpdateDownload> downloadFlexible() async {
    flexibleAsked++;
    return download;
  }

  @override
  Future<void> updateImmediately() async => immediateAsked++;

  @override
  void install() => installed++;
}
