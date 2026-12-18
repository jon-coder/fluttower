import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluttower/game/match_state.dart';
import 'package:fluttower/game/tower_defense_game.dart';
import 'package:fluttower/main.dart';

import 'support/start_game.dart';
import 'support/winning_strategy.dart';
import 'support/test_locale.dart';

TowerDefenseGame currentGame(WidgetTester tester) => tester
    .state<GameWidgetState<TowerDefenseGame>>(
      find.byType(GameWidget<TowerDefenseGame>),
    )
    .currentGame;

Future<void> finishWave(WidgetTester tester) async {
  await tester.tap(find.text('Iniciar onda'));
  await tester.pump();
  await tester.pump(const Duration(seconds: 100));
  await tester.pump();
}

Future<void> expectCleanRestart(
  WidgetTester tester,
  TowerDefenseGame previousGame,
) async {
  await tester.tap(find.text('Jogar novamente'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));

  final game = currentGame(tester);
  final match = game.match;
  expect(game, isNot(same(previousGame)));
  expect(match.phase, MatchPhase.preparation);
  expect(match.lives, 10);
  expect(match.balance, 100);
  expect(match.towers, isEmpty);
  expect(match.activeEnemies, isEmpty);
  expect(match.pendingEnemies, 0);
  expect(match.currentWave, 0);
  expect(match.defeatedEnemies, 0);
  expect(match.timeUntilNextSpawn, double.infinity);
  expect(match.isPaused, isFalse);
  expect(game.selectedCell, isNull);
  expect(game.effects.active, isEmpty);
  expect(game.effects.basePulse.value, 0);
  expect(find.text('Vidas 10'), findsOneWidget);
  expect(find.text('Moedas 100'), findsOneWidget);
  expect(find.text('Jogar novamente'), findsNothing);

  await tester.pump(const Duration(seconds: 10));
  expect(match.activeEnemies, isEmpty);
  expect(match.startWave(), isTrue);
  expect(match.activeEnemies, hasLength(1));
  expect(match.pendingEnemies, 4);
  await tester.pump(const Duration(milliseconds: 500));
  expect(match.activeEnemies, hasLength(1));
  await tester.pump(const Duration(milliseconds: 500));
  expect(match.activeEnemies, hasLength(2));
}

void main() {
  for (final size in [const Size(390, 844), const Size(844, 390)]) {
    testWidgets('lose without towers and restart at $size', (tester) async {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      useTestLocale(tester);
      await tester.pumpWidget(const MyApp());
      await startGame(tester);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final game = currentGame(tester);

      await finishWave(tester);
      expect(game.match.lives, 5);
      expect(game.match.phase, MatchPhase.interval);
      await finishWave(tester);
      expect(game.match.currentWave, 2);
      expect(game.match.phase, MatchPhase.defeat);
      expect(find.text('Derrota!'), findsOneWidget);

      await expectCleanRestart(tester, game);
    });
  }

  testWidgets('win all five waves with affordable purchases and restart', (
    tester,
  ) async {
    useTestLocale(tester);
    await tester.pumpWidget(const MyApp());
    await startGame(tester);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final game = currentGame(tester);
    final gameWidget = find.byType(GameWidget<TowerDefenseGame>);

    // Initial towers (5,3), (3,7); no purchase in wave 2. Build (1,1)
    // before wave 3, (4,3) before wave 4, and (4,1) before wave 5.
    // All purchases use only the initial budget and elimination rewards.
    for (var wave = 1; wave <= 5; wave++) {
      for (final cell in winningBuildsByWave[wave - 1]) {
        await tester.tapAt(
          tester.getTopLeft(gameWidget) + game.layout.cellCenter(cell),
        );
        await tester.pump(const Duration(milliseconds: 50));
        expect(game.match.towerAt(cell), isNotNull);
      }
      await finishWave(tester);
      expect(
        game.match.phase,
        wave == 5 ? MatchPhase.victory : MatchPhase.interval,
      );
    }

    expect(game.match.lives, 10);
    expect(game.match.balance, 300);
    expect(game.match.defeatedEnemies, 45);
    expect(find.text('Vitória!'), findsOneWidget);
    await expectCleanRestart(tester, game);
  });

  test('ten seconds paused preserve movement, cooldown and spawn timer', () {
    final match = MatchState()..build(1, 1);
    expect(match.startWave(), isTrue);
    match.update(0.25);
    final enemy = match.activeEnemies.single;
    final position = enemy.position;
    final hitPoints = enemy.hitPoints;
    final tower = match.towers.single;
    final cooldown = tower.cooldownRemaining;
    final timeUntilSpawn = match.timeUntilNextSpawn;
    final pending = match.pendingEnemies;

    expect(match.pause(), isTrue);
    expect(match.update(10), isEmpty);
    expect(enemy.position, position);
    expect(enemy.hitPoints, hitPoints);
    expect(tower.cooldownRemaining, cooldown);
    expect(match.timeUntilNextSpawn, timeUntilSpawn);
    expect(match.pendingEnemies, pending);
    expect(match.balance, 50);
    expect(match.lives, 10);
    expect(match.build(2, 1), isFalse);
    expect(match.upgrade(tower), isFalse);

    expect(match.resume(), isTrue);
    expect(match.update(0.75), hasLength(1));
    expect(match.defeatedEnemies, 1);
    expect(match.balance, 60);
    expect(match.pendingEnemies, 3);
  });
}
