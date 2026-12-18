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
