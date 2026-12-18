import 'package:flame/game.dart';
import 'package:flutter/material.dart';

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

class _MyAppState extends State<MyApp> {
  final TowerDefenseGame _game = TowerDefenseGame();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fluttower',
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: const Color(0xFF172C27),
        body: SafeArea(
          child: Column(
            children: [
              GameHud(match: _game.match, selection: _game.selection),
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    GameWidget<TowerDefenseGame>(game: _game),
                    GameResultOverlay(match: _game.match),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
