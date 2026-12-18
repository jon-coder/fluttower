import 'dart:math' as math;
import 'dart:ui';

import '../../design/game_theme.dart';
import '../board.dart';
import '../enemy.dart';
import '../tower.dart';

/// Playable art reference for the forest fortress, in board-cell units.
class ReferenceArt {
  const ReferenceArt(this.layout);

  final BoardLayout layout;

  void terrain(Canvas canvas, Board board, {required bool showPlots}) {
    final size = layout.cellSize;
    canvas.drawRect(layout.bounds, Paint()..color = GameColors.moss);
    for (var row = 0; row < Board.rows; row++) {
      for (var column = 0; column < Board.columns; column++) {
        final cell = (column: column, row: row);
        final rect = layout.cellRect(cell);
        if (board.roadCells.contains(cell)) {
          canvas.drawRect(rect, Paint()..color = GameColors.sandEdge);
          continue;
        }
        final seed = (column * 17 + row * 31) % 7;
        if (seed < 3) {
          canvas.drawRect(rect, Paint()..color = GameColors.mossLight);
        }
        final tuft =
            rect.topLeft + Offset(size * (.20 + seed * .07), size * .27);
        final grass = Paint()
          ..color = GameColors.grassDetail
          ..strokeWidth = size * .025
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(tuft, tuft.translate(-size * .05, -size * .10), grass);
        canvas.drawLine(tuft, tuft.translate(size * .06, -size * .07), grass);
        if (showPlots) {
          final plot = rect.deflate(size * .12);
          _corners(canvas, plot, size * .12, GameColors.mossDark, size * .027);
        }
      }
    }

    final route = Path();
    final start = layout.cellCenter(Board.waypoints.first);
    final end = layout.cellCenter(Board.waypoints.last);
    route.moveTo(layout.bounds.left, start.dy);
    for (final waypoint in Board.waypoints) {
      final center = layout.cellCenter(waypoint);
      route.lineTo(center.dx, center.dy);
    }
    route.lineTo(layout.bounds.right, end.dy);
    canvas.save();
    canvas.clipRect(layout.bounds);
    canvas.drawPath(
      route,
      Paint()
        ..color = GameColors.sand
        ..style = PaintingStyle.stroke
        ..strokeWidth = size * .87
        ..strokeJoin = StrokeJoin.round,
    );
    _piece(canvas, start, () => _entrance(canvas));
    _piece(canvas, end, () => _gate(canvas));
    canvas.restore();
  }

  void range(Canvas canvas, Tower tower) {
    final center = layout.cellCenter(tower.cell);
    final radius = tower.range * layout.cellSize;
    canvas.drawCircle(
      center,
      radius,
      Paint()..color = GameColors.selection.withValues(alpha: 0.13),
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = GameColors.selection
        ..style = PaintingStyle.stroke
        ..strokeWidth = layout.cellSize * .035,
    );
    // Short ticks make the range recognizable even without its turquoise hue.
    final tick = Paint()
      ..color = GameColors.text
      ..strokeWidth = layout.cellSize * .035;
    for (final axis in [
      const Offset(1, 0),
      const Offset(0, 1),
      const Offset(-1, 0),
      const Offset(0, -1),
    ]) {
      canvas.drawLine(
        center + axis * (radius - layout.cellSize * .14),
        center + axis * radius,
        tick,
      );
    }
  }

