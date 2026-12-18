import 'dart:io';
import 'dart:ui' as ui;

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluttower/game/tower_defense_game.dart';
import 'package:fluttower/game/match_state.dart';
import 'package:fluttower/game/match_event.dart';

import 'support/winning_strategy.dart';

import 'package:fluttower/main.dart';

void main() {
  const destination = String.fromEnvironment('CAPTURE_DIR');
  for (final size in [const Size(390, 844), const Size(844, 390)]) {
    testWidgets('Game visual reference at $size', (tester) async {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      if (destination.isNotEmpty) {
        Directory(destination).createSync(recursive: true);
        await _loadCaptureFonts();
      }
      final boundary = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(key: boundary, child: const MyApp()),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final gameWidget = find.byType(GameWidget<TowerDefenseGame>);
      final game = tester
          .state<GameWidgetState<TowerDefenseGame>>(gameWidget)
          .currentGame;
      Future<void> capture(String state) async {
        if (destination.isEmpty) return;
        final name = '${size.width.toInt()}x${size.height.toInt()}-$state.png';
        await _captureFrame(tester, boundary, '$destination/$name');
      }

      await capture('preparation');
      const cell = (column: 5, row: 3);
      final point =
          tester.getTopLeft(gameWidget) + game.layout.cellCenter(cell);
      await tester.tapAt(point);
      await tester.pump();
      expect(game.selectedTower?.cell, cell);
      await capture('selected');
      await tester.tap(find.text('Iniciar onda'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 5500));
      expect(game.match.activeEnemies, hasLength(4));
      expect(game.match.balance, 60);
      expect(game.match.defeatedEnemies, 1);
      expect(
        game.match.activeEnemies.first.distanceTravelled,
        closeTo(4.5, 0.001),
      );
      await capture('combat');
      await tester.tap(find.text('Pausar'));
      await tester.pump();
      expect(game.match.isPaused, isTrue);
      await capture('pause');
      await tester.tap(find.text('Retomar'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 100));
      for (var wave = 2; wave <= 5 && !game.match.isFinished; wave++) {
        await tester.tap(find.text('Iniciar onda'));
        await tester.pump();
        await tester.pump(const Duration(seconds: 100));
        await tester.pump();
      }
      expect(game.match.phase, MatchPhase.defeat);
      await capture('result');
    });
  }

  const recording = String.fromEnvironment('RECORD_DIR');
  for (final recordWave in [true, false]) {
    testWidgets(
      recordWave
          ? 'fifth wave shows shots, rewards and escapes'
          : 'three tower levels at landscape scale',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(844, 390));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        if (recording.isNotEmpty) {
          Directory('$recording/frames').createSync(recursive: true);
          await _loadCaptureFonts();
        }
        final boundary = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(key: boundary, child: const MyApp()),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        final game = tester
            .state<GameWidgetState<TowerDefenseGame>>(
              find.byType(GameWidget<TowerDefenseGame>),
            )
            .currentGame;
        for (var wave = 0; wave < 4; wave++) {
          for (final cell in winningBuildsByWave[wave]) {
            expect(game.match.build(cell.column, cell.row), isTrue);
          }
          await tester.pump();
          await tester.tap(find.text('Iniciar onda'));
          await tester.pump();
          await tester.pump(const Duration(seconds: 100));
          await tester.pump();
          expect(game.match.phase, MatchPhase.interval);
        }
        expect(game.match.lives, 10);
        if (!recordWave) {
          expect(game.match.build(3, 3), isTrue);
          final second = game.match.towerAt((column: 4, row: 3))!;
          final third = game.match.towerAt((column: 5, row: 3))!;
          expect(game.match.upgrade(second), isTrue);
          expect(game.match.upgrade(third), isTrue);
          expect(game.match.upgrade(third), isTrue);
          await tester.pump();
          await tester.pump(const Duration(seconds: 1));
          if (recording.isNotEmpty) {
            await _captureFrame(tester, boundary, '$recording/levels.png');
          }
          return;
        }
        final startingKills = game.match.defeatedEnemies;
        await tester.tap(find.text('Iniciar onda'));
        await tester.pump();
        final seen = <String>{};
        var frame = 0;
        while (!game.match.isFinished && frame < 500) {
          await tester.pump(const Duration(milliseconds: 80));
          final filename =
              '$recording/frames/${frame.toString().padLeft(4, '0')}.png';
          if (recording.isNotEmpty) {
            await _captureFrame(tester, boundary, filename);
          }
          for (final effect in game.effects.active) {
            final name = switch (effect.event) {
              ShotEvent() => 'shot',
              EliminationEvent() => 'reward',
              EscapeEvent() => 'escape',
            };
            if (seen.add(name) && recording.isNotEmpty) {
              File(filename).copySync('$recording/$name.png');
            }
          }
          frame++;
        }
        expect(game.match.phase, MatchPhase.victory);
        expect(game.match.lives, 3);
        expect(game.match.defeatedEnemies - startingKills, 6);
        expect(seen, {'shot', 'reward', 'escape'});
      },
    );
  }
}

Future<void> _loadCaptureFonts() async {
  final sdk = File(Platform.resolvedExecutable).parent.parent.parent.parent;
  final path = '${sdk.path}/artifacts/material_fonts';
  final loader = FontLoader('Roboto')
    ..addFont(
      Future.value(
        ByteData.sublistView(
          File('$path/Roboto-Regular.ttf').readAsBytesSync(),
        ),
      ),
    );
  await loader.load();
  final icons = FontLoader('MaterialIcons')
    ..addFont(
      Future.value(
        ByteData.sublistView(
          File('$path/MaterialIcons-Regular.otf').readAsBytesSync(),
        ),
      ),
    );
  await icons.load();
}

Future<void> _captureFrame(
  WidgetTester tester,
  GlobalKey boundary,
  String filename,
) async {
  final render =
      boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final image = await render.toImage(pixelRatio: 1);
    final bytes = (await image.toByteData(format: ui.ImageByteFormat.png))!;
    File(filename).writeAsBytesSync(bytes.buffer.asUint8List());
    image.dispose();
  });
}
