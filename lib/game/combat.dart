import 'dart:math' as math;

import 'enemy.dart';
import 'tower.dart';

typedef Shot = ({Tower tower, math.Point<double> target});

class Combat {
  static Enemy? selectTarget(Tower tower, Iterable<Enemy> enemies) {
    Enemy? target;
    for (final enemy in enemies) {
      if (!enemy.isAlive || enemy.hasReachedBase) continue;

      final position = enemy.position;
      final dx = position.x - tower.cell.column;
      final dy = position.y - tower.cell.row;
      if (dx * dx + dy * dy > tower.range * tower.range + 1e-9) continue;

      // Keep the first enemy at equal progress to respect entry order.
      if (target == null ||
          enemy.distanceTravelled > target.distanceTravelled) {
        target = enemy;
      }
    }
    return target;
  }

  // Called after ready towers have already fired at the current positions.
  static double timeUntilNextShot(
    Iterable<Tower> towers,
    Iterable<Enemy> enemies,
  ) {
    var next = double.infinity;
    for (final tower in towers) {
      if (!tower.isReady) {
        next = math.min(next, tower.cooldownRemaining);
        continue;
      }
      for (final enemy in enemies) {
        if (!enemy.isAlive || enemy.hasReachedBase) continue;
        next = math.min(next, enemy.timeUntilRange(tower.cell, tower.range));
      }
    }
    return next;
  }

  static List<Shot> update(
    double dt,
    Iterable<Tower> towers,
    Iterable<Enemy> enemies,
  ) {
    final shots = <Shot>[];
    for (final tower in towers) {
      tower.advanceCooldown(dt);
      if (!tower.isReady) continue;

      final target = selectTarget(tower, enemies);
      if (target == null) continue;

      shots.add((tower: tower, target: target.position));
      tower.attack(target);
    }
    return shots;
  }
}
