import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'board.dart';
import 'combat.dart';
import 'economy.dart';
import 'enemy.dart';
import 'tower.dart';
import 'wave_controller.dart';

enum MatchPhase { preparation, activeWave, interval, victory, defeat }

class MatchState extends ChangeNotifier {
  final Board board = Board();
  final Economy _economy = Economy();
  final List<Enemy> _activeEnemies = [];
  final Map<Cell, Tower> _towers = {};
  late final WaveController _waves = WaveController(
    _beginWave,
    _activeEnemies.add,
  );

  int _lives = 10;
  int _defeatedEnemies = 0;
  MatchPhase _phase = MatchPhase.preparation;
  bool _isPaused = false;

  int get lives => _lives;
  int get balance => _economy.balance;
  int get defeatedEnemies => _defeatedEnemies;
  MatchPhase get phase => _phase;
  int get currentWave => _waves.currentWave;
  int get totalWaves => WaveController.waveCount;
  int get pendingEnemies => _waves.pendingEnemies;
  double get timeUntilNextSpawn => _waves.timeUntilNextSpawn;
  bool get isPaused => _isPaused;
  bool get canStartWave =>
      !isPaused &&
      (_phase == MatchPhase.preparation || _phase == MatchPhase.interval);
  bool get isFinished =>
      _phase == MatchPhase.victory || _phase == MatchPhase.defeat;
  List<Enemy> get activeEnemies => List.unmodifiable(_activeEnemies);
  List<Tower> get towers => List.unmodifiable(_towers.values);

  Tower? towerAt(Cell cell) => _towers[cell];

  bool pause() {
    if (isFinished || isPaused) return false;
    _isPaused = true;
    notifyListeners();
    return true;
  }

  bool resume() {
    if (!isPaused) return false;
    _isPaused = false;
    notifyListeners();
    return true;
  }

  bool build(int column, int row) {
    final cell = (column: column, row: row);
    if (!canStartWave || !board.canBuild(cell) || _towers.containsKey(cell)) {
      return false;
    }
    if (!_economy.trySpend(Tower.buildCost)) return false;

    _towers[cell] = Tower(cell: cell);
    notifyListeners();
    return true;
  }

  bool upgrade(Tower tower) {
    if (!canStartWave || !identical(_towers[tower.cell], tower)) return false;
    final next = tower.nextLevel;
    if (next == null || !_economy.trySpend(next.cost)) return false;

    tower.upgrade();
    notifyListeners();
    return true;
  }

  bool startWave() {
    if (!_waves.startWave()) return false;
    notifyListeners();
    return true;
  }

  bool _beginWave() {
    if (!canStartWave) return false;
    _phase = MatchPhase.activeWave;
    return true;
  }

  void addEnemy(Enemy enemy) {
    if (isFinished ||
        isPaused ||
        !enemy.isAlive ||
        enemy.hasReachedBase ||
        _activeEnemies.contains(enemy)) {
      return;
    }
    _phase = MatchPhase.activeWave;
    _activeEnemies.add(enemy);
    notifyListeners();
  }

  List<Shot> update(double dt) {
    if (!dt.isFinite || dt < 0) {
      throw ArgumentError.value(dt, 'dt', 'Must be finite and non-negative');
    }
    if (isPaused || _phase != MatchPhase.activeWave) return [];

    final previousPhase = _phase;
    final previousCount = _activeEnemies.length;
    final previousPending = pendingEnemies;
    final previousLives = _lives;
    final previousDefeated = _defeatedEnemies;
    final shots = <Shot>[];

    // Resolve attacks at the current positions before advancing the clock.
    _step(0, shots);
    var remaining = dt;
    while (remaining > 0 && _phase == MatchPhase.activeWave) {
      // Advance exactly to the next shot, arrival or scheduled spawn.
      var step = math.min(
        remaining,
        Combat.timeUntilNextShot(_towers.values, _activeEnemies),
      );
      step = math.min(step, _waves.timeUntilNextSpawn);
      for (final enemy in _activeEnemies) {
        step = math.min(step, enemy.timeToBase);
      }
      _step(step, shots);
      remaining -= step;
    }

    if (_phase != previousPhase ||
        _activeEnemies.length != previousCount ||
        pendingEnemies != previousPending ||
        _lives != previousLives ||
        _defeatedEnemies != previousDefeated) {
      notifyListeners();
    }
    return shots;
  }

  void _step(double dt, List<Shot> shots) {
    _removeDefeated();
    for (final enemy in _activeEnemies) {
      enemy.advance(dt);
    }

    final previousCount = _activeEnemies.length;
    _activeEnemies.removeWhere((enemy) => enemy.hasReachedBase);
    _lives = math.max(0, _lives - (previousCount - _activeEnemies.length));

    // Defeat takes precedence, even on the last enemy of the last wave.
    if (_lives == 0) {
      _phase = MatchPhase.defeat;
      _waves.cancel();
      return;
    }

    _waves.update(dt);
    shots.addAll(Combat.update(dt, _towers.values, _activeEnemies));
    _removeDefeated();

    if (pendingEnemies == 0 && _activeEnemies.isEmpty) {
      _phase = currentWave == totalWaves
          ? MatchPhase.victory
          : MatchPhase.interval;
    }
  }

  void _removeDefeated() {
    final previousCount = _activeEnemies.length;
    _activeEnemies.removeWhere((enemy) => !enemy.isAlive);
    final count = previousCount - _activeEnemies.length;
    _defeatedEnemies += count;
    _economy.creditEliminations(count);
  }
}
