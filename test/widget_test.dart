import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluttower/game/board.dart';
import 'package:fluttower/game/match_state.dart';
import 'package:fluttower/game/tower_defense_game.dart';
import 'package:fluttower/main.dart';

void main() {
  testWidgets('App mounts a single game widget', (tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.byType(GameWidget<TowerDefenseGame>), findsOneWidget);
  });

  testWidgets('HUD tracks waves, interval and defeat', (tester) async {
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
    await tester.tap(find.text('Iniciar onda'));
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
    expect(game.match.activeEnemies, hasLength(4));
    expect(find.text('Onda 1/5'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );

    await tester.pump(const Duration(seconds: 4));
    expect(find.text('Vidas 5'), findsOneWidget);
    expect(game.match.phase, MatchPhase.interval);
    expect(find.text('Intervalo'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNotNull,
    );
    const intervalCell = (column: 8, row: 0);
    final gameOrigin = tester.getTopLeft(
      find.byType(GameWidget<TowerDefenseGame>),
    );
    await tester.tapAt(gameOrigin + game.layout.cellCenter(intervalCell));
    await tester.pump(const Duration(milliseconds: 50));
    expect(game.match.towerAt(intervalCell), isNotNull);

    await tester.tap(find.text('Iniciar onda'));
    await tester.pump();
    expect(find.text('Onda 2/5'), findsOneWidget);
    await tester.pump(const Duration(seconds: 28));
    await tester.pump();
    expect(find.text('Vidas 0'), findsOneWidget);
    expect(find.text('Derrota!'), findsOneWidget);
    expect(game.match.phase, MatchPhase.defeat);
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

    await tester.tap(find.text('Iniciar onda'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(game.match.defeatedEnemies, 1);
    expect(game.match.activeEnemies, isNotEmpty);
    expect(find.text('Vidas 10'), findsOneWidget);

    const blockedCell = (column: 3, row: 1);
    await tester.tapAt(origin + game.layout.cellCenter(blockedCell));
    await tester.pump(const Duration(milliseconds: 50));
    expect(game.match.towers, hasLength(1));
    expect(game.match.towerAt(blockedCell), isNull);
  });

  testWidgets('HUD shows victory and prevents a sixth wave', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final game = tester
        .state<GameWidgetState<TowerDefenseGame>>(
          find.byType(GameWidget<TowerDefenseGame>),
        )
        .currentGame;
    for (var row = 0; row < Board.rows; row++) {
      for (var column = 0; column < Board.columns; column++) {
        game.match.build(column, row);
      }
    }

    for (var wave = 1; wave <= 5; wave++) {
      await tester.tap(find.text('Iniciar onda'));
      await tester.pump();
      expect(find.text('Onda $wave/5'), findsOneWidget);
      await tester.pump(const Duration(seconds: 100));
      await tester.pump();
    }

    expect(find.text('Vitória!'), findsOneWidget);
    expect(find.text('Vidas 10'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    expect(game.match.startWave(), isFalse);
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
