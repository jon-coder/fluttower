import 'package:flutter_test/flutter_test.dart';
import 'package:fluttower/game/enemy.dart';
import 'package:fluttower/game/match_state.dart';

void main() {
  test('a large step and small steps follow the same curve', () {
    final largeStep = Enemy()..advance(7);
    final smallSteps = Enemy();
    for (var i = 0; i < 70; i++) {
      smallSteps.advance(0.1);
    }

    for (final enemy in [largeStep, smallSteps]) {
      expect(enemy.position.x, closeTo(6, 0.001));
      expect(enemy.position.y, closeTo(3, 0.001));
      expect(enemy.distanceTravelled, closeTo(7, 0.001));
    }
  });

  test('enemy reaches the base after traversing all four curves', () {
    final enemy = Enemy();
    const checkpoints = [
      (6.0, 2.0, 6.0),
      (6.0, 6.0, 4.0),
      (2.0, 6.0, 4.0),
      (2.0, 10.0, 4.0),
      (8.0, 10.0, 6.0),
    ];
    for (final (x, y, dt) in checkpoints) {
      enemy.advance(dt);
      expect(enemy.position.x, closeTo(x, 0.001));
      expect(enemy.position.y, closeTo(y, 0.001));
    }
    expect(enemy.hasReachedBase, isTrue);
    enemy.advance(100);
    expect(enemy.position.x, 8);
    expect(enemy.position.y, 10);
  });

  test('an escaped enemy removes one life exactly once', () {
    final match = MatchState()..addEnemy(Enemy());
    match.update(7);
    expect(match.lives, 10);
    expect(match.activeEnemies, hasLength(1));

    match.update(17);
    expect(match.lives, 9);
    expect(match.activeEnemies, isEmpty);

    match.update(1);
    expect(match.lives, 9);
  });

  test('small steps also remove the enemy at 24 seconds', () {
    final match = MatchState()..addEnemy(Enemy());
    for (var i = 0; i < 239; i++) {
      match.update(0.1);
    }
    expect(match.lives, 10);
    match.update(0.1);
    expect(match.lives, 9);
    expect(match.activeEnemies, isEmpty);
    match.update(0.1);
    expect(match.lives, 9);
  });

  test('multiple enemies reaching the base together each cost one life', () {
    final match = MatchState()
      ..addEnemy(Enemy())
      ..addEnemy(Enemy());
    match.update(24);
    expect(match.lives, 8);
    expect(match.activeEnemies, isEmpty);
    match.update(24);
    expect(match.lives, 8);
  });
}
