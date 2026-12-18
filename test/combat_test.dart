import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:fluttower/game/combat.dart';
import 'package:fluttower/game/enemy.dart';
import 'package:fluttower/game/match_state.dart';
import 'package:fluttower/game/tower.dart';

void main() {
  test('only free buildable cells accept towers', () {
    final match = MatchState();

    expect(match.build(2, 1), isTrue);
    expect(match.build(2, 1), isFalse);
    expect(match.build(2, 2), isFalse);
    expect(match.build(-1, 0), isFalse);
    expect(match.build(9, 0), isFalse);
    expect(match.towers, hasLength(1));
    expect(match.towerAt((column: 2, row: 1)), isNotNull);
  });

  test('target at the edge of range is included, 2.01 cells is excluded', () {
    final tower = Tower(cell: (column: 2, row: 0));
    final edge = Enemy()..advance(2);
    final outside = Enemy()..advance(2 + math.sqrt(2.01 * 2.01 - 4));

    expect(Combat.selectTarget(tower, [outside]), isNull);
    expect(Combat.selectTarget(tower, [edge, outside]), same(edge));
  });

  test('a ready tower fires immediately and recharges in one second', () {
    final tower = Tower(cell: (column: 2, row: 0));
    final enemy = Enemy()..advance(2);

    expect(Combat.update(0, [tower], [enemy]), hasLength(1));
    expect(enemy.hitPoints, 10);
    expect(Combat.update(0.99, [tower], [enemy]), isEmpty);
    expect(enemy.hitPoints, 10);
    expect(Combat.update(0.01, [tower], [enemy]), hasLength(1));
    expect(enemy.isAlive, isFalse);
  });

  test('targets most advanced living enemy, breaking ties by entry order', () {
    final tower = Tower(cell: (column: 2, row: 1));
    final first = Enemy()..advance(2);
    final tied = Enemy()..advance(2);
    final earlier = Enemy()..advance(1);
    final dead = Enemy(hitPoints: 10)
      ..advance(3)
      ..takeDamage(10);

    expect(
      Combat.selectTarget(tower, [earlier, first, tied, dead]),
      same(first),
    );
    first.takeDamage(20);
    expect(
      Combat.selectTarget(tower, [earlier, first, tied, dead]),
      same(tied),
    );
  });

  test('two towers cannot eliminate the same enemy twice', () {
    final match = MatchState();
    match.build(1, 1);
    match.build(1, 3);
    match.addEnemy(Enemy(hitPoints: 10));

    expect(match.update(0), hasLength(1));
    expect(match.defeatedEnemies, 1);
    expect(match.activeEnemies, isEmpty);
    expect(match.lives, 10);
    expect(match.update(1), isEmpty);
    expect(match.defeatedEnemies, 1);
  });

  test('tower at (2,1) kills the demonstration enemy in two shots', () {
    final match = MatchState();
    expect(match.build(2, 1), isTrue);
    expect(match.startDemonstration(), isTrue);
    expect(match.startDemonstration(), isFalse);
    expect(match.build(3, 1), isFalse);

    final firstShots = match.update(0.3);
    expect(firstShots, hasLength(1));
    expect(match.activeEnemies.single.hitPoints, 10);
    final lastShots = match.update(1);
    expect(lastShots, hasLength(1));
    expect(match.defeatedEnemies, 1);
    expect(match.lives, 10);
    expect(match.activeEnemies, isEmpty);
  });

  test('isolated tower at (8,0) never fires or prevents the escape', () {
    final match = MatchState();
    expect(match.build(8, 0), isTrue);
    match.startDemonstration();

    expect(match.update(24), isEmpty);
    expect(match.defeatedEnemies, 0);
    expect(match.activeEnemies, isEmpty);
    expect(match.lives, 9);
  });

  test('an enemy tangent to the range is hit at any frame cadence', () {
    final singleFrame = MatchState()..build(2, 0);
    final irregularFrames = MatchState()..build(2, 0);
    singleFrame.startDemonstration();
    irregularFrames.startDemonstration();

    expect(singleFrame.update(2.1), hasLength(1));
    var shots = 0;
    for (var i = 0; i < 124; i++) {
      shots += irregularFrames.update(0.017).length;
    }
    expect(shots, 1);
    expect(irregularFrames.activeEnemies.single.hitPoints, 10);
  });

  test('a long frame still allows a tower to attack along the route', () {
    final match = MatchState();
    match.build(2, 1);
    match.startDemonstration();

    expect(match.update(24), hasLength(2));
    expect(match.defeatedEnemies, 1);
    expect(match.lives, 10);
  });
}
