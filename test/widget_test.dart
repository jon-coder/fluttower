import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluttower/game/board.dart';
import 'package:fluttower/game/tower_defense_game.dart';
import 'package:fluttower/main.dart';

void main() {
  testWidgets('App mounts a single game widget', (tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.byType(GameWidget<TowerDefenseGame>), findsOneWidget);
  });

  testWidgets('HUD tracks the demonstration enemy reaching the base', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    final game = tester
        .state<GameWidgetState<TowerDefenseGame>>(
          find.byType(GameWidget<TowerDefenseGame>),
        )
        .currentGame;
    expect(find.text('Vidas 10'), findsOneWidget);
    expect(game.match.activeEnemies, isEmpty);
    await tester.pump(const Duration(seconds: 5));
    expect(game.match.activeEnemies, isEmpty);
    await tester.tap(find.text('Iniciar combate'));
    await tester.pump();
    expect(game.match.activeEnemies, hasLength(1));

    final enemy = game.match.activeEnemies.single;
    final startDistance = enemy.distanceTravelled;
    await tester.pump(const Duration(seconds: 7));
    expect(enemy.distanceTravelled, closeTo(startDistance + 7, 0.001));
    expect(find.text('Vidas 10'), findsOneWidget);

    await tester.pump(const Duration(seconds: 17));
    await tester.pump();
    expect(find.text('Vidas 9'), findsOneWidget);
    expect(game.match.activeEnemies, isEmpty);

    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Vidas 9'), findsOneWidget);
  });

  testWidgets('tap builds and selects a tower before starting combat', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final gameWidget = find.byType(GameWidget<TowerDefenseGame>);
    final game = tester
        .state<GameWidgetState<TowerDefenseGame>>(gameWidget)
        .currentGame;
    final origin = tester.getTopLeft(gameWidget);
    const cell = (column: 2, row: 1);
    await tester.tapAt(origin + game.layout.cellCenter(cell));
    await tester.pump(const Duration(milliseconds: 50));

    expect(game.match.towers, hasLength(1));
    expect(game.selectedTower?.cell, cell);
    await tester.tapAt(origin + game.layout.cellCenter(cell));
    await tester.pump(const Duration(milliseconds: 50));
    expect(game.match.towers, hasLength(1));

    await tester.tap(find.text('Iniciar combate'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(game.match.defeatedEnemies, 1);
    expect(game.match.activeEnemies, isEmpty);
    expect(find.text('Vidas 10'), findsOneWidget);
  });

  for (final size in [const Size(390, 844), const Size(844, 390)]) {
    testWidgets('Tapping each curve selects its cell at $size', (tester) async {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final game = TowerDefenseGame();
      await tester.pumpWidget(GameWidget(game: game));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      for (final cell in Board.waypoints) {
        await tester.tapAt(game.layout.cellCenter(cell));
        await tester.pump(const Duration(milliseconds: 50));
        expect(game.selectedCell, cell);
      }
      await tester.tapAt(const Offset(1, 1));
      await tester.pump(const Duration(milliseconds: 50));
      expect(game.selectedCell, isNull);
    });
  }
}
