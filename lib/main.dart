import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import 'game/tower_defense_game.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fluttower',
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: const Color(0xFF172C27),
        body: SafeArea(
          child: GameWidget<TowerDefenseGame>.controlled(
            gameFactory: TowerDefenseGame.new,
          ),
        ),
      ),
    );
  }
}
