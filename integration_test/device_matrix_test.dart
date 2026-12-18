import 'dart:io';

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluttower/game/match_state.dart';
import 'package:fluttower/game/tower_defense_game.dart';
import 'package:fluttower/l10n/app_localizations.dart';
import 'package:fluttower/main.dart';
import 'package:integration_test/integration_test.dart';

import '../test/support/start_game.dart';
import '../test/support/test_locale.dart';
import '../test/support/winning_strategy.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;
  final results = <Map<String, Object?>>[];
  final finder = find.byType(GameWidget<TowerDefenseGame>);
  TowerDefenseGame game(WidgetTester tester) =>
      tester.state<GameWidgetState<TowerDefenseGame>>(finder).currentGame;

  Future<void> orient(WidgetTester tester, bool landscape) async {
    await SystemChrome.setPreferredOrientations([
      landscape
          ? DeviceOrientation.landscapeLeft
          : DeviceOrientation.portraitUp,
    ]);
    for (var attempt = 0; attempt < 30; attempt++) {
      await tester.pump(const Duration(milliseconds: 150));
      final size = tester.view.physicalSize;
      if ((size.width > size.height) == landscape) return;
    }
    fail('Device did not rotate to ${landscape ? 'landscape' : 'portrait'}');
  }

  for (final locale in [const Locale('pt', 'BR'), const Locale('en')]) {
    for (final landscape in [false, true]) {
      testWidgets(
        'physical matrix ${locale.toLanguageTag()} ${landscape ? 'landscape' : 'portrait'}',
        (tester) async {
          useTestLocale(tester, locale);
          tester.binding.platformDispatcher.textScaleFactorTestValue = 1.3;
          addTearDown(
            tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
          );
          addTearDown(() => SystemChrome.setPreferredOrientations([]));
          await tester.pumpWidget(const MyApp());
          await startGame(tester);
          await orient(tester, landscape);
          await tester.pump(const Duration(milliseconds: 300));
          final strings = AppLocalizations.of(tester.element(finder))!;
          final initial = game(tester);
          if (initial.match.isPaused) initial.match.resume();
          await tester.pump();
          final board = tester.getRect(finder);
          expect(find.text(strings.buildInstruction(50)), findsOneWidget);

          Future<void> click(String label) async {
            final control = find.text(label);
            expect(control.hitTestable(), findsOneWidget);
            expect(
              tester.getRect(control).overlaps(tester.getRect(finder)),
              isFalse,
            );
            await tester.tap(control);
            await tester.pump();
          }

          Future<void> buildCell(int column, int row) async {
            await tester.tapAt(
              tester.getTopLeft(finder) +
                  game(tester).layout.cellCenter((column: column, row: row)),
            );
            await tester.pump();
          }

          const cell = (column: 8, row: 0);
          await buildCell(cell.column, cell.row);
          expect(initial.match.balance, 50);
          await click(strings.upgrade(40));
          expect(initial.selectedTower?.level, 2);
          expect(initial.match.balance, 10);
          expect(find.text(strings.towerStats(15, 2.5)), findsOneWidget);
          expect(tester.getRect(finder), board);
          await orient(tester, !landscape);
          expect(game(tester), same(initial));
          expect(initial.selectedTower?.cell, cell);
          expect(initial.layout.cellAt(initial.layout.cellCenter(cell)), cell);
          await orient(tester, landscape);
          if (initial.match.isPaused) await click(strings.resume);
          expect(game(tester), same(initial));
          await click(strings.startWave);
          await tester.pump(const Duration(milliseconds: 350));
          await click(strings.pause);
          final position = initial.match.activeEnemies.first.position;
          final remaining = initial.match.timeUntilNextSpawn;
          final actualBackground =
              const bool.fromEnvironment('DEVICE_BACKGROUND') &&
              locale.languageCode == 'pt' &&
              !landscape;
          if (actualBackground) {
            // The host sends Home, waits ten seconds, then returns to the app.
            debugPrint('FLUTTOWER_MATRIX_BACKGROUND_READY');
            await Future<void>.delayed(const Duration(seconds: 14));
            expect(binding.lifecycleState, AppLifecycleState.resumed);
          } else {
            await tester.pump(const Duration(seconds: 10));
            binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
            binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
            binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
            binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
            binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
            binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
          }
          await tester.pump();
          expect(initial.match.isPaused, isTrue);
          expect(initial.match.activeEnemies.first.position, position);
          expect(initial.match.timeUntilNextSpawn, remaining);
          await click(strings.resume);
          initial.match.update(100);
          await tester.pump();
          expect(initial.match.phase, MatchPhase.interval);
          await click(strings.startWave);
          initial.match.update(100);
          await tester.pump();
          expect(initial.match.phase, MatchPhase.defeat);
          expect(initial.match.currentWave, 2);
          expect(initial.match.lives, 0);
          expect(find.text(strings.defeat), findsOneWidget);
          await click(strings.playAgain);
          await tester.pump(const Duration(milliseconds: 150));
          final restarted = game(tester);
          expect(restarted, isNot(same(initial)));
          expect(restarted.match.balance, 100);
          expect(restarted.match.lives, 10);
          expect(restarted.match.towers, isEmpty);
          expect(restarted.effects.active, isEmpty);
          for (var wave = 0; wave < 5; wave++) {
            for (final cell in winningBuildsByWave[wave]) {
              await buildCell(cell.column, cell.row);
              expect(restarted.match.towerAt(cell), isNotNull);
            }
            await click(strings.startWave);
            restarted.match.update(100);
            await tester.pump();
          }
          expect(restarted.match.phase, MatchPhase.victory);
          expect(restarted.match.currentWave, 5);
          expect(restarted.match.lives, 10);
          expect(restarted.match.defeatedEnemies, 45);
          expect(restarted.match.balance, 300);
          expect(find.text(strings.victory), findsOneWidget);
          await click(strings.playAgain);
          await tester.pump(const Duration(milliseconds: 150));
          expect(game(tester).match.balance, 100);
          expect(game(tester).match.lives, 10);
          expect(game(tester).match.towers, isEmpty);
          expect(game(tester).effects.active, isEmpty);
          results.add({
            'locale': locale.toLanguageTag(),
            'orientation': landscape ? 'landscape' : 'portrait',
            'logical_width':
                tester.view.physicalSize.width / tester.view.devicePixelRatio,
            'logical_height':
                tester.view.physicalSize.height / tester.view.devicePixelRatio,
            'text_scale': 1.3,
            'background': actualBackground
                ? 'physical Home and resume'
                : 'simulated lifecycle',
            'status': 'passed',
          });
          binding.reportData = {
            'device_os': Platform.operatingSystemVersion,
            'matrix': results,
          };
        },
      );
    }
  }
}
