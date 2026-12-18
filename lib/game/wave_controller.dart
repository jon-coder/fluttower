import 'enemy.dart';

class WaveController {
  WaveController(this._beginWave, this._spawnEnemy);

  static const _waves = [
    (count: 5, hitPoints: 20),
    (count: 7, hitPoints: 30),
    (count: 9, hitPoints: 40),
    (count: 11, hitPoints: 50),
    (count: 13, hitPoints: 60),
  ];
  static int get waveCount => _waves.length;
  static const double _spawnInterval = 1;
  static const double _timeTolerance = 1e-9;

  final bool Function() _beginWave;
  final void Function(Enemy) _spawnEnemy;
  int _currentWave = 0;
  int _pendingEnemies = 0;
  double _timeUntilNextSpawn = 0;

  int get currentWave => _currentWave;
  int get currentWaveSize =>
      _currentWave == 0 ? 0 : _waves[_currentWave - 1].count;
  int get pendingEnemies => _pendingEnemies;
  double get timeUntilNextSpawn =>
      _pendingEnemies == 0 ? double.infinity : _timeUntilNextSpawn;

  bool startWave() {
    if (_currentWave == waveCount || !_beginWave()) return false;

    _currentWave++;
    _pendingEnemies = _waves[_currentWave - 1].count;
    _timeUntilNextSpawn = 0;
    update(0);
    return true;
  }

  void update(double dt) {
    if (_pendingEnemies == 0) return;

    _timeUntilNextSpawn -= dt;
    while (_pendingEnemies > 0 && _timeUntilNextSpawn <= _timeTolerance) {
      _pendingEnemies--;
      _timeUntilNextSpawn += _spawnInterval;
      _spawnEnemy(Enemy(hitPoints: _waves[_currentWave - 1].hitPoints));
    }
  }

  void cancel() {
    _pendingEnemies = 0;
    _timeUntilNextSpawn = 0;
  }
}
