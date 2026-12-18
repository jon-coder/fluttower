import 'dart:math' as math;

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'design/game_theme.dart';
import 'game/tower_defense_game.dart';
import 'ui/game_hud.dart';
import 'l10n/app_localizations.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  TowerDefenseGame _game = TowerDefenseGame();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Flame may resume its engine on foregrounding. The match remains paused
    // until the player explicitly resumes it.
    if (state != AppLifecycleState.resumed) _game.match.pause();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _restart() {
    setState(() => _game = TowerDefenseGame());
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
          final strings = AppLocalizations.of(context)!;
          _game.localize(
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
                          child: Semantics(
                            label: strings.boardLabel(
                              strings.entrance,
                              strings.base,
                            ),
                            child: GameWidget<TowerDefenseGame>(
                              key: ObjectKey(_game),
                              game: _game,
                            ),
                          ),
                        ),
                        Positioned(
                          left: 0,
                          top: 0,
                          width: railWidth,
                          height: headerHeight,
                          child: GameHud(
                            match: _game.match,
                            basePulse: _game.effects.basePulse,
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
                            match: _game.match,
                            selection: _game.selection,
                            buttonWidth: buttonWidth,
                            onRestart: _restart,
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
