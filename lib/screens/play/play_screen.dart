import 'dart:async';

import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../ads/ad_service.dart';
import '../../app_services.dart';
import '../../engine/commands/revive_command.dart';
import '../../engine/level/level_source.dart';
import '../../engine/rules/board_status.dart';
import '../../game/lot_game.dart';
import '../../premium/shop_state.dart';
import 'level_assets.dart';
import 'play_boosters.dart';
import 'play_cubit.dart';
import 'play_feedback.dart';
import 'play_state.dart';
import 'widgets/booster_bar_widget.dart';
import 'widgets/hud_widget.dart';
import 'widgets/pick_banner_widget.dart';
import 'widgets/play_overlay_widget.dart';
import '../shop/shop_sheet_widget.dart';
import '../../core/l10n_ext.dart';
import '../../game/lot_texts.dart';
import '../../widgets/pixel_sheet_widget.dart';

/// The play screen (roadmap 5): HUD, the Flame scene, the booster bar and
/// the cards for unlocks, wins and jams. Levels follow the saved progress.
/// Tapping the coins opens the shop.
class PlayScreen extends StatefulWidget {
  const PlayScreen({super.key, required this.services});

  final AppServices services;

  @override
  State<PlayScreen> createState() => _PlayScreenState();
}

class _PlayScreenState extends State<PlayScreen> {
  AppServices get _services => widget.services;
  late final PlayCubit _cubit = PlayCubit(
    store: _services.store,
    ads: _services.ads,
    economy: _services.economy,
  );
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
  final Stopwatch _clock = Stopwatch();
  StreamSubscription<ShopState>? _shopSub;
  LevelSource? _source;
  LotGame? _game;
  int _total = 0;
  bool _picking = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _shopSub?.cancel();
    _cubit.close();
    super.dispose();
  }

  Future<void> _load() async {
    _source = await const LevelAssets().load(rootBundle);
    await _cubit.load();
    final shop = _services.shop;
    if (shop != null) {
      _shopSub = shop.stream.listen(_claimPacks);
      await _claimPacks(shop.state);
    }
    await _openLevel(_cubit.state.levelNumber);
  }

  /// Adds booster packs paid for in the shop to the inventory.
  Future<void> _claimPacks(ShopState shop) async {
    final packs = shop.premium.unclaimedPacks;
    if (packs == 0) return;
    await _cubit.grantPacks(packs);
    await _services.shop?.claimPacks(packs);
    _feedback.coins();
  }

  /// Builds [levelNumber] off the UI thread (past the seed list the seed
  /// search runs) and starts it.
  Future<void> _openLevel(int levelNumber) async {
    final level = await compute(_source!.specFor, levelNumber);
    if (!mounted) return;
    setState(() {
      _total = level.passengerCount;
      _picking = false;
      final game = _game;
      if (game == null) {
        _game = LotGame(
          level: level,
          onCue: _feedback.cue,
          onSettled: _onSettled,
        );
      } else {
        game.start(level);
      }
    });
    _started(levelNumber);
  }

  void _started(int levelNumber) {
    _clock
      ..reset()
      ..start();
    _services.analytics.levelStart(levelNumber);
  }

  /// Every animation has played: the card shows if the level is over.
  void _onSettled() {
    final game = _game!;
    if (_cubit.state.phase != PlayPhase.playing) return;
    final levelNumber = _cubit.state.levelNumber;
    final seconds = _clock.elapsed.inSeconds;
    switch (game.board.status) {
      case BoardStatus.won:
        _feedback.won();
        _services.analytics.levelWin(
          levelNumber,
          seconds: seconds,
          taps: game.taps,
        );
        _cubit.won();
      case BoardStatus.jammed:
        _feedback.jammed();
        _services.analytics.jam(levelNumber, seconds: seconds, taps: game.taps);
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
    if (await _cubit.doubleCoins()) _feedback.coins();
  }

  void _restart() {
    _cubit.restart();
    setState(() => _picking = false);
    _game?.restart();
    _started(_cubit.state.levelNumber);
  }

  /// After a win: maybe an interstitial, then the next level.
  Future<void> _next() async {
    await _services.ads.onLevelCompleteExit(_cubit.state.levelNumber);
    await _cubit.nextLevel();
    await _openLevel(_cubit.state.levelNumber);
  }

  /// After a win: maybe an interstitial, then home (the progress is
  /// already saved).
  Future<void> _home() async {
    await _services.ads.onLevelCompleteExit(_cubit.state.levelNumber);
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

  Future<void> _toggleSound() async {
    await _services.settings.toggleSound();
    if (mounted) setState(() {});
  }

  void _tell(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(text), duration: const Duration(seconds: 2)),
      );
  }

  void _openShop() {
    final shop = _services.shop;
    if (shop == null) return;
    PixelSheetWidget.show<void>(
      context,
      (_) => ShopSheetWidget(
        shop: shop,
        ads: _services.ads,
        economy: _services.economy,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final game = _game;
    return Scaffold(
      backgroundColor: const Color(0xFF2A2F36),
      body: SafeArea(
        child: game == null
            ? const Center(child: CircularProgressIndicator())
            : BlocBuilder<PlayCubit, PlayState>(
                bloc: _cubit,
                builder: (context, state) => _playing(context, game, state),
              ),
      ),
    );
  }

  Widget _playing(BuildContext context, LotGame game, PlayState state) {
    final l10n = context.l10n;
    game
      ..texts = LotTexts(
        full: l10n.gameFull,
        stationFull: l10n.gameStationFull,
        combo: l10n.gameCombo,
      )
      ..devicePixelRatio = MediaQuery.devicePixelRatioOf(context)
      ..paused = state.unlocked != null;
    final economy = _cubit.economy;
    return Column(
      children: [
        HudWidget(
          game: game,
          total: _total,
          levelNumber: state.levelNumber,
          coins: state.inventory.coins,
          sound: _services.settings.state.sound,
          onSoundToggle: _toggleSound,
          onHome: () => Navigator.maybePop(context),
          onShop: _openShop,
          onRestart: _restart,
        ),
        Expanded(
          child: Stack(
            children: [
              GameWidget(game: game),
              if (_picking) PickBannerWidget(onCancel: _boosters.cancelPick),
              PlayOverlayWidget(
                state: state,
                cubit: _cubit,
                canRevive: ReviveCommand.canApply(game.board),
                onNext: _next,
                onHome: _home,
                onDouble: _doubleCoins,
                onRevive: _revive,
                onRestart: _restart,
              ),
            ],
          ),
        ),
        BoosterBarWidget(
          countOf: state.inventory.countOf,
          unlockLevelOf: (kind) =>
              _cubit.isUnlocked(kind) ? null : economy.unlockLevels[kind],
          price: economy.boosterPrice,
          onUse: _boosters.use,
        ),
      ],
    );
  }
}
