import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import 'board.dart';
import 'enemy.dart';
import 'match_state.dart';

class TowerDefenseGame extends FlameGame with TapCallbacks {
  final Board board = Board();
  final MatchState match = MatchState()..addEnemy(Enemy());
  BoardLayout layout = BoardLayout(Size.zero);
  Cell? selectedCell;

  @override
  Color backgroundColor() => const Color(0xFF172C27);

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    layout = BoardLayout(Size(size.x, size.y));
  }

  @override
  void onTapDown(TapDownEvent event) {
    selectedCell = layout.cellAt(
      Offset(event.canvasPosition.x, event.canvasPosition.y),
    );
  }

  @override
  void update(double dt) {
    super.update(dt);
    match.update(dt);
  }

  @override
  void onDispose() {
    match.dispose();
    super.onDispose();
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    if (layout.cellSize <= 0) return;

    final paint = Paint();
    for (var row = 0; row < Board.rows; row++) {
      for (var column = 0; column < Board.columns; column++) {
        final cell = (column: column, row: row);
        paint.color = board.roadCells.contains(cell)
            ? const Color(0xFFCCAF7D)
            : (column + row).isEven
            ? const Color(0xFF537B4D)
            : const Color(0xFF658D58);
        canvas.drawRect(layout.cellRect(cell), paint);
      }
    }

    final route = Path();
    final start = layout.cellCenter(Board.waypoints.first);
    route.moveTo(start.dx, start.dy);
    for (final waypoint in Board.waypoints.skip(1)) {
      final center = layout.cellCenter(waypoint);
      route.lineTo(center.dx, center.dy);
    }
    canvas.drawPath(
      route,
      Paint()
        ..color = const Color(0xFF8D724D)
        ..style = PaintingStyle.stroke
        ..strokeWidth = layout.cellSize * 0.08
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    _drawMarker(
      canvas,
      Board.waypoints.first,
      'ENTRADA',
      const Color(0xFF8C3F32),
    );
    _drawMarker(canvas, Board.waypoints.last, 'BASE', const Color(0xFF244F78));

    for (final enemy in match.activeEnemies) {
      final position = enemy.position;
      final center = layout.positionCenter(position.x, position.y);
      final radius = layout.cellSize * 0.26;
      canvas.drawCircle(
        center,
        radius,
        Paint()..color = const Color(0xFFE85D3D),
      );
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = layout.cellSize * 0.045,
      );
    }

    final selected = selectedCell;
    if (selected != null) {
      canvas.drawRect(
        layout.cellRect(selected).deflate(layout.cellSize * 0.05),
        Paint()
          ..color = board.canBuild(selected)
              ? Colors.white
              : const Color(0xFFFFD166)
          ..style = PaintingStyle.stroke
          ..strokeWidth = layout.cellSize * 0.06,
      );
    }
  }

  void _drawMarker(Canvas canvas, Cell cell, String label, Color color) {
    final rect = layout.cellRect(cell).deflate(layout.cellSize * 0.08);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(layout.cellSize * 0.12)),
      Paint()..color = color,
    );

    final text = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: layout.cellSize * 0.16,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: rect.width);
    text.paint(canvas, rect.center - Offset(text.width / 2, text.height / 2));
    text.dispose();
  }
}
