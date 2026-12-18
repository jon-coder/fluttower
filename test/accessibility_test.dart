import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluttower/design/game_theme.dart';
import 'package:fluttower/game/board.dart';
import 'package:fluttower/game/enemy.dart';
import 'package:fluttower/game/match_event.dart';
import 'package:fluttower/game/rendering/combat_effects.dart';
import 'package:fluttower/game/tower.dart';
import 'package:fluttower/game/tower_defense_game.dart';
import 'package:fluttower/main.dart';

import 'support/start_game.dart';
import 'support/test_locale.dart';

void main() {
  test('normal text and controls meet 4.5:1 contrast', () {
    final pulsingBackground = Color.alphaBlend(
      GameColors.danger.withValues(alpha: .32),
      GameColors.background,
    );
    final markerBackground = Color.alphaBlend(
      GameColors.background.withValues(alpha: .88),
      GameColors.sand,
    );
    final rewardBackground = Color.alphaBlend(
      GameColors.background.withValues(alpha: .9),
      GameColors.sand,
    );
    final pairs = <String, (Color, Color)>{
      'counter and background': (GameColors.text, GameColors.background),
      'counter during escape': (GameColors.text, pulsingBackground),
      'title and panel': (GameColors.text, GameColors.panel),
      'instruction and background': (GameColors.muted, GameColors.background),
      'instruction and panel': (GameColors.muted, GameColors.panel),
      'warning and panel': (GameColors.economy, GameColors.panel),
      'primary button': (GameColors.background, GameColors.selection),
      'pressed primary button': (GameColors.background, GameColors.stoneLight),
      'secondary button': (GameColors.text, GameColors.border),
      'disabled button': (GameColors.disabledText, GameColors.disabled),
      'board marker': (GameColors.text, markerBackground),
      'coin reward': (GameColors.economy, rewardBackground),
    };
    for (final entry in pairs.entries) {
      final (a, b) = entry.value;
      final bright = math.max(a.computeLuminance(), b.computeLuminance());
      final dark = math.min(a.computeLuminance(), b.computeLuminance());
      expect(
        (bright + .05) / (dark + .05),
        greaterThanOrEqualTo(4.5),
        reason: entry.key,
      );
    }
  });

  testWidgets('screen-reader board labels and actions are localized', (
    tester,
  ) async {
    useTestLocale(tester);
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(const MyApp());
    await startGame(tester);
    await tester.pump(const Duration(milliseconds: 100));
    final finder = find.byType(GameWidget<TowerDefenseGame>);
    final game = tester
        .state<GameWidgetState<TowerDefenseGame>>(finder)
        .currentGame;
    final owner = tester.binding.renderViews.single.owner!.semanticsOwner!;

    SemanticsNode findNode(String label) {
      SemanticsNode? found;
      void visit(SemanticsNode node) {
        if (node.getSemanticsData().label == label) {
          found = node;
          return;
        }
        node.visitChildren((child) {
          visit(child);
          return found == null;
        });
      }

      visit(owner.rootSemanticsNode!);
      expect(found, isNotNull, reason: label);
      return found!;
    }

    final build = findNode(
      'Construir torre na coluna 2, linha 2, por 50 moedas',
    );
    owner.performAction(build.id, ui.SemanticsAction.tap);
    await tester.pump();
    expect(game.match.towerAt((column: 1, row: 1)), isNotNull);
    expect(game.match.balance, 50);
    final select = findNode('Selecionar torre de nível 1 na coluna 2, linha 2');
    expect(select.id, build.id);
    final road = findNode(
      'Estrada na coluna 1, linha 3. Construção bloqueada.',
    );
    owner.performAction(road.id, ui.SemanticsAction.tap);
    await tester.pump();
    expect(find.text('A estrada bloqueia a construção.'), findsOneWidget);
    expect(game.match.balance, 50);
    final dispatcher = tester.binding.platformDispatcher;
    dispatcher.localesTestValue = [const Locale('en')];
    dispatcher.localeTestValue = const Locale('en');
    await tester.pump();
    final english = findNode('Select level 1 tower at column 2, row 2');
    owner.performAction(english.id, ui.SemanticsAction.tap);
    await tester.pump();
    expect(game.selectedTower?.cell, (column: 1, row: 1));
    expect(find.bySemanticsLabel('Upgrade (40)'), findsOneWidget);
    expect(find.bySemanticsLabel('Start wave'), findsOneWidget);
    expect(find.bySemanticsLabel('Pause'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('system reduced motion keeps the escape signal static', (
    tester,
  ) async {
    useTestLocale(tester);
    final dispatcher = tester.binding.platformDispatcher;
    dispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
    addTearDown(dispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(const MyApp());
    await startGame(tester);
    await tester.pump(const Duration(milliseconds: 100));
    final game = tester
        .state<GameWidgetState<TowerDefenseGame>>(
          find.byType(GameWidget<TowerDefenseGame>),
        )
        .currentGame;
    expect(game.effects.reduceMotion, isTrue);
    final enemy = Enemy();
    enemy.advance(enemy.timeToBase - .05);
    game.match.addEnemy(enemy);
    game.update(.05);
    await tester.pump();
    expect(game.match.lives, 9);
    expect(game.effects.basePulse.value, 1);
    await tester.pump(const Duration(milliseconds: 120));
    expect(game.effects.basePulse.value, 1);
    dispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: false,
    );
    await tester.pump();
    expect(game.effects.reduceMotion, isFalse);
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(seconds: 1));
    expect(game.effects.basePulse.value, 0);
  });

  testWidgets(
    'reduced combat effects render static damage, reward and escape cues',
    (tester) async {
      final effects = CombatEffects()..reduceMotion = true;
      addTearDown(effects.dispose);
      final tower = Tower(cell: (column: 1, row: 1));
      const target = math.Point(1.0, 2.0);
      effects.advance(0, [
        ShotEvent(0, (tower: tower, target: target)),
        const EliminationEvent(0, target, 10),
        const EscapeEvent(0),
      ]);
      Future<Uint8List> frame() async {
        final bytes = await tester.runAsync(() async {
          final recorder = ui.PictureRecorder();
          final canvas = Canvas(recorder);
          effects.render(canvas, BoardLayout(const Size(180, 240)));
          final picture = recorder.endRecording();
          final image = await picture.toImage(180, 240);
          final data = (await image.toByteData())!.buffer.asUint8List();
          image.dispose();
          picture.dispose();
          return data;
        });
        return bytes!;
      }

      final before = await frame();
      expect(before.any((byte) => byte != 0), isTrue);
      effects.advance(.1, []);
      expect(listEquals(before, await frame()), isTrue);
      effects.reduceMotion = false;
      expect(listEquals(before, await frame()), isFalse);
    },
  );
}
