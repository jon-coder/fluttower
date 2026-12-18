import 'board.dart';
import 'enemy.dart';

class Tower {
  Tower({required this.cell});

  final Cell cell;
  final int damage = 10;
  final double range = 2;
  final double reloadTime = 1;

  double _cooldownRemaining = 0;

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
