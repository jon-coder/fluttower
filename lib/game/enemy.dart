import 'dart:math' as math;

import 'board.dart';

class Enemy {
  Enemy({int hitPoints = 20})
    : maxHitPoints = hitPoints,
      _hitPoints = hitPoints {
    if (hitPoints <= 0) {
      throw ArgumentError.value(hitPoints, 'hitPoints', 'Must be positive');
    }
  }

  static final List<math.Point<double>> _route = [
    for (final cell in Board.waypoints)
      math.Point(cell.column.toDouble(), cell.row.toDouble()),
  ];

  static final double _routeLength = _measureRoute();
  static const double _arrivalTolerance = 1e-9;
  static const double speed = 1;

  final int maxHitPoints;
  int _hitPoints;
  double _distanceTravelled = 0;

  int get hitPoints => _hitPoints;
  bool get isAlive => _hitPoints > 0;

  void takeDamage(int amount) {
    if (amount < 0) {
      throw ArgumentError.value(amount, 'amount', 'Must be non-negative');
    }
    _hitPoints = math.max(0, _hitPoints - amount);
  }

  double get distanceTravelled => _distanceTravelled;
  bool get hasReachedBase => _distanceTravelled == _routeLength;
  double get timeToBase => (_routeLength - _distanceTravelled) / speed;

  double timeUntilRange(Cell cell, double range) {
    var distanceAlongRoute = 0.0;
    for (var i = 1; i < _route.length; i++) {
      final start = _route[i - 1];
      final end = _route[i];
      final length = start.distanceTo(end);
      final dx = cell.column - start.x;
      final dy = cell.row - start.y;

      // Project the tower onto the segment and solve its intersection
      // with the tower's circular range, including tangencies.
      final projection =
          (dx * (end.x - start.x) + dy * (end.y - start.y)) / length;
      final perpendicularSquared = dx * dx + dy * dy - projection * projection;
      final intersectionSquared = range * range - perpendicularSquared;
      if (intersectionSquared >= 0) {
        final halfWidth = math.sqrt(intersectionSquared);
        final entry = math.max(0.0, projection - halfWidth);
        final exit = math.min(length, projection + halfWidth);
        final entryDistance = distanceAlongRoute + entry;
        if (entry <= exit &&
            entryDistance > _distanceTravelled + _arrivalTolerance) {
          return (entryDistance - _distanceTravelled) / speed;
        }
      }
      distanceAlongRoute += length;
    }
    return double.infinity;
  }

  math.Point<double> get position {
    var remaining = _distanceTravelled;
    for (var i = 1; i < _route.length; i++) {
      final start = _route[i - 1];
      final end = _route[i];
      final length = start.distanceTo(end);
      if (remaining <= length) {
        final fraction = remaining / length;
        return math.Point(
          start.x + (end.x - start.x) * fraction,
          start.y + (end.y - start.y) * fraction,
        );
      }
      remaining -= length;
    }
    return _route.last;
  }

  void advance(double dt) {
    if (!dt.isFinite || dt < 0) {
      throw ArgumentError.value(dt, 'dt', 'Must be finite and non-negative');
    }

    final nextDistance = _distanceTravelled + dt * speed;
    // Repeated fractional steps can leave a tiny floating-point gap at the base.
    _distanceTravelled = nextDistance >= _routeLength - _arrivalTolerance
        ? _routeLength
        : nextDistance;
  }

  static double _measureRoute() {
    var length = 0.0;
    for (var i = 1; i < _route.length; i++) {
      length += _route[i - 1].distanceTo(_route[i]);
    }
    return length;
  }
}
