import 'dart:math' as math;

import 'board.dart';

class Enemy {
  static final List<math.Point<double>> _route = [
    for (final cell in Board.waypoints)
      math.Point(cell.column.toDouble(), cell.row.toDouble()),
  ];

  static final double _routeLength = _measureRoute();
  static const double _arrivalTolerance = 1e-9;
  static const double speed = 1;

  double _distanceTravelled = 0;

  double get distanceTravelled => _distanceTravelled;
  bool get hasReachedBase => _distanceTravelled == _routeLength;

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
