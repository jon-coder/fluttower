import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'board.dart';
import 'combat.dart';
import 'enemy.dart';
import 'tower.dart';

class MatchState extends ChangeNotifier {
  final Board board = Board();
  final List<Enemy> _activeEnemies = [];
  final Map<Cell, Tower> _towers = {};
  int _lives = 10;
  int _defeatedEnemies = 0;
  bool _isPreparing = true;

  int get lives => _lives;
  int get defeatedEnemies => _defeatedEnemies;
  bool get isPreparing => _isPreparing;
  List<Enemy> get activeEnemies => List.unmodifiable(_activeEnemies);
  List<Tower> get towers => List.unmodifiable(_towers.values);

  Tower? towerAt(Cell cell) => _towers[cell];

  bool build(int column, int row) {
    final cell = (column: column, row: row);
    if (!isPreparing || !board.canBuild(cell) || _towers.containsKey(cell)) {
      return false;
    }
    _towers[cell] = Tower(cell: cell);
    notifyListeners();
    return true;
  }

  bool startDemonstration() {
    if (!isPreparing) return false;
    addEnemy(Enemy());
    return true;
  }

  void addEnemy(Enemy enemy) {
    _isPreparing = false;
    _activeEnemies.add(enemy);
    notifyListeners();
  }

  List<Shot> update(double dt) {
    if (!dt.isFinite || dt < 0) {
      throw ArgumentError.value(dt, 'dt', 'Must be finite and non-negative');
    }
    if (_activeEnemies.isEmpty) return [];

    final previousCount = _activeEnemies.length;
    final shots = <Shot>[];

    // Ready towers can fire at the current positions before time advances.
    _step(0, shots);
    var remaining = dt;
    while (remaining > 0 && _activeEnemies.isNotEmpty) {
      // Advance exactly to the next shot opportunity or arrival.
      // Frame length cannot skip a range boundary or delay cooldown expiry.
      var step = math.min(
        remaining,
        Combat.timeUntilNextShot(_towers.values, _activeEnemies),
      );
      for (final enemy in _activeEnemies) {
        step = math.min(step, enemy.timeToBase);
      }
      _step(step, shots);
      remaining -= step;
    }

    if (_activeEnemies.length != previousCount) notifyListeners();
    return shots;
  }

  void _step(double dt, List<Shot> shots) {
    for (final enemy in _activeEnemies) {
      if (enemy.isAlive) enemy.advance(dt);
    }

    final previousCount = _activeEnemies.length;
    _activeEnemies.removeWhere(
      (enemy) => enemy.isAlive && enemy.hasReachedBase,
    );
    _lives = math.max(0, _lives - (previousCount - _activeEnemies.length));

    shots.addAll(Combat.update(dt, _towers.values, _activeEnemies));

    final beforeDefeats = _activeEnemies.length;
    _activeEnemies.removeWhere((enemy) => !enemy.isAlive);
    _defeatedEnemies += beforeDefeats - _activeEnemies.length;
  }
}
