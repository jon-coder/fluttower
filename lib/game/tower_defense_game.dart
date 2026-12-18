import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';

import 'board.dart';
import 'combat.dart';
import 'match_state.dart';
import 'tower.dart';

class TowerDefenseGame extends FlameGame with TapCallbacks {
  final MatchState match = MatchState();
  Board get board => match.board;

  final List<({Shot shot, double remaining})> _shotFlashes = [];
  static const _flashDuration = 0.18;
  BoardLayout layout = BoardLayout(Size.zero);
  final ValueNotifier<Cell?> _selection = ValueNotifier(null);
  ValueListenable<Cell?> get selection => _selection;
  Cell? get selectedCell => _selection.value;

  Tower? get selectedTower {
    final cell = selectedCell;
    return cell == null ? null : match.towerAt(cell);
  }

  @override
  Color backgroundColor() => const Color(0xFF172C27);

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    layout = BoardLayout(Size(size.x, size.y));
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (match.isPaused || match.isFinished) return;
    _selection.value = layout.cellAt(
      Offset(event.canvasPosition.x, event.canvasPosition.y),
    );
    final cell = selectedCell;
    if (cell != null) match.build(cell.column, cell.row);
  }

  @override
  void update(double dt) {
    super.update(match.isPaused ? 0 : dt);
    if (match.isPaused) return;

    for (var i = 0; i < _shotFlashes.length; i++) {
      final flash = _shotFlashes[i];
      _shotFlashes[i] = (shot: flash.shot, remaining: flash.remaining - dt);
    }
    _shotFlashes.removeWhere((flash) => flash.remaining <= 0);
    for (final shot in match.update(dt)) {
      _shotFlashes.add((shot: shot, remaining: _flashDuration));
    }
  }

  @override
  void onDispose() {
    _selection.dispose();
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

    canvas.save();
    canvas.clipRect(layout.bounds);
    final tower = selectedTower;
    if (tower != null) {
      final center = layout.cellCenter(tower.cell);
      final radius = tower.range * layout.cellSize;
      canvas.drawCircle(
        center,
        radius,
        Paint()..color = const Color(0x382DE2E6),
      );
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = const Color(0xFF9BE4E8)
          ..style = PaintingStyle.stroke
          ..strokeWidth = layout.cellSize * 0.04,
      );
    }

    for (final tower in match.towers) {
      _drawTower(canvas, tower);
    }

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

      final bar = Rect.fromCenter(
        center: center.translate(0, -layout.cellSize * 0.38),
        width: layout.cellSize * 0.66,
        height: layout.cellSize * 0.09,
      );
      canvas.drawRect(bar, Paint()..color = const Color(0xFF302626));
      canvas.drawRect(
        Rect.fromLTWH(
          bar.left,
          bar.top,
          bar.width * enemy.hitPoints / enemy.maxHitPoints,
          bar.height,
        ),
        Paint()..color = const Color(0xFF85ED83),
      );
    }

    for (final flash in _shotFlashes) {
      final target = flash.shot.target;
      canvas.drawLine(
        layout.cellCenter(flash.shot.tower.cell),
        layout.positionCenter(target.x, target.y),
        Paint()
          ..color = const Color(0xFFFFD166)
          ..strokeWidth = layout.cellSize * 0.08
          ..strokeCap = StrokeCap.round,
      );
    }
    canvas.restore();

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

  void _drawTower(Canvas canvas, Tower tower) {
    final rect = layout.cellRect(tower.cell).deflate(layout.cellSize * 0.13);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(layout.cellSize * 0.12)),
      Paint()..color = const Color(0xFF173F55),
    );
    canvas.drawCircle(
      rect.center,
      layout.cellSize * 0.24,
      Paint()
        ..color = switch (tower.level) {
          1 => const Color(0xFF9FC9D7),
          2 => const Color(0xFF5BE3D7),
          _ => const Color(0xFFFFD166),
        },
    );
    canvas.drawCircle(
      rect.center,
      layout.cellSize * 0.12,
      Paint()..color = const Color(0xFF244F78),
    );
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
