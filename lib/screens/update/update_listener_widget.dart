import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../update/app_update_cubit.dart';
import '../../update/app_update_status.dart';
import '../../widgets/pixel_sheet_widget.dart';
import 'update_ready_sheet_widget.dart';

/// Wraps the home screen: once Google Play has downloaded a new version,
/// offers a restart, but only while the home screen is on top (never in
/// the middle of a level).
class UpdateListenerWidget extends StatefulWidget {
  const UpdateListenerWidget({
    super.key,
    required this.update,
    required this.child,
  });

  /// Add to `MaterialApp.navigatorObservers`, so the offer waits until the
  /// player comes back to the home screen.
  static final routeObserver = RouteObserver<ModalRoute<void>>();

  final AppUpdateCubit update;
  final Widget child;

  @override
  State<UpdateListenerWidget> createState() => _UpdateListenerWidgetState();
}

class _UpdateListenerWidgetState extends State<UpdateListenerWidget>
    with RouteAware {
  bool _showing = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != null) {
      UpdateListenerWidget.routeObserver.subscribe(this, route);
    }
  }

  @override
  void dispose() {
    UpdateListenerWidget.routeObserver.unsubscribe(this);
    super.dispose();
  }

  /// The level is still leaving (home is not "current" yet) and the
  /// navigator is busy: offer after this frame.
  @override
  void didPopNext() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted) unawaited(_offer(onTop: true));
  });

  Future<void> _offer({bool? onTop}) async {
    final update = widget.update;
    final top = onTop ?? ModalRoute.of(context)?.isCurrent ?? false;
    if (_showing || !top || update.state != AppUpdateStatus.ready) return;
    _showing = true;
    final restart = await PixelSheetWidget.show<bool>(
      context,
      (sheet) => UpdateReadySheetWidget(
        onRestart: () => Navigator.pop(sheet, true),
        onLater: () => Navigator.pop(sheet, false),
      ),
    );
    _showing = false;
    if (restart ?? false) {
      update.install();
    } else {
      update.later();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AppUpdateCubit, AppUpdateStatus>(
      bloc: widget.update,
      listenWhen: (before, after) => after == AppUpdateStatus.ready,
      listener: (context, status) => unawaited(_offer()),
      child: widget.child,
    );
  }
}
