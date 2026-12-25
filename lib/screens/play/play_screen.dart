import 'dart:async';

import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../ads/ad_service.dart';
import '../../app_services.dart';
import '../../economy/challenge_day.dart';
import '../../engine/commands/booster_kind.dart';
import '../../engine/commands/revive_command.dart';
import '../../engine/level/level_source.dart';
import '../../engine/rules/board_status.dart';
import '../../game/lot_game.dart';
import '../../settings/scene_choice.dart';
import 'level_assets.dart';
import 'lot_texts_l10n.dart';
import 'play_bays.dart';
import 'play_boosters.dart';
import 'play_celebration.dart';
import 'play_shop.dart';
import 'play_cubit.dart';
import 'play_feedback.dart';
import 'play_report.dart';
import 'play_state.dart';
import '../../widgets/pixel_sheet_widget.dart';
import '../settings/settings_sheet_widget.dart';
import 'widgets/booster_bar_widget.dart';
import 'widgets/booster_help_widget.dart';
import 'widgets/hud_widget.dart';
import '../../widgets/pixel_loading_widget.dart';
import '../../widgets/pixel_toast_widget.dart';
import 'widgets/play_overlay_widget.dart';
import '../../core/l10n_ext.dart';

/// The play screen (roadmap 5): HUD, the Flame scene, the booster bar and
/// the cards for unlocks, wins and jams. Levels follow the saved progress,
/// or it plays one [challenge] day (roadmap 9) and goes back after a win.
/// Tapping the coins opens the shop.
class PlayScreen extends StatefulWidget {
  const PlayScreen({super.key, required this.services, this.challenge});

  final AppServices services;
  final ChallengeDay? challenge;

  @override
  State<PlayScreen> createState() => _PlayScreenState();
}

