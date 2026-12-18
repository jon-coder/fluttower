import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';

import '../design/game_theme.dart';
import 'board.dart';
import 'combat.dart';
import 'match_state.dart';
import 'tower.dart';
import 'rendering/reference_art.dart';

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
  Color backgroundColor() => GameColors.background;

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

    final art = ReferenceArt(layout);
    art.terrain(canvas, board, showPlots: match.canStartWave);
    canvas.save();
    canvas.clipRect(layout.bounds);
    final tower = selectedTower;
    if (tower != null) art.range(canvas, tower);
    for (final tower in match.towers) {
      art.tower(canvas, tower);
    }
    for (final enemy in match.activeEnemies) {
      art.enemy(canvas, enemy);
    }

    for (final flash in _shotFlashes) {
      final target = flash.shot.target;
      canvas.drawLine(
        layout.cellCenter(flash.shot.tower.cell),
        layout.positionCenter(target.x, target.y),
        Paint()
          ..color = GameColors.economy
          ..strokeWidth = layout.cellSize * 0.08
          ..strokeCap = StrokeCap.round,
      );
    }
    canvas.restore();

    final selected = selectedCell;
    if (selected != null) {
      art.selection(canvas, selected, buildable: board.canBuild(selected));
    }
  }
}
