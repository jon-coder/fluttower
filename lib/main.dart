import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'design/game_theme.dart';
import 'game/tower_defense_game.dart';
import 'ui/game_hud.dart';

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
      home: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final hud = GameHud(
                  match: _game.match,
                  selection: _game.selection,
                  basePulse: _game.effects.basePulse,
                );
                final scene = Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      GameWidget<TowerDefenseGame>(
                        key: ObjectKey(_game),
                        game: _game,
                      ),
                      GameOverlay(match: _game.match, onRestart: _restart),
                    ],
                  ),
                );
                final landscape =
                    constraints.maxWidth >= GameMetrics.landscapeBreakpoint &&
                    constraints.maxWidth > constraints.maxHeight;
                return Flex(
                  direction: landscape ? Axis.horizontal : Axis.vertical,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (landscape)
                      SizedBox(
                        width: GameMetrics.landscapeHudWidth,
                        child: SingleChildScrollView(child: hud),
                      )
                    else
                      hud,
                    scene,
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
