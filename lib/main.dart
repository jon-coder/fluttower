import 'dart:async';
import 'dart:math' as math;

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'audio/music_controller.dart';
import 'design/game_theme.dart';
import 'game/tower_defense_game.dart';
import 'ui/game_hud.dart';
import 'ui/main_menu.dart';
import 'ui/board_accessibility.dart';
import 'l10n/app_localizations.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key, this.musicController});

  final MusicController? musicController;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  TowerDefenseGame? _game;
  late final MusicController _music;
  late bool _foreground;

  @override
  void initState() {
    super.initState();
    final binding = WidgetsBinding.instance;
    _music = widget.musicController ?? MusicController();
    _foreground =
        binding.lifecycleState == null ||
        binding.lifecycleState == AppLifecycleState.resumed;
    binding.addObserver(this);
    _syncMusic();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Flame may resume its engine on foregrounding. The match remains paused
    // until the player explicitly resumes it.
    _foreground = state == AppLifecycleState.resumed;
    if (!_foreground) _game?.match.pause();
    _syncMusic();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _game?.match.removeListener(_syncMusic);
    unawaited(_music.dispose());
    super.dispose();
  }

  void _startGame() {
    if (_game == null) _restart();
  }

  void _returnToMenu() => _replaceGame(null);

  void _restart() => _replaceGame(TowerDefenseGame());

  void _replaceGame(TowerDefenseGame? game) {
    _game?.match.removeListener(_syncMusic);
    setState(() => _game = game);
    game?.match.addListener(_syncMusic);
    _syncMusic();
  }

  void _syncMusic() {
    final game = _game;
    unawaited(
      _music.update(
        track: game == null ? MusicTrack.menu : MusicTrack.gameplay,
        playing: _foreground && !(game?.match.isPaused ?? false),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fluttower',
      debugShowCheckedModeBanner: false,
      theme: fluttowerTheme(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: const [Locale('pt', 'BR'), Locale('en')],
      localeListResolutionCallback: (locales, _) =>
          locales?.firstOrNull?.languageCode == 'pt'
          ? const Locale('pt', 'BR')
          : const Locale('en'),
      home: Builder(
        builder: (context) {
          final game = _game;
          if (game == null) {
            return AnnotatedRegion<SystemUiOverlayStyle>(
              value: SystemUiOverlayStyle.light,
              child: MainMenu(onPlay: _startGame),
            );
          }
          final strings = AppLocalizations.of(context)!;
          game.effects.reduceMotion = MediaQuery.disableAnimationsOf(context);
          game.localize(
            entrance: strings.entrance,
            base: strings.base,
            reward: strings.reward,
          );
          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle.light,
            child: Scaffold(
              body: SafeArea(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final landscape =
                        constraints.maxWidth > constraints.maxHeight;
                    final scale =
                        MediaQuery.textScalerOf(context).scale(16) / 16;
                    final railWidth = landscape
                        ? math.min(
                            GameMetrics.landscapeHudWidth,
                            constraints.maxWidth * .48,
                          )
                        : constraints.maxWidth;
                    final headerHeight = 96.0 + math.max(0.0, scale - 1) * 32;
                    final actionsHeight = 174.0 + math.max(0.0, scale - 1) * 70;
                    final buttonWidth = math.min(148.0, (railWidth - 42) / 2);
                    // Stable child positions keep the Flame widget mounted on locale or orientation changes.
                    return Stack(
                      children: [
                        Positioned(
                          left: landscape ? railWidth : 0,
                          top: landscape ? 0 : headerHeight,
                          right: 0,
                          bottom: landscape ? 0 : actionsHeight,
                          child: BoardAccessibility(
                            game: game,
                            child: GameWidget<TowerDefenseGame>(
                              key: ObjectKey(game),
                              game: game,
                            ),
                          ),
                        ),
                        Positioned(
                          left: 0,
                          top: 0,
                          width: railWidth,
                          height: headerHeight,
                          child: GameHud(
                            match: game.match,
                            basePulse: game.effects.basePulse,
                            buttonWidth: buttonWidth,
                          ),
                        ),
                        Positioned(
                          left: 0,
                          bottom: 0,
                          top: landscape ? headerHeight : null,
                          height: landscape ? null : actionsHeight,
                          width: railWidth,
                          child: GameActions(
                            match: game.match,
                            selection: game.selection,
                            buttonWidth: buttonWidth,
                            onRestart: _restart,
                            onMainMenu: _returnToMenu,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
