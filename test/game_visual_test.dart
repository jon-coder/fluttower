import 'dart:io';
import 'dart:ui' as ui;

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluttower/game/tower_defense_game.dart';
import 'package:fluttower/game/match_state.dart';
import 'package:fluttower/main.dart';

void main() {
  const destination = String.fromEnvironment('CAPTURE_DIR');
  for (final size in [const Size(390, 844), const Size(844, 390)]) {
    testWidgets('Game visual reference at $size', (tester) async {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      if (destination.isNotEmpty) {
        Directory(destination).createSync(recursive: true);
        final sdk = File(Platform.resolvedExecutable)
            .parent
            .parent
            .parent
            .parent;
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
        final render =
            boundary.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        final name = '${size.width.toInt()}x${size.height.toInt()}-$state.png';
        await tester.runAsync(() async {
          final image = await render.toImage(pixelRatio: 1);
          final bytes = (await image.toByteData(
            format: ui.ImageByteFormat.png,
          ))!;
          File('$destination/$name')
              .writeAsBytesSync(bytes.buffer.asUint8List());
          image.dispose();
        });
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
}
