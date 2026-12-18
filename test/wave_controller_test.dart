import 'package:flutter_test/flutter_test.dart';
import 'package:fluttower/game/board.dart';
import 'package:fluttower/game/match_state.dart';
import 'package:fluttower/game/wave_controller.dart';

void main() {
  test('wave starts once and spawns its first enemy immediately', () {
    final match = MatchState();

    expect(match.phase, MatchPhase.preparation);
    expect(match.startWave(), isTrue);
    expect(match.currentWave, 1);
    expect(match.phase, MatchPhase.activeWave);
    expect(match.activeEnemies.single.hitPoints, 20);
    expect(match.pendingEnemies, 4);
    expect(match.startWave(), isFalse);
    expect(match.build(2, 1), isFalse);
    expect(match.pendingEnemies, 4);
  });

  test('a temporarily empty battlefield does not end the wave', () {
    final match = MatchState()
      ..build(1, 1)
      ..build(1, 3);
    match.startWave();
    match.update(0);
    expect(match.activeEnemies, isEmpty);
    expect(match.pendingEnemies, 4);
    expect(match.phase, MatchPhase.activeWave);

    match.update(0.5);
    expect(match.activeEnemies, isEmpty);
    expect(match.phase, MatchPhase.activeWave);
    expect(match.startWave(), isFalse);

    match.update(0.5);
    expect(match.pendingEnemies, 3);
    expect(match.defeatedEnemies, 2);
    expect(match.phase, MatchPhase.activeWave);
  });

  test('last living enemy prevents the end of a wave', () {
    final match = MatchState()..startWave();
    match.update(4);
    expect(match.pendingEnemies, 0);
    expect(match.activeEnemies, hasLength(5));
    for (final enemy in match.activeEnemies.take(4)) {
      enemy.takeDamage(enemy.hitPoints);
    }
    match.update(0);
    expect(match.activeEnemies, hasLength(1));
    expect(match.phase, MatchPhase.activeWave);

    match.update(24);
    expect(match.lives, 9);
    expect(match.phase, MatchPhase.interval);
    expect(match.build(2, 1), isTrue);
  });

  test('large and fractional frames give each spawn its own movement time', () {
    final largeFrame = MatchState()..startWave();
    final smallFrames = MatchState()..startWave();

    largeFrame.update(3.5);
    for (var i = 0; i < 35; i++) {
      smallFrames.update(0.1);
    }
    for (final match in [largeFrame, smallFrames]) {
      expect(match.pendingEnemies, 1);
      expect(match.activeEnemies, hasLength(4));
      for (var i = 0; i < 4; i++) {
        expect(
          match.activeEnemies[i].distanceTravelled,
          closeTo(3.5 - i, 0.001),
        );
      }
    }
  });

  test('five waves use the planned enemy counts and hit points', () {
    final match = MatchState();
    const counts = [5, 7, 9, 11, 13];
    const hitPoints = [20, 30, 40, 50, 60];

    for (var i = 0; i < counts.length; i++) {
      expect(match.startWave(), isTrue);
      expect(match.currentWave, i + 1);
      match.update((counts[i] - 1).toDouble());
      expect(match.activeEnemies, hasLength(counts[i]));
      expect(match.pendingEnemies, 0);
      for (final enemy in match.activeEnemies) {
        expect(enemy.hitPoints, hitPoints[i]);
        enemy.takeDamage(enemy.hitPoints);
      }
      match.update(0);
      expect(match.phase, i == 4 ? MatchPhase.victory : MatchPhase.interval);
    }

    expect(WaveController.waveCount, 5);
    expect(match.lives, 10);
    expect(match.defeatedEnemies, 45);
    expect(match.startWave(), isFalse);
  });

  test('without defenses the match ends in defeat during wave two', () {
    final match = MatchState()..startWave();
    match.update(100);
    expect(match.phase, MatchPhase.interval);
    expect(match.lives, 5);
    expect(match.startWave(), isTrue);
    match.update(100);
    expect(match.currentWave, 2);
    expect(match.phase, MatchPhase.defeat);
    expect(match.lives, 0);
    expect(match.startWave(), isFalse);
    expect(match.build(2, 1), isFalse);
    final frozenPositions = match.activeEnemies
        .map((enemy) => enemy.position)
        .toList();
    match.update(100);
    expect(match.activeEnemies.map((enemy) => enemy.position), frozenPositions);
  });

  test('surviving the last enemy of wave five results in victory', () {
    final match = MatchState();
    for (var row = 0; row < Board.rows; row++) {
      for (var column = 0; column < Board.columns; column++) {
        match.build(column, row);
      }
    }
    for (var wave = 1; wave <= 5; wave++) {
      expect(match.startWave(), isTrue);
      match.update(100);
      expect(match.phase, wave == 5 ? MatchPhase.victory : MatchPhase.interval);
    }
    expect(match.lives, 10);
    expect(match.defeatedEnemies, 45);
    expect(match.startWave(), isFalse);
  });

  test('losing the last life on the final enemy prioritizes defeat', () {
    final match = MatchState();
    const counts = [5, 7, 9, 11, 13];
    const escapes = [5, 4, 0, 0, 1];

    for (var wave = 0; wave < counts.length; wave++) {
      expect(match.startWave(), isTrue);
      match.update((counts[wave] - 1).toDouble());

      final enemies = match.activeEnemies;
      for (var i = 0; i < enemies.length; i++) {
        if (i < escapes[wave]) {
          enemies[i].advance(enemies[i].timeToBase);
        } else {
          enemies[i].takeDamage(enemies[i].hitPoints);
        }
      }
      match.update(0);
      expect(match.pendingEnemies, 0);
      expect(match.activeEnemies, isEmpty);
      expect(match.phase, wave == 4 ? MatchPhase.defeat : MatchPhase.interval);
    }
    expect(match.currentWave, 5);
    expect(match.lives, 0);
    expect(match.startWave(), isFalse);
  });
}
