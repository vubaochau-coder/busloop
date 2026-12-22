import 'dart:async';

import 'package:flutter/services.dart';
import 'package:in_app_update/in_app_update.dart';

import 'app_update_download.dart';
import 'app_update_gateway.dart';
import 'app_update_offer.dart';

/// Google Play's in-app updates (`in_app_update`). Play answers only for an
/// app installed from Play: on a sideloaded or App Distribution build every
/// check fails and is treated as "no update".
final class PlayAppUpdateGateway implements AppUpdateGateway {
  @override
  Future<AppUpdateOffer?> check() async {
    final AppUpdateInfo info;
    try {
      info = await InAppUpdate.checkForUpdate();
    } on PlatformException {
      return null;
    }
    final versionCode = info.availableVersionCode ?? 0;
    if (info.installStatus == InstallStatus.downloaded) {
      return AppUpdateOffer(versionCode: versionCode, downloaded: true);
    }
    return switch (info.updateAvailability) {
      UpdateAvailability.updateAvailable => AppUpdateOffer(
        versionCode: versionCode,
        priority: info.updatePriority,
        flexibleAllowed: info.flexibleUpdateAllowed,
        immediateAllowed: info.immediateUpdateAllowed,
      ),
      // An immediate update the player left (app closed): resume it.
      UpdateAvailability.developerTriggeredUpdateInProgress => AppUpdateOffer(
        versionCode: versionCode,
        priority: 5,
        immediateAllowed: true,
      ),
      _ => null,
    };
  }

  @override
  Future<AppUpdateDownload> downloadFlexible() async {
    try {
      final result = await InAppUpdate.startFlexibleUpdate();
      return switch (result) {
        AppUpdateResult.success => AppUpdateDownload.downloaded,
        AppUpdateResult.userDeniedUpdate => AppUpdateDownload.declined,
        AppUpdateResult.inAppUpdateFailed => AppUpdateDownload.failed,
      };
    } on PlatformException {
      return AppUpdateDownload.failed;
    }
  }

  @override
  Future<void> updateImmediately() async {
    try {
      await InAppUpdate.performImmediateUpdate();
    } on PlatformException {
      // Play could not start it: try again on the next start.
    }
  }

  @override
  void install() {
    // Play restarts the app; the plugin never completes this call.
    unawaited(InAppUpdate.completeFlexibleUpdate().catchError((Object _) {}));
  }
}
