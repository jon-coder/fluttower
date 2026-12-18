import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluttower/game/match_state.dart';
import 'package:fluttower/game/tower_defense_game.dart';

import 'support/fake_music_backend.dart';
import 'support/test_app.dart';
import 'support/test_locale.dart';

final gameFinder = find.byType(GameWidget<TowerDefenseGame>);

TowerDefenseGame currentGame(WidgetTester tester) =>
    tester.state<GameWidgetState<TowerDefenseGame>>(gameFinder).currentGame;

Future<void> openGame(WidgetTester tester) async {
  await tester.tap(find.text('Jogar'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

void expectFreshMatch(TowerDefenseGame game) {
  expect(game.match.phase, MatchPhase.preparation);
  expect(game.match.lives, 10);
  expect(game.match.balance, 100);
  expect(game.match.towers, isEmpty);
}

void main() {
  testWidgets(
    'music switches with navigation and follows explicit match pause',
    (tester) async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      useTestLocale(tester);
      final backend = FakeMusicBackend();
      await tester.pumpWidget(testApp(backend: backend));
      await tester.pump();
      expect(backend.calls, ['loop', 'play:songs/menu.mp3']);
      await openGame(tester);
      expect(backend.calls, [
        'loop',
        'play:songs/menu.mp3',
        'stop',
        'play:songs/gameplay.mp3',
      ]);
      expect(currentGame(tester).match.build(2, 1), isTrue);
      await tester.pump();
      expect(backend.calls.length, 4);
      await tester.tap(find.text('Pausar'));
      await tester.pump();
      expect(backend.isPlaying, isFalse);
      expect(backend.calls.last, 'pause');
      await tester.tap(find.text('Retomar'));
      await tester.pump();
      expect(backend.calls.last, 'resume');
      await tester.tap(find.text('Pausar'));
      await tester.pump();
      await tester.tap(find.text('Menu principal'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(
        find.widgetWithText(FilledButton, 'Menu principal').last,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(gameFinder, findsNothing);
      expect(backend.calls, [
        'loop',
        'play:songs/menu.mp3',
        'stop',
        'play:songs/gameplay.mp3',
        'pause',
        'resume',
        'pause',
        'stop',
        'play:songs/menu.mp3',
      ]);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      expect(backend.calls.sublist(backend.calls.length - 2), [
        'stop',
        'dispose',
      ]);
      expect(backend.isPlaying, isFalse);
    },
  );

  testWidgets(
    'menu resumes automatically but match waits for explicit resume',
    (tester) async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      useTestLocale(tester);
      final backend = FakeMusicBackend();
      await tester.pumpWidget(testApp(backend: backend));
      await tester.pump();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      expect(backend.isPlaying, isFalse);
      expect(backend.calls.last, 'pause');
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(backend.calls.last, 'resume');
      await openGame(tester);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      expect(backend.isPlaying, isFalse);
      expect(backend.calls.last, 'pause');
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(backend.isPlaying, isFalse);
      expect(currentGame(tester).match.isPaused, isTrue);
      await tester.tap(find.text('Retomar'));
      await tester.pump();
      expect(backend.calls.last, 'resume');
      expect(backend.currentAsset, 'songs/gameplay.mp3');
    },
  );

  testWidgets('playback failure does not block starting a match', (
    tester,
  ) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    useTestLocale(tester);
    final backend = FakeMusicBackend()..failNextPlay = true;
    await tester.pumpWidget(testApp(backend: backend));
    await tester.pump();
    expect(backend.isPlaying, isFalse);
    await openGame(tester);
    expect(gameFinder, findsOneWidget);
    expect(backend.currentAsset, 'songs/gameplay.mp3');
    expect(tester.takeException(), isNull);
  });

  for (final locale in [const Locale('pt', 'BR'), const Locale('en')]) {
    for (final size in [const Size(360, 640), const Size(640, 360)]) {
      testWidgets('localized menu at $locale and $size with 130% text', (
        tester,
      ) async {
        useTestLocale(tester, locale);
        await tester.binding.setSurfaceSize(size);
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final dispatcher = tester.binding.platformDispatcher;
        dispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(dispatcher.clearTextScaleFactorTestValue);
        await tester.pumpWidget(testApp());
        final play = find.byKey(const ValueKey('main-menu-play'));
        expect(
          find.text(locale.languageCode == 'pt' ? 'Jogar' : 'Play'),
          findsOneWidget,
        );
        expect(play.hitTestable(), findsOneWidget);
        expect(tester.getSize(play).height, greaterThanOrEqualTo(48));
        expect(
          (Offset.zero & size).contains(tester.getRect(play).bottomRight),
          isTrue,
        );
        expect(tester.takeException(), isNull);
        await tester.tap(play);
        await tester.tap(play);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        expect(gameFinder, findsOneWidget);
        expectFreshMatch(currentGame(tester));
      });
    }
  }

  testWidgets('menu survives backgrounding and supports keyboard activation', (
    tester,
  ) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    useTestLocale(tester);
    await tester.pumpWidget(testApp());
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(gameFinder, findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(gameFinder, findsOneWidget);
    expectFreshMatch(currentGame(tester));
  });

  testWidgets('initial menu has no game and play creates a fresh match', (
    tester,
  ) async {
    useTestLocale(tester);
    await tester.pumpWidget(testApp());
    expect(find.text('Fluttower'), findsOneWidget);
    expect(gameFinder, findsNothing);
    await openGame(tester);
    expect(gameFinder, findsOneWidget);
    expectFreshMatch(currentGame(tester));
  });

  testWidgets('pause menu confirmation keeps or discards match', (
    tester,
  ) async {
    useTestLocale(tester);
    await tester.pumpWidget(testApp());
    await openGame(tester);
    final previous = currentGame(tester);
    expect(previous.match.build(2, 1), isTrue);
    await tester.tap(find.text('Pausar'));
    await tester.pump();
    await tester.tap(find.text('Menu principal'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Cancelar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(currentGame(tester), same(previous));
    expect(previous.match.isPaused, isTrue);
    expect(previous.match.towers, hasLength(1));
    await tester.tap(find.text('Menu principal'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.widgetWithText(FilledButton, 'Menu principal').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(gameFinder, findsNothing);
    await openGame(tester);
    expect(currentGame(tester), isNot(same(previous)));
    expectFreshMatch(currentGame(tester));
  });

  testWidgets('result returns to menu or restarts a fresh match', (
    tester,
  ) async {
    useTestLocale(tester);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    final backend = FakeMusicBackend();
    await tester.pumpWidget(testApp(backend: backend));
    await openGame(tester);
    for (var round = 0; round < 2; round++) {
      final previous = currentGame(tester);
      for (var wave = 0; wave < 2; wave++) {
        await tester.tap(find.text('Iniciar onda'));
        await tester.pump();
        await tester.pump(const Duration(seconds: 100));
        await tester.pump();
      }
      expect(previous.match.phase, MatchPhase.defeat);
      if (round == 0) {
        await tester.tap(find.text('Jogar novamente'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        expect(currentGame(tester), isNot(same(previous)));
        expectFreshMatch(currentGame(tester));
        expect(
          backend.calls.where((call) => call == 'play:songs/gameplay.mp3'),
          hasLength(1),
        );
      } else {
        await tester.tap(find.text('Menu principal'));
        await tester.pump();
        expect(gameFinder, findsNothing);
        expect(find.text('Jogar'), findsOneWidget);
        expect(backend.currentAsset, 'songs/menu.mp3');
      }
    }
  });
}
