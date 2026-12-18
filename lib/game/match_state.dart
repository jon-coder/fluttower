import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'enemy.dart';

class MatchState extends ChangeNotifier {
  int _lives = 10;
  final List<Enemy> _activeEnemies = [];

  int get lives => _lives;
  List<Enemy> get activeEnemies => List.unmodifiable(_activeEnemies);

  void addEnemy(Enemy enemy) {
    _activeEnemies.add(enemy);
    notifyListeners();
  }

  void update(double dt) {
    for (final enemy in _activeEnemies) {
      enemy.advance(dt);
    }

    final previousCount = _activeEnemies.length;
    _activeEnemies.removeWhere((enemy) => enemy.hasReachedBase);
    final escaped = previousCount - _activeEnemies.length;
    if (escaped == 0) return;

    _lives = math.max(0, _lives - escaped);
    notifyListeners();
  }
}
