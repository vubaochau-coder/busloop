import 'package:busloop/l10n/app_localizations.dart';
import 'package:busloop/screens/update/update_listener_widget.dart';
import 'package:busloop/screens/update/update_ready_sheet_widget.dart';
import 'package:busloop/update/app_update_cubit.dart';
import 'package:busloop/update/app_update_download.dart';
import 'package:busloop/update/app_update_offer.dart';
import 'package:busloop/update/app_update_status.dart';
import 'package:busloop/update/memory_update_snooze_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../update/fake_app_update_gateway.dart';

void main() {
  late FakeAppUpdateGateway play;
  late AppUpdateCubit cubit;

  setUp(() {
    play = FakeAppUpdateGateway(
      offer: const AppUpdateOffer(versionCode: 12, flexibleAllowed: true),
      download: AppUpdateDownload.downloaded,
    );
    cubit = AppUpdateCubit(gateway: play, snoozes: MemoryUpdateSnoozeStore());
  });

  Future<void> pumpHome(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      navigatorObservers: [UpdateListenerWidget.routeObserver],
      home: UpdateListenerWidget(
        update: cubit,
        child: const Scaffold(body: Text('home')),
      ),
    ),
  );

  testWidgets('downloaded: the home screen offers a restart', (tester) async {
    await pumpHome(tester);
    await cubit.check();
    await tester.pumpAndSettle();
    expect(find.byType(UpdateReadySheetWidget), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('update-restart')));
    await tester.pumpAndSettle();
    expect(play.installed, 1);
    expect(find.byType(UpdateReadySheetWidget), findsNothing);
  });

  testWidgets('later: closed and not offered again', (tester) async {
    await pumpHome(tester);
    await cubit.check();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('update-later')));
    await tester.pumpAndSettle();
    expect(find.byType(UpdateReadySheetWidget), findsNothing);
    expect(cubit.state, AppUpdateStatus.answered);
    expect(play.installed, 0);
  });

  testWidgets('waits while a level is on top', (tester) async {
    await pumpHome(tester);
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    _pushLevel(navigator);
    await tester.pumpAndSettle();
    await cubit.check();
    await tester.pumpAndSettle();
    expect(find.byType(UpdateReadySheetWidget), findsNothing);
    navigator.pop();
    await tester.pumpAndSettle();
    expect(find.byType(UpdateReadySheetWidget), findsOneWidget);
  });
}

void _pushLevel(NavigatorState navigator) {
  navigator
      .push(
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: Text('level')),
        ),
      )
      .ignore();
}
