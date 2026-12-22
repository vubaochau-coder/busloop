import 'package:flutter_bloc/flutter_bloc.dart';

import 'app_update_download.dart';
import 'app_update_gateway.dart';
import 'app_update_offer.dart';
import 'app_update_status.dart';
import 'update_snooze.dart';
import 'update_snooze_store.dart';

/// Google Play's in-app update (roadmap 10), checked once at app start:
///
/// - priority [immediatePriority] or more (set when the release is
///   uploaded): Play takes over the screen until the app is updated;
/// - otherwise Play asks once and downloads in the background; when the
///   download is over the home screen offers a restart ([install]);
/// - "no thanks" in Play's dialog: that version is not asked again for
///   [snoozeDays] days, a newer version is asked right away.
class AppUpdateCubit extends Cubit<AppUpdateStatus> {
  AppUpdateCubit({
    required AppUpdateGateway gateway,
    required UpdateSnoozeStore snoozes,
    DateTime Function()? now,
  }) : _gateway = gateway,
       _snoozes = snoozes,
       _now = now ?? DateTime.now,
       super(AppUpdateStatus.none);

  static const immediatePriority = 4;
  static const snoozeDays = 3;

  final AppUpdateGateway _gateway;
  final UpdateSnoozeStore _snoozes;
  final DateTime Function() _now;

  /// Call once after the first frame.
  Future<void> check() async {
    final offer = await _gateway.check();
    if (offer == null || isClosed) return;
    if (offer.downloaded) {
      emit(AppUpdateStatus.ready);
      return;
    }
    if (offer.priority >= immediatePriority && offer.immediateAllowed) {
      await _gateway.updateImmediately();
      return;
    }
    if (!offer.flexibleAllowed || await _snoozed(offer)) return;
    final download = await _gateway.downloadFlexible();
    if (isClosed) return;
    switch (download) {
      case AppUpdateDownload.downloaded:
        emit(AppUpdateStatus.ready);
      case AppUpdateDownload.declined:
        await _snoozes.save(
          UpdateSnooze(
            versionCode: offer.versionCode,
            until: _now().toUtc().add(const Duration(days: snoozeDays)),
          ),
        );
      case AppUpdateDownload.failed:
        break;
    }
  }

  /// Restarts the app into the downloaded version.
  void install() {
    _answered();
    _gateway.install();
  }

  /// Keeps the downloaded version for the next start.
  void later() => _answered();

  void _answered() {
    if (state == AppUpdateStatus.ready) emit(AppUpdateStatus.answered);
  }

  Future<bool> _snoozed(AppUpdateOffer offer) async {
    final snooze = await _snoozes.load();
    return snooze != null && snooze.covers(offer.versionCode, _now().toUtc());
  }
}
