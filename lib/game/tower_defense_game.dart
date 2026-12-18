import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';

import '../design/game_theme.dart';
import 'board.dart';
import 'match_event.dart';
import 'match_state.dart';
import 'tower.dart';
import 'rendering/combat_effects.dart';
import 'rendering/piece_art.dart';
import 'rendering/terrain_art.dart';

class TowerDefenseGame extends FlameGame with TapCallbacks {
  TowerDefenseGame() {
    match.addListener(_syncTowers);
  }

  final MatchState match = MatchState();
  Board get board => match.board;

  final effects = CombatEffects();
  final _terrain = TerrainArt();
  String entranceLabel = '';
  String baseLabel = '';

  void localize({
    required String entrance,
    required String base,
    required String Function(int) reward,
  }) {
    entranceLabel = entrance;
    baseLabel = base;
    effects.rewardLabel = reward;
  }

  void _syncTowers() => effects.syncTowers(match.towers);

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
    final next = BoardLayout(Size(size.x, size.y));
    if (layout.bounds != next.bounds) {
      layout = next;
      _terrain.prepare(layout, board);
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    selectCell(
      layout.cellAt(Offset(event.canvasPosition.x, event.canvasPosition.y)),
    );
  }

  void selectCell(Cell? cell) {
    if (match.isPaused || match.isFinished) return;
    _selection.value = cell;
    if (cell != null) match.build(cell.column, cell.row);
  }

  @override
  void update(double dt) {
    super.update(match.isPaused ? 0 : dt);
    if (match.isPaused) return;

    final events = <MatchEvent>[];
    match.update(dt, events: events);
    effects.advance(dt, events);
  }

  @override
  void onDispose() {
    match.removeListener(_syncTowers);
    _terrain.dispose();
    effects.dispose();
    _selection.dispose();
    match.dispose();
    super.onDispose();
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    if (layout.cellSize <= 0) return;

    final art = PieceArt(layout, reduceMotion: effects.reduceMotion);
    _terrain.render(canvas, showPlots: match.canStartWave);
    _terrain.renderLabels(canvas, layout, entranceLabel, baseLabel);
    canvas.save();
    canvas.clipRect(layout.bounds);
    final tower = match.isFinished ? null : selectedTower;
    if (tower != null) art.range(canvas, tower);
    for (final tower in match.towers) {
      art.tower(canvas, tower, effects.appearance(tower));
    }
    for (final enemy in match.activeEnemies) {
      art.enemy(canvas, enemy);
    }

    effects.render(canvas, layout);
    canvas.restore();

    final selected = match.isFinished ? null : selectedCell;
    if (selected != null) {
      art.selection(canvas, selected, buildable: board.canBuild(selected));
    }
  }
}