  void tower(Canvas canvas, Tower tower) {
    _piece(canvas, layout.cellCenter(tower.cell), () {
      _oval(
        canvas,
        const Rect.fromLTWH(-.43, -.17, .86, .62),
        GameColors.shadow,
      );
      final plinth = RRect.fromRectAndRadius(
        const Rect.fromLTWH(-.40, -.36, .80, .75),
        const Radius.circular(.12),
      );
      canvas.drawRRect(plinth, Paint()..color = GameColors.stoneDark);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-.35, -.40, .70, .68),
          const Radius.circular(.10),
        ),
        Paint()..color = GameColors.stone,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-.29, -.34, .58, .52),
          const Radius.circular(.08),
        ),
        Paint()..color = GameColors.stoneLight,
      );
      _rect(
        canvas,
        const Rect.fromLTWH(-.25, -.29, .50, .40),
        GameColors.stoneDark,
      );
      for (final x in [-.34, .21]) {
        for (final y in [-.35, .13]) {
          _rect(canvas, Rect.fromLTWH(x, y, .13, .13), GameColors.stoneLight);
        }
      }
      final count = tower.level;
      for (var i = 0; i < count; i++) {
        final x = (i - (count - 1) / 2) * .19;
        canvas.save();
        canvas.translate(x, -.08);
        final crystal = Path()
          ..moveTo(0, -.27)
          ..lineTo(.12, -.07)
          ..lineTo(0, .14)
          ..lineTo(-.12, -.07)
          ..close();
        canvas.drawPath(crystal, Paint()..color = GameColors.selection);
        canvas.drawPath(
          Path()
            ..moveTo(0, -.27)
            ..lineTo(0, .14)
            ..lineTo(-.12, -.07)
            ..close(),
          Paint()..color = GameColors.text,
        );
        canvas.restore();
      }
    });
  }

  void enemy(Canvas canvas, Enemy enemy) {
    final position = enemy.position;
    final center = layout.positionCenter(position.x, position.y);
    _piece(canvas, center, () {
      _oval(
        canvas,
        const Rect.fromLTWH(-.35, -.19, .69, .51),
        GameColors.shadow,
      );
      canvas.save();
      canvas.rotate(_heading(enemy.distanceTravelled));
      final leg = Paint()
        ..color = GameColors.shell
        ..strokeWidth = .07
        ..strokeCap = StrokeCap.round;
      for (final x in [-.18, -.02, .14]) {
        for (final side in [-1.0, 1.0]) {
          final root = Offset(x, .12 * side);
          final joint = Offset(x - .06, .24 * side);
          canvas.drawLine(root, joint, leg);
          canvas.drawLine(joint, Offset(x + .04, .31 * side), leg);
        }
      }
      _oval(
        canvas,
        const Rect.fromLTWH(-.33, -.23, .56, .46),
        GameColors.shell,
      );
      _oval(
        canvas,
        const Rect.fromLTWH(-.29, -.19, .44, .38),
        GameColors.shellLight,
      );
      _oval(canvas, const Rect.fromLTWH(.12, -.14, .23, .28), GameColors.shell);
      canvas.drawLine(
        const Offset(-.28, 0),
        const Offset(.14, 0),
        Paint()
          ..color = GameColors.shell
          ..strokeWidth = .035,
      );
      for (final y in [-.09, .09]) {
        canvas.drawCircle(
          Offset(.28, y),
          .036,
          Paint()..color = GameColors.danger,
        );
      }
      canvas.restore();
      final bar = Rect.fromCenter(
        center: const Offset(0, -.42),
        width: GameMetrics.healthWidth,
        height: GameMetrics.healthHeight,
      );
      _rect(canvas, bar.inflate(.025), GameColors.shell);
      _rect(canvas, bar, GameColors.shell);
      _rect(
        canvas,
        Rect.fromLTWH(
          bar.left,
          bar.top,
          bar.width * enemy.hitPoints / enemy.maxHitPoints,
          bar.height,
        ),
        GameColors.health,
      );
    });
  }

  void selection(Canvas canvas, Cell cell, {required bool buildable}) {
    final size = layout.cellSize;
    final rect = layout.cellRect(cell).deflate(size * .07);
    final color = buildable ? GameColors.selection : GameColors.danger;
    _corners(canvas, rect, size * .25, GameColors.shell, size * .115);
    _corners(
      canvas,
      rect,
      size * .25,
      color,
      size * GameMetrics.selectionStroke,
    );
    if (!buildable) {
      final paint = Paint()
        ..color = color
        ..strokeWidth = size * .06;
      canvas.drawLine(rect.topLeft, rect.bottomRight, paint);
      canvas.drawLine(rect.bottomLeft, rect.topRight, paint);
    }
  }

  void _piece(Canvas canvas, Offset origin, VoidCallback draw) {
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    canvas.scale(layout.cellSize);
    draw();
    canvas.restore();
  }

  void _entrance(Canvas canvas) {
    for (final y in [-.37, .18]) {
      final rock = Path()
        ..moveTo(-.46, y)
        ..lineTo(-.18, y - .08)
        ..lineTo(.16, y + .03)
        ..lineTo(.24, y + .19)
        ..lineTo(-.43, y + .23)
        ..close();
      canvas.drawPath(rock, Paint()..color = GameColors.stoneDark);
      canvas.drawPath(
        Path()
          ..moveTo(-.41, y)
          ..lineTo(-.18, y - .06)
          ..lineTo(.13, y + .04)
          ..lineTo(-.25, y + .10)
          ..close(),
        Paint()..color = GameColors.stone,
      );
    }
    final arrow = Path()
      ..moveTo(-.20, -.09)
      ..lineTo(.19, -.09)
      ..lineTo(.19, -.19)
      ..lineTo(.43, 0)
      ..lineTo(.19, .19)
      ..lineTo(.19, .09)
      ..lineTo(-.20, .09)
      ..close();
    canvas.drawPath(arrow, Paint()..color = GameColors.shell);
  }

  void _gate(Canvas canvas) {
    _rect(
      canvas,
      const Rect.fromLTWH(-.30, -.45, .65, .9),
      GameColors.stoneDark,
    );
    _rect(canvas, const Rect.fromLTWH(-.24, -.22, .55, .44), GameColors.shell);
    for (final y in [-.44, .24]) {
      _rect(canvas, Rect.fromLTWH(-.36, y, .70, .20), GameColors.stone);
      for (final x in [-.36, -.08, .20]) {
        _rect(
          canvas,
          Rect.fromLTWH(x, y - .035, .15, .12),
          GameColors.stoneLight,
        );
      }
    }
    for (final x in [-.18, -.04, .10, .24]) {
      _rect(canvas, Rect.fromLTWH(x, -.21, .055, .42), GameColors.economy);
    }
  }

  double _heading(double distance) {
    for (var i = 1; i < Board.waypoints.length; i++) {
      final a = Board.waypoints[i - 1];
      final b = Board.waypoints[i];
      final dx = b.column - a.column;
      final dy = b.row - a.row;
      final length = dx.abs() + dy.abs();
      if (distance < length || i == Board.waypoints.length - 1) {
        return math.atan2(dy, dx);
      }
      distance -= length;
    }
    return 0;
  }

  void _rect(Canvas canvas, Rect rect, Color color) =>
      canvas.drawRect(rect, Paint()..color = color);
  void _oval(Canvas canvas, Rect rect, Color color) =>
      canvas.drawOval(rect, Paint()..color = color);

  void _corners(
    Canvas canvas,
    Rect rect,
    double length,
    Color color,
    double width,
  ) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final x in [-1.0, 1.0]) {
      for (final y in [-1.0, 1.0]) {
        final corner = Offset(
          x < 0 ? rect.left : rect.right,
          y < 0 ? rect.top : rect.bottom,
        );
        final path = Path()
          ..moveTo(corner.dx - x * length, corner.dy)
          ..lineTo(corner.dx, corner.dy)
          ..lineTo(corner.dx, corner.dy - y * length);
        canvas.drawPath(path, paint);
      }
    }
  }
}