class _PlayScreenState extends State<PlayScreen> {
  AppServices get _services => widget.services;
  late final PlayCubit _cubit = PlayCubit(
    store: _services.store,
    wallet: _services.wallet,
    ads: _services.ads,
    economy: _services.economy,
    challenges: _services.challenges,
    challenge: widget.challenge,
  );
  late final PlayReport _report = PlayReport(_services.analytics);
  late final PlayFeedback _feedback = PlayFeedback(
    settings: () => _services.settings.state,
    engine: _services.sound,
  );
  late final PlayBoosters _boosters = PlayBoosters(
    game: () => _game!,
    cubit: _cubit,
    feedback: _feedback,
    analytics: _services.analytics,
    tell: _tell,
    l10n: () => context.l10n,
    onPicking: (picking) => setState(() => _picking = picking),
  );
  late final PlayBays _bays = PlayBays(
    game: () => _game!,
    cubit: _cubit,
    feedback: _feedback,
    analytics: _services.analytics,
    adReady: _adReady,
    openPremium: () => _shop.openPremium(context, _tell),
  );
  late final PlayShop _shop = PlayShop(
    services: _services,
    cubit: _cubit,
    feedback: _feedback,
    game: () => _game,
  );
  late final PlayCelebration _celebration = PlayCelebration(
    onLand: _feedback.coinLanded,
  );
  LevelSource? _source;
  LotGame? _game;
  bool _picking = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _shop.dispose();
    _celebration.dispose();
    _cubit.close();
    super.dispose();
  }

  Future<void> _load() async {
    _source = await const LevelAssets().load(rootBundle);
    await _cubit.load();
    await _shop.listen();
    await _openLevel(_cubit.state.levelNumber);
  }

  /// Builds [levelNumber] off the UI thread (past the seed list the seed
  /// search runs) and starts it.
  Future<void> _openLevel(int levelNumber) async {
    final level = await compute(_source!.specFor, levelNumber);
    if (!mounted) return;
    setState(() {
      _picking = false;
      final game = _game;
      if (game == null) {
        _game = LotGame(
          level: level,
          vip: _shop.vip,
          onCue: _feedback.cue,
          onSettled: _onSettled,
          onBayTap: _bays.tap,
          ambienceOf: () => _services.settings.state.ambienceAt(DateTime.now()),
          skinOf: () => _services.busSkin,
          passengerSkinOf: () => _services.passengerSkin,
          effectsOf: () => _services.settings.state.busEffects,
        );
      } else {
        game.start(level);
      }
    });
    _started();
    await _cubit.meet(level);
  }

  void _started() => _report.started(_cubit.state, vip: _shop.vip);

  /// Every animation has played: the card shows if the level is over.
  void _onSettled() {
    final game = _game!;
    if (_cubit.state.phase != PlayPhase.playing) return;
    switch (game.board.status) {
      case BoardStatus.won:
        _feedback.won();
        _celebration.expect(_cubit.state.inventory.coins);
        _report.won(_cubit.state, taps: game.taps);
        _cubit.won();
      case BoardStatus.jammed:
        _feedback.jammed();
        _report.jammed(_cubit.state, taps: game.taps);
        _cubit.jammed();
      case BoardStatus.playing:
        break;
    }
  }

  /// False, with a notice, when the rewarded ad of [placement] is not
  /// loaded yet.
  bool _adReady(AdPlacement placement) {
    final ads = _services.ads;
    if (!ads.isEnabled || ads.isReady(placement)) return true;
    _tell(context.l10n.adNotReady);
    return false;
  }

  Future<void> _doubleCoins() async {
    if (!_adReady(AdPlacement.doubleCoins)) return;
    _celebration.expect(_cubit.state.inventory.coins);
    if (!await _cubit.doubleCoins()) _celebration.settle();
  }

  void _restart() {
    _cubit.restart();
    setState(() => _picking = false);
    _game?.restart();
    _started();
  }

  /// After a win: maybe an interstitial, then the next level.
  Future<void> _next() async {
    await _services.ads.onLevelCompleteExit(_cubit.state.levelNumber);
    await _cubit.nextLevel();
    await _openLevel(_cubit.state.levelNumber);
  }

  /// After a win: maybe an interstitial (never after a daily challenge),
  /// then back (the progress is already saved).
  Future<void> _home() async {
    if (widget.challenge == null) {
      await _services.ads.onLevelCompleteExit(_cubit.state.levelNumber);
    }
    if (mounted) await Navigator.maybePop(context);
  }

  Future<void> _revive({required bool byAd}) async {
    final game = _game!;
    if (!ReviveCommand.canApply(game.board)) return;
    if (byAd && !_adReady(AdPlacement.revive)) return;
    final paid = byAd
        ? await _cubit.reviveWithAd()
        : await _cubit.reviveWithCoins();
    if (!paid) return;
    game.play(ReviveCommand.apply(game.board));
    _services.analytics.revive(_cubit.state.levelNumber, byAd: byAd);
  }

  void _tell(String text) {
    // Over the booster bar, which stays in sight.
    PixelToastWidget.show(ScaffoldMessenger.of(context), text, bottom: 96);
  }

  @override
  Widget build(BuildContext context) {
    final game = _game;
    return Scaffold(
      backgroundColor: const Color(0xFF2A2F36),
      body: SafeArea(
        child: game == null
            ? const Center(child: PixelLoadingWidget())
            : BlocBuilder<PlayCubit, PlayState>(
                bloc: _cubit,
                builder: (context, state) => _playing(context, game, state),
              ),
      ),
    );
  }

  /// The level that unlocks [kind], or null once it is unlocked.
  int? _lockedUntil(BoosterKind kind) =>
      _cubit.isUnlocked(kind) ? null : _cubit.economy.unlockLevels[kind];

  Widget _playing(BuildContext context, LotGame game, PlayState state) {
    final l10n = context.l10n;
    game
      ..texts = l10n.lotTexts
      ..devicePixelRatio = MediaQuery.devicePixelRatioOf(context)
      ..bayPrice = _cubit.economy.bayPrice
      ..bayByAd = _cubit.bayByAd
      ..paused = state.introducing;
    final economy = _cubit.economy;
    return Column(
      children: [
        ListenableBuilder(
          listenable: _celebration,
          builder: (context, _) => HudWidget(
            levelNumber: state.levelNumber,
            challenge: state.challenge?.date,
            coins: _celebration.shownCoins(state),
            walletKey: _celebration.walletKey,
            onSettings: () => SettingsSheetWidget.show(context, _services),
            onHome: () => Navigator.maybePop(context),
            onShop: () => _shop.openShop(context),
          ),
        ),
        Expanded(
          child: Stack(
            children: [
              GameWidget(game: game),
              PlayOverlayWidget(
                state: state,
                cubit: _cubit,
                canRevive: ReviveCommand.canApply(game.board),
                jamCause: game.board.jamCause,
                bayCount: game.board.station.bayCount,
                onNext: _next,
                onHome: _home,
                onDouble: _doubleCoins,
                onRevive: _revive,
                onRestart: _restart,
                celebration: _celebration,
              ),
            ],
          ),
        ),
        BoosterBarWidget(
          countOf: state.inventory.countOf,
          picking: _picking ? BoosterKind.crane : null,
          unlockLevelOf: _lockedUntil,
          price: economy.boosterPrice,
          onUse: _boosters.use,
          onHelp: () => PixelSheetWidget.show<void>(
            context,
            (_) => BoosterHelpWidget(unlockLevelOf: _lockedUntil),
          ),
        ),
      ],
    );
  }
}
