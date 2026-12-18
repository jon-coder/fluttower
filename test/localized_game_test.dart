import 'dart:io';

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluttower/game/board.dart';
import 'package:fluttower/game/match_state.dart';
import 'package:fluttower/game/tower_defense_game.dart';
import 'package:fluttower/main.dart';

import 'package:fluttower/ui/game_hud.dart';

import 'support/start_game.dart';
import 'support/test_locale.dart';
import 'support/visual_capture.dart';
import 'support/winning_strategy.dart';

final _gameWidget = find.byType(GameWidget<TowerDefenseGame>);
TowerDefenseGame _game(WidgetTester tester) =>
    tester.state<GameWidgetState<TowerDefenseGame>>(_gameWidget).currentGame;

void main() {
  const captureDir = String.fromEnvironment('UI_CAPTURE_DIR');
  for (final locale in [const Locale('pt', 'BR'), const Locale('en')]) {
    for (final size in [const Size(360, 640), const Size(640, 360)]) {
      testWidgets('complete localized flow in $locale at $size and 130% text', (
        tester,
      ) async {
        useTestLocale(tester, locale);
        await tester.binding.setSurfaceSize(size);
        addTearDown(() => tester.binding.setSurfaceSize(null));
        tester.binding.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(
          tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
        );
        await loadCaptureFonts();
        final boundary = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(key: boundary, child: const MyApp()),
        );
        await startGame(tester);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        final pt = locale.languageCode == 'pt';
        final entrance = pt ? 'ENTRADA' : 'ENTRANCE';
        final start = pt ? 'Iniciar onda' : 'Start wave';
        final pause = pt ? 'Pausar' : 'Pause';
        final resume = pt ? 'Retomar' : 'Resume';
        final playAgain = pt ? 'Jogar novamente' : 'Play again';
        final mainMenu = pt ? 'Menu principal' : 'Main menu';
        final price = pt
            ? 'Toque na grama para construir por 50 moedas.'
            : 'Tap the grass to build for 50 coins.';
        final levelTwo = pt ? 'Dano 15 · Raio 2,5' : 'Damage 15 · Range 2.5';
        final next = pt
            ? 'Próximo: dano 25 · raio 3'
            : 'Next: damage 25 · range 3';
        final screen = Offset.zero & size;
        final boardRect = tester.getRect(_gameWidget);
        final game = _game(tester);
        expect(game.entranceLabel, entrance);
        expect(game.baseLabel, 'BASE');
        expect(find.text(price), findsOneWidget);

        Future<void> capture(String state) async {
          expect(tester.takeException(), isNull);
          final reference =
              'goldens/game/${locale.toLanguageTag()}-${size.width.toInt()}x${size.height.toInt()}-$state.png';
          await expectLater(find.byKey(boundary), matchesGoldenFile(reference));
          if (captureDir.isEmpty) return;
          Directory(captureDir).createSync(recursive: true);
          final filename =
              '$captureDir/${locale.toLanguageTag()}-${size.width.toInt()}x${size.height.toInt()}-$state.png';
          await captureFrame(tester, boundary, filename);
        }

        void expectAction(String label) {
          final button = find.ancestor(
            of: find.text(label),
            matching: find.byWidgetPredicate(
              (widget) => widget is ButtonStyleButton,
            ),
          );
          expect(button.hitTestable(), findsOneWidget);
          final rect = tester.getRect(button);
          expect(rect.height, greaterThanOrEqualTo(48));
          expect(screen.contains(rect.topLeft), isTrue);
          expect(screen.contains(rect.bottomRight), isTrue);
          expect(rect.overlaps(boardRect), isFalse);
        }

        void expectDetail(String label) {
          final detail = find.text(label);
          expect(detail, findsOneWidget);
          final rect = tester.getRect(detail);
          final panel = tester.getRect(find.byType(GameActions));
          expect(panel.contains(rect.topLeft), isTrue);
          expect(panel.contains(rect.bottomRight), isTrue);
          expect(rect.overlaps(boardRect), isFalse);
        }

        Future<void> tapCell(Cell cell) async {
          await tester.tapAt(
            tester.getTopLeft(_gameWidget) +
                _game(tester).layout.cellCenter(cell),
          );
          await tester.pump(const Duration(milliseconds: 50));
        }

        Future<void> click(String label) async {
          expectAction(label);
          await tester.tap(find.text(label));
          await tester.pump();
        }

        expectAction(start);
        expectAction(pause);
        expectDetail(price);
        await capture('preparation');
        // A corner outside the range of the road gives a deterministic defeat.
        const cell = (column: 8, row: 0);
        await tapCell(cell);
        expect(game.selectedTower?.cell, cell);
        expect(game.match.balance, 50);
        await click(pt ? 'Melhorar (40)' : 'Upgrade (40)');
        expect(game.match.balance, 10);
        expect(game.selectedTower?.level, 2);
        expectDetail(levelTwo);
        expectDetail(next);
        expect(
          find.text(pt ? 'Saldo insuficiente' : 'Not enough coins'),
          findsOneWidget,
        );
        expect(tester.getRect(_gameWidget), boardRect);
        await tester.pump(const Duration(milliseconds: 400));
        await capture('selected');
        await tapCell(Board.waypoints[1]);
        expect(
          find.text(
            pt
                ? 'A estrada bloqueia a construção.'
                : 'The road blocks construction.',
          ),
          findsOneWidget,
        );
        expect(game.match.towers, hasLength(1));
        await tapCell(cell);
        await click(start);
        await tester.pump(const Duration(milliseconds: 700));
        expect(find.byType(LinearProgressIndicator), findsOneWidget);
        expect(find.text(start), findsNothing);
        expect(find.text(price), findsNothing);
        expect(tester.getRect(_gameWidget), boardRect);
        await capture('combat');
        await click(pause);
        expect(game.match.isPaused, isTrue);
        expectAction(resume);
        expect(tester.getRect(_gameWidget), boardRect);
        expectAction(mainMenu);
        await capture('pause');
        await click(resume);
        await tester.pump(const Duration(seconds: 100));
        await tester.pump();
        expect(game.match.phase, MatchPhase.interval);
        await click(start);
        await tester.pump(const Duration(seconds: 100));
        await tester.pump();
        expect(game.match.phase, MatchPhase.defeat);
        expect(find.text(pt ? 'Derrota!' : 'Defeat!'), findsOneWidget);
        expectDetail(pt ? 'Onda 2/5 · 0 vidas' : 'Wave 2/5 · 0 lives');
        expect(tester.getRect(_gameWidget), boardRect);
        expectAction(playAgain);
        expectAction(mainMenu);
        await capture('defeat');
        await click(playAgain);
        await tester.pump(const Duration(milliseconds: 100));
        final restarted = _game(tester);
        expect(restarted, isNot(same(game)));
        expect(restarted.match.balance, 100);
        for (var wave = 0; wave < 5; wave++) {
          for (final cell in winningBuildsByWave[wave]) {
            await tapCell(cell);
            expect(restarted.match.towerAt(cell), isNotNull);
          }
          await click(start);
          await tester.pump(const Duration(seconds: 100));
          await tester.pump();
        }
        expect(restarted.match.phase, MatchPhase.victory);
        expect(find.text(pt ? 'Vitória!' : 'Victory!'), findsOneWidget);
        expectDetail(pt ? 'Onda 5/5 · 10 vidas' : 'Wave 5/5 · 10 lives');
        expectAction(playAgain);
        expect(tester.getRect(_gameWidget), boardRect);
        expectAction(mainMenu);
        await capture('victory');
        expect(
          tester.getRect(find.byType(GameActions)).overlaps(boardRect),
          isFalse,
        );
        await click(mainMenu);
        expect(_gameWidget, findsNothing);
        expect(find.text(pt ? 'Jogar' : 'Play'), findsOneWidget);
      });
    }
  }

  testWidgets(
    'locale variants and orientation preserve selected tower and paused match',
    (tester) async {
      useTestLocale(tester, const Locale('pt', 'PT'));
      await tester.binding.setSurfaceSize(const Size(360, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await loadCaptureFonts();
      await tester.pumpWidget(const MyApp());
      await startGame(tester);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final game = _game(tester);
      final boardRect = tester.getRect(_gameWidget);
      const cell = (column: 5, row: 3);
      await tester.tapAt(
        tester.getTopLeft(_gameWidget) + game.layout.cellCenter(cell),
      );
      await tester.pump();
      await tester.tap(find.text('Melhorar (40)'));
      await tester.pump();
      expect(find.text('Dano 15 · Raio 2,5'), findsOneWidget);
      expect(game.entranceLabel, 'ENTRADA');
      final tower = game.selectedTower;

      final dispatcher = tester.binding.platformDispatcher;
      dispatcher.localesTestValue = [const Locale('fr', 'FR')];
      dispatcher.localeTestValue = const Locale('fr', 'FR');
      await tester.pump();
      expect(_game(tester), same(game));
      expect(find.text('Damage 15 · Range 2.5'), findsOneWidget);
      expect(game.entranceLabel, 'ENTRANCE');
      expect(game.baseLabel, 'BASE');
      expect(game.selectedTower, same(tower));
      expect(tester.getRect(_gameWidget), boardRect);

      await tester.tap(find.text('Start wave'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      await tester.tap(find.text('Pause'));
      await tester.pump();
      final balance = game.match.balance;
      final position = game.match.activeEnemies.first.position;
      dispatcher.localesTestValue = [const Locale('pt', 'BR')];
      dispatcher.localeTestValue = const Locale('pt', 'BR');
      await tester.pump();
      await tester.binding.setSurfaceSize(const Size(640, 360));
      await tester.pump();
      expect(_game(tester), same(game));
      expect(game.match.isPaused, isTrue);
      expect(game.match.currentWave, 1);
      expect(game.match.balance, balance);
      expect(game.match.activeEnemies.first.position, position);
      expect(game.selectedTower, same(tower));
      expect(game.layout.cellAt(game.layout.cellCenter(cell)), cell);
      expect(game.entranceLabel, 'ENTRADA');
      expect(game.baseLabel, 'BASE');
      expect(find.text('Retomar'), findsOneWidget);
      await tester.tap(find.text('Retomar'));
      await tester.pump();
      expect(game.match.isPaused, isFalse);
    },
  );

  testWidgets('landscape controls and board respect safe insets', (
    tester,
  ) async {
    useTestLocale(tester);
    await tester.binding.setSurfaceSize(const Size(640, 360));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(
      left: 28,
      top: 12,
      right: 28,
      bottom: 12,
    );
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPadding);
    tester.binding.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(
      tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
    );
    await loadCaptureFonts();
    await tester.pumpWidget(const MyApp());
    await startGame(tester);
    await tester.pump();
    final safe = const Rect.fromLTRB(28, 12, 612, 348);
    for (final finder in [
      _gameWidget,
      find.byType(GameHud),
      find.byType(GameActions),
    ]) {
      final rect = tester.getRect(finder);
      expect(rect.left, greaterThanOrEqualTo(safe.left));
      expect(rect.top, greaterThanOrEqualTo(safe.top));
      expect(rect.right, lessThanOrEqualTo(safe.right));
      expect(rect.bottom, lessThanOrEqualTo(safe.bottom));
    }
    expect(find.text('Iniciar onda').hitTestable(), findsOneWidget);
    expect(find.text('Pausar').hitTestable(), findsOneWidget);
  });
}
