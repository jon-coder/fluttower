import 'board.dart';
import 'enemy.dart';

typedef TowerLevel = ({int damage, double range, int cost});

class Tower {
  Tower({required this.cell});

  static const List<TowerLevel> _levels = [
    (damage: 10, range: 2, cost: 50),
    (damage: 15, range: 2.5, cost: 40),
    (damage: 25, range: 3, cost: 60),
  ];

  static int get buildCost => _levels.first.cost;

  final Cell cell;
  final double reloadTime = 1;
  int _level = 1;
  double _cooldownRemaining = 0;

  int get level => _level;
  int get damage => _levels[_level - 1].damage;
  double get range => _levels[_level - 1].range;
  TowerLevel? get nextLevel =>
      _level == _levels.length ? null : _levels[_level];

  bool upgrade() {
    if (nextLevel == null) return false;
    _level++;
    return true;
  }

  bool get isReady => _cooldownRemaining == 0;
  double get cooldownRemaining => _cooldownRemaining;

  void advanceCooldown(double dt) {
    final remaining = _cooldownRemaining - dt;
    _cooldownRemaining = remaining <= 1e-9 ? 0 : remaining;
  }

  void attack(Enemy enemy) {
    enemy.takeDamage(damage);
    _cooldownRemaining = reloadTime;
  }
}
