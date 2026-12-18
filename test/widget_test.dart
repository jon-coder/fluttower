import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluttower/game/board.dart';
import 'package:fluttower/game/enemy.dart';
import 'package:fluttower/game/match_state.dart';
import 'package:fluttower/game/tower.dart';
import 'package:fluttower/game/tower_defense_game.dart';
import 'package:fluttower/main.dart';

import 'support/start_game.dart';
import 'support/winning_strategy.dart';
import 'support/test_locale.dart';

void main() {
  testWidgets('App mounts a single game widget', (tester) async {
    useTestLocale(tester);
    await tester.pumpWidget(const MyApp());
    await startGame(tester);
    expect(find.byType(GameWidget<TowerDefenseGame>), findsOneWidget);
  });

  testWidgets('HUD tracks waves, interval and defeat', (tester) async {
    useTestLocale(tester);
    await tester.pumpWidget(const MyApp());
    await startGame(tester);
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
    expect(find.text('Progresso da onda: 1/5'), findsOneWidget);
    expect(
      tester
          .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
          .value,
      closeTo(.2, 1e-9),
    );
    expect(find.text('Iniciar onda'), findsNothing);

    await tester.pump(const Duration(seconds: 4));
    expect(find.text('Vidas 5'), findsOneWidget);
    expect(game.match.phase, MatchPhase.interval);
    expect(find.text('Intervalo'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Iniciar onda'),
          )
          .onPressed,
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
    useTestLocale(tester);
    await tester.pumpWidget(const MyApp());
    await startGame(tester);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final gameWidget = find.byType(GameWidget<TowerDefenseGame>);
    final game = tester
        .state<GameWidgetState<TowerDefenseGame>>(gameWidget)
        .currentGame;
    const cell = (column: 2, row: 1);
    await tester.tapAt(
      tester.getTopLeft(gameWidget) + game.layout.cellCenter(cell),
    );
    await tester.pump(const Duration(milliseconds: 50));

    expect(game.match.towers, hasLength(1));
    expect(game.selectedTower?.cell, cell);
    await tester.tapAt(
      tester.getTopLeft(gameWidget) + game.layout.cellCenter(cell),
    );
    await tester.pump(const Duration(milliseconds: 50));
    expect(game.match.towers, hasLength(1));

    await tester.tap(find.text('Iniciar onda'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(game.match.defeatedEnemies, 1);
    expect(game.match.activeEnemies, isNotEmpty);
    expect(find.text('Vidas 10'), findsOneWidget);

    const blockedCell = (column: 3, row: 1);
    await tester.tapAt(
      tester.getTopLeft(gameWidget) + game.layout.cellCenter(blockedCell),
    );
    await tester.pump(const Duration(milliseconds: 50));
    expect(game.match.towers, hasLength(1));
    expect(game.match.towerAt(blockedCell), isNull);
  });

  testWidgets('HUD shows victory and prevents a sixth wave', (tester) async {
    useTestLocale(tester);
    await tester.pumpWidget(const MyApp());
    await startGame(tester);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final game = tester
        .state<GameWidgetState<TowerDefenseGame>>(
          find.byType(GameWidget<TowerDefenseGame>),
        )
        .currentGame;
    for (var wave = 1; wave <= 5; wave++) {
      for (final cell in winningBuildsByWave[wave - 1]) {
        expect(game.match.build(cell.column, cell.row), isTrue);
      }
      await tester.pump();
      await tester.tap(find.text('Iniciar onda'));
      await tester.pump();
      expect(find.text('Onda $wave/5'), findsOneWidget);
      await tester.pump(const Duration(seconds: 100));
      await tester.pump();
    }

    expect(find.text('Vitória!'), findsOneWidget);
    expect(find.text('Vidas 10'), findsOneWidget);
    expect(find.text('Iniciar onda'), findsNothing);
    expect(game.match.startWave(), isFalse);
  });

  for (final size in [const Size(390, 844), const Size(844, 390)]) {
    testWidgets('pause button freezes game until explicit resume at $size', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      useTestLocale(tester);
      await tester.pumpWidget(const MyApp());
      await startGame(tester);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final gameWidget = find.byType(GameWidget<TowerDefenseGame>);
      final game = tester
          .state<GameWidgetState<TowerDefenseGame>>(gameWidget)
          .currentGame;
      const cell = (column: 1, row: 1);
      await tester.tapAt(
        tester.getTopLeft(gameWidget) + game.layout.cellCenter(cell),
      );
      await tester.pump(const Duration(milliseconds: 50));
      final startButton = find.widgetWithText(FilledButton, 'Iniciar onda');
      final startButtonSize = tester.getSize(startButton);
      expect(
        tester.getSize(find.widgetWithText(OutlinedButton, 'Pausar')),
        startButtonSize,
      );
      await tester.tap(startButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      final enemy = game.match.activeEnemies.single;
      final tower = game.match.towers.single;
      await tester.tap(find.text('Pausar'));
      await tester.pump();
      expect(
        tester.getSize(find.widgetWithText(FilledButton, 'Retomar')),
        startButtonSize,
      );
      final position = enemy.position;
      final cooldown = tower.cooldownRemaining;
      final spawnTime = game.match.timeUntilNextSpawn;

      expect(find.text('Partida pausada'), findsOneWidget);
      expect(find.text('Retomar'), findsOneWidget);
      expect(game.match.isPaused, isTrue);
      await tester.pump(const Duration(seconds: 10));
      expect(enemy.position, position);
      expect(tower.cooldownRemaining, cooldown);
      expect(game.match.timeUntilNextSpawn, spawnTime);
      expect(game.match.activeEnemies, hasLength(1));

      await tester.tap(find.text('Retomar'));
      await tester.pump();
      expect(game.match.isPaused, isFalse);
      expect(find.text('Partida pausada'), findsNothing);
      await tester.pump(const Duration(milliseconds: 500));
      expect(enemy.distanceTravelled, greaterThan(position.x));
    });
  }

  testWidgets(
    'app backgrounding requires explicit resume after foregrounding',
    (tester) async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      useTestLocale(tester);
      await tester.pumpWidget(const MyApp());
      await startGame(tester);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final game = tester
          .state<GameWidgetState<TowerDefenseGame>>(
            find.byType(GameWidget<TowerDefenseGame>),
          )
          .currentGame;
      await tester.tap(find.text('Iniciar onda'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      final progress = game.match.activeEnemies.single.distanceTravelled;
      final spawnTime = game.match.timeUntilNextSpawn;
      await tester.pump(const Duration(seconds: 10));

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(game.match.isPaused, isTrue);
      expect(find.text('Retomar'), findsOneWidget);
      expect(game.match.activeEnemies.single.distanceTravelled, progress);
      expect(game.match.timeUntilNextSpawn, spawnTime);

      await tester.tap(find.text('Retomar'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(game.match.isPaused, isFalse);
      expect(
        game.match.activeEnemies.first.distanceTravelled,
        greaterThan(progress),
      );
    },
  );

  for (final size in [const Size(390, 844), const Size(844, 390)]) {
    testWidgets('HUD shows balance, tower stats and upgrades at $size', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      useTestLocale(tester);
      await tester.pumpWidget(const MyApp());
      await startGame(tester);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final gameWidget = find.byType(GameWidget<TowerDefenseGame>);
      final game = tester
          .state<GameWidgetState<TowerDefenseGame>>(gameWidget)
          .currentGame;

      expect(find.text('Moedas 100'), findsOneWidget);
      expect(
        find.text(
          'Toque na grama para construir por ${Tower.buildCost} moedas.',
        ),
        findsOneWidget,
      );
      const cell = (column: 2, row: 1);
      await tester.tapAt(
        tester.getTopLeft(gameWidget) + game.layout.cellCenter(cell),
      );
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('Moedas 50'), findsOneWidget);
      expect(find.text('Torre · Nível 1'), findsOneWidget);
      expect(find.text('Dano 10 · Raio 2'), findsOneWidget);
      expect(find.text('Próximo: dano 15 · raio 2,5'), findsOneWidget);

      await tester.tap(find.text('Melhorar (40)'));
      await tester.pump();
      expect(find.text('Moedas 10'), findsOneWidget);
      expect(find.text('Torre · Nível 2'), findsOneWidget);
      expect(find.text('Dano 15 · Raio 2,5'), findsOneWidget);
      expect(find.text('Próximo: dano 25 · raio 3'), findsOneWidget);
      expect(find.text('Saldo insuficiente'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Melhorar (60)'),
            )
            .onPressed,
        isNull,
      );

      const otherCell = (column: 3, row: 1);
      await tester.tapAt(
        tester.getTopLeft(gameWidget) + game.layout.cellCenter(otherCell),
      );
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('Saldo insuficiente para construir.'), findsOneWidget);
      expect(game.match.towers, hasLength(1));
      expect(game.match.balance, 10);

      await tester.tapAt(
        tester.getTopLeft(gameWidget) + game.layout.cellCenter(cell),
      );
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('Torre · Nível 2'), findsOneWidget);

      for (var i = 0; i < 5; i++) {
        final enemy = Enemy();
        game.match.addEnemy(enemy);
        enemy.takeDamage(enemy.hitPoints);
      }
      game.match.update(0);
      await tester.pump();
      expect(find.text('Moedas 60'), findsOneWidget);
      await tester.tap(find.text('Melhorar (60)'));
      await tester.pump();
      expect(find.text('Moedas 0'), findsOneWidget);
      expect(find.text('Torre · Nível 3'), findsOneWidget);
      expect(find.text('Dano 25 · Raio 3'), findsOneWidget);
      expect(find.text('Nível máximo'), findsOneWidget);
      expect(find.text('Melhorar (60)'), findsNothing);
    });
  }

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
