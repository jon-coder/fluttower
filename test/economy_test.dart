import 'package:flutter_test/flutter_test.dart';
import 'package:fluttower/game/economy.dart';
import 'package:fluttower/game/enemy.dart';
import 'package:fluttower/game/match_state.dart';
import 'package:fluttower/game/tower.dart';

void main() {
  test('spending is atomic and does not accept negative amounts', () {
    final economy = Economy();
    expect(economy.balance, 100);
    expect(economy.trySpend(101), isFalse);
    expect(economy.trySpend(-1), isFalse);
    expect(economy.balance, 100);
    expect(economy.trySpend(100), isTrue);
    expect(economy.balance, 0);
    expect(economy.trySpend(1), isFalse);
  });

  test('construction, elimination and first upgrade debit exact amounts', () {
    final match = MatchState();
    expect(match.balance, 100);
    expect(match.build(2, 1), isTrue);
    final tower = match.towers.single;
    expect(match.balance, 50);

    match.addEnemy(Enemy(hitPoints: 10)..advance(2));
    expect(match.update(0), hasLength(1));
    expect(match.balance, 60);
    expect(match.upgrade(tower), isTrue);
    expect(match.balance, 20);
    expect(tower.level, 2);
    expect(tower.damage, 15);
    expect(tower.range, 2.5);
    expect(match.upgrade(tower), isFalse);
    expect(match.balance, 20);
    expect(tower.level, 2);
    expect(tower.damage, 15);
    expect(tower.range, 2.5);
  });

  test(
    'upgraded tower applies its new damage at the edge of its new range',
    () {
      final match = MatchState()..build(2, 0);
      expect(match.upgrade(match.towers.single), isTrue);
      final enemy = Enemy()..advance(3.5);
      match.addEnemy(enemy);

      expect(match.update(0), hasLength(1));
      expect(enemy.hitPoints, 5);
      expect(match.balance, 10);
    },
  );

  test('initial budget allows two towers or a single upgraded tower', () {
    final coverage = MatchState();
    expect(coverage.build(2, 1), isTrue);
    expect(coverage.build(3, 1), isTrue);
    expect(coverage.balance, 0);
    expect(coverage.build(4, 1), isFalse);
    expect(coverage.towers, hasLength(2));

    final power = MatchState();
    expect(power.build(2, 1), isTrue);
    expect(power.upgrade(power.towers.single), isTrue);
    expect(power.balance, 10);
    expect(power.towers.single.level, 2);
    expect(power.build(3, 1), isFalse);
  });

  test(
    'invalid positions, duplicate towers and foreign upgrades preserve funds',
    () {
      final match = MatchState();
      expect(match.build(-1, 0), isFalse);
      expect(match.build(9, 0), isFalse);
      expect(match.build(2, 2), isFalse);
      expect(match.balance, 100);
      expect(match.towers, isEmpty);

      expect(match.build(2, 1), isTrue);
      expect(match.build(2, 1), isFalse);
      final foreignTower = Tower(cell: (column: 2, row: 1));
      expect(match.upgrade(foreignTower), isFalse);
      expect(match.balance, 50);
      expect(match.towers.single.level, 1);

      match.startWave();
      expect(match.build(3, 1), isFalse);
      expect(match.upgrade(match.towers.single), isFalse);
      expect(match.balance, 50);
      expect(match.towers, hasLength(1));
      expect(match.towers.single.level, 1);
    },
  );

  test('an escaped enemy does not yield coins', () {
    final match = MatchState()..addEnemy(Enemy());
    match.update(24);
    expect(match.balance, 100);
    expect(match.lives, 9);
    expect(match.defeatedEnemies, 0);
  });

  test('two towers targeting a single enemy earn only one reward', () {
    final match = MatchState()
      ..build(1, 1)
      ..build(1, 3)
      ..addEnemy(Enemy(hitPoints: 10));

    expect(match.balance, 0);
    expect(match.update(0), hasLength(1));
    expect(match.balance, 10);
    expect(match.defeatedEnemies, 1);
    match.update(100);
    expect(match.balance, 10);
  });

  test('two enemies defeated together earn exactly two rewards', () {
    final match = MatchState()
      ..build(1, 1)
      ..build(7, 9)
      ..addEnemy(Enemy(hitPoints: 10))
      ..addEnemy(Enemy(hitPoints: 10)..advance(23));

    expect(match.update(0), hasLength(2));
    expect(match.balance, 20);
    expect(match.defeatedEnemies, 2);
    match.update(100);
    expect(match.balance, 20);
  });

  test('an already registered or defeated enemy cannot be rewarded twice', () {
    final match = MatchState()..build(1, 1);
    final enemy = Enemy(hitPoints: 10);
    match.addEnemy(enemy);
    match.addEnemy(enemy);
    match.update(0);
    expect(match.balance, 60);
    expect(match.defeatedEnemies, 1);
    match.addEnemy(enemy);
    match.update(0);
    expect(match.balance, 60);
    expect(match.defeatedEnemies, 1);
  });

  test(
    'level three uses exact stats and cannot be upgraded even with funds',
    () {
      final match = MatchState()..build(2, 1);
      final tower = match.towers.single;
      expect(match.upgrade(tower), isTrue);
      expect(match.balance, 10);

      for (var i = 0; i < 11; i++) {
        final enemy = Enemy();
        match.addEnemy(enemy);
        enemy.takeDamage(enemy.hitPoints);
      }
      match.update(0);
      expect(match.balance, 120);

      expect(match.upgrade(tower), isTrue);
      expect(match.balance, 60);
      expect(tower.level, 3);
      expect(tower.damage, 25);
      expect(tower.range, 3);
      expect(tower.nextLevel, isNull);
      expect(match.upgrade(tower), isFalse);
      expect(match.balance, 60);
      expect(tower.level, 3);
    },
  );
}
