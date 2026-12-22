import 'package:busloop/update/app_update_cubit.dart';
import 'package:busloop/update/app_update_download.dart';
import 'package:busloop/update/app_update_offer.dart';
import 'package:busloop/update/app_update_status.dart';
import 'package:busloop/update/memory_update_snooze_store.dart';
import 'package:busloop/update/update_snooze.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_app_update_gateway.dart';

const _flexible = AppUpdateOffer(
  versionCode: 12,
  flexibleAllowed: true,
  immediateAllowed: true,
);

void main() {
  final now = DateTime.utc(2026, 12, 22, 8);
  late FakeAppUpdateGateway play;
  late MemoryUpdateSnoozeStore snoozes;
  late AppUpdateCubit cubit;

  void build({AppUpdateOffer? offer, DateTime? at}) {
    play = FakeAppUpdateGateway(offer: offer);
    snoozes = MemoryUpdateSnoozeStore();
    cubit = AppUpdateCubit(
      gateway: play,
      snoozes: snoozes,
      now: () => at ?? now,
    );
  }

  test('no update: nothing is asked', () async {
    build();
    await cubit.check();
    expect(cubit.state, AppUpdateStatus.none);
    expect(play.flexibleAsked + play.immediateAsked, 0);
  });

  test('downloaded earlier: ready to restart, nothing is asked', () async {
    build(offer: const AppUpdateOffer(versionCode: 12, downloaded: true));
    await cubit.check();
    expect(cubit.state, AppUpdateStatus.ready);
    expect(play.flexibleAsked, 0);
  });

  test('high priority: Play takes over the screen', () async {
    build(
      offer: const AppUpdateOffer(
        versionCode: 12,
        priority: AppUpdateCubit.immediatePriority,
        flexibleAllowed: true,
        immediateAllowed: true,
      ),
    );
    await cubit.check();
    expect(play.immediateAsked, 1);
    expect(play.flexibleAsked, 0);
  });

  test('high priority without immediate allowed: flexible', () async {
    build(
      offer: const AppUpdateOffer(
        versionCode: 12,
        priority: 5,
        flexibleAllowed: true,
      ),
    );
    await cubit.check();
    expect(play.immediateAsked, 0);
    expect(play.flexibleAsked, 1);
  });

  test('flexible download over: ready, restart installs', () async {
    build(offer: _flexible);
    play.download = AppUpdateDownload.downloaded;
    await cubit.check();
    expect(play.flexibleAsked, 1);
    expect(cubit.state, AppUpdateStatus.ready);
    cubit.install();
    expect(play.installed, 1);
  });

  test('later: answered for this session', () async {
    build(offer: _flexible);
    play.download = AppUpdateDownload.downloaded;
    await cubit.check();
    cubit.later();
    expect(cubit.state, AppUpdateStatus.answered);
  });

  test('declined: that version is not asked for 3 days', () async {
    build(offer: _flexible);
    await cubit.check();
    expect(
      snoozes.saved,
      UpdateSnooze(versionCode: 12, until: now.add(const Duration(days: 3))),
    );
    expect(cubit.state, AppUpdateStatus.none);
    await cubit.check();
    expect(play.flexibleAsked, 1);
  });

  test('snooze over: asked again', () async {
    build(offer: _flexible, at: now.add(const Duration(days: 3)));
    snoozes.saved = UpdateSnooze(
      versionCode: 12,
      until: now.add(const Duration(days: 3)),
    );
    await cubit.check();
    expect(play.flexibleAsked, 1);
  });

  test('a newer version is asked despite the snooze', () async {
    build(offer: const AppUpdateOffer(versionCode: 13, flexibleAllowed: true));
    snoozes.saved = UpdateSnooze(
      versionCode: 12,
      until: now.add(const Duration(days: 3)),
    );
    await cubit.check();
    expect(play.flexibleAsked, 1);
  });

  test('download failed: nothing saved, asked on the next start', () async {
    build(offer: _flexible);
    play.download = AppUpdateDownload.failed;
    await cubit.check();
    expect(snoozes.saved, isNull);
    expect(cubit.state, AppUpdateStatus.none);
  });

  test('flexible not allowed: nothing is asked', () async {
    build(offer: const AppUpdateOffer(versionCode: 12));
    await cubit.check();
    expect(play.flexibleAsked + play.immediateAsked, 0);
  });
}
