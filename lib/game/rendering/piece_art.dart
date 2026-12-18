import 'dart:math' as math;
import 'dart:ui';

import '../../design/game_theme.dart';
import '../board.dart';
import '../enemy.dart';
import '../tower.dart';
import 'combat_effects.dart';

/// Forest fortress pieces, drawn in board-cell units.
class PieceArt {
  const PieceArt(this.layout, {this.reduceMotion = false});

  final BoardLayout layout;
  final bool reduceMotion;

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

  void tower(Canvas canvas, Tower tower, TowerAppearance appearance) {
    _piece(canvas, layout.cellCenter(tower.cell), () {
      _oval(
        canvas,
        const Rect.fromLTWH(-.43, -.17, .86, .62),
        GameColors.shadow,
      );
      canvas.save();
      final assembly = reduceMotion ? 1.0 : appearance.assembly;
      canvas.scale(.65 + assembly * .35, .55 + assembly * .45);
      final level = tower.level;
      final base = switch (level) {
        1 => const Rect.fromLTWH(-.33, -.33, .66, .68),
        2 => const Rect.fromLTWH(-.40, -.36, .80, .75),
        _ => const Rect.fromLTWH(-.44, -.40, .88, .82),
      };
      canvas.drawRRect(
        RRect.fromRectAndRadius(base, const Radius.circular(.10)),
        Paint()..color = GameColors.stoneDark,
      );
      final upper = base.deflate(.045).translate(0, -.035);
      canvas.drawRRect(
        RRect.fromRectAndRadius(upper, const Radius.circular(.09)),
        Paint()..color = GameColors.stone,
      );
      final top = upper.deflate(.055).translate(0, -.028);
      canvas.drawRRect(
        RRect.fromRectAndRadius(top, const Radius.circular(.07)),
        Paint()..color = GameColors.stoneLight,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(top.deflate(.065), const Radius.circular(.065)),
        Paint()..color = GameColors.stoneDark,
      );
      if (level >= 2) {
        for (final x in [base.left, base.right - .15]) {
          for (final y in [base.top - .035, base.bottom - .20]) {
            _rect(canvas, Rect.fromLTWH(x, y, .15, .16), GameColors.stoneLight);
          }
        }
      }
      if (level == 3) {
        for (final x in [-.48, .34]) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(x, -.16, .14, .34),
              const Radius.circular(.035),
            ),
            Paint()..color = GameColors.stone,
          );
        }
        _rect(
          canvas,
          const Rect.fromLTWH(-.22, .22, .44, .10),
          GameColors.economy,
        );
      }
      final count = tower.level;
      for (var i = 0; i < count; i++) {
        final x = (i - (count - 1) / 2) * .23;
        final light = reduceMotion ? 1.0 : appearance.crystalLight(i);
        canvas.save();
        canvas.translate(x, -.08);
        canvas.scale(.85 + light * .15);
        final crystal = Path()
          ..moveTo(0, -.27)
          ..lineTo(.12, -.07)
          ..lineTo(0, .14)
          ..lineTo(-.12, -.07)
          ..close();
        canvas.drawCircle(
          const Offset(0, -.04),
          .19,
          Paint()..color = GameColors.selection.withValues(alpha: light * .20),
        );
        canvas.drawPath(
          crystal,
          Paint()
            ..color = Color.lerp(
              GameColors.stoneDark,
              GameColors.selection,
              light,
            )!,
        );
        canvas.drawPath(
          Path()
            ..moveTo(0, -.27)
            ..lineTo(0, .14)
            ..lineTo(-.12, -.07)
            ..close(),
          Paint()
            ..color = Color.lerp(GameColors.stone, GameColors.text, light)!,
        );
        canvas.restore();
      }
      canvas.restore();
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
      for (var index = 0; index < 3; index++) {
        final x = -.18 + index * .16;
        for (final side in [-1.0, 1.0]) {
          final stride = reduceMotion
              ? 0.0
              : math.sin(
                      enemy.distanceTravelled * math.pi * 9 +
                          index * math.pi +
                          (side > 0 ? math.pi : 0),
                    ) *
                    .09;
          final root = Offset(x, .12 * side);
          final joint = Offset(x - .06 + stride * .5, .24 * side);
          canvas.drawLine(root, joint, leg);
          canvas.drawLine(joint, Offset(x + .04 + stride, .31 * side), leg);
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
        width: GameMetrics.healthWidth * .89,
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
