import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../game/board.dart';
import '../game/tower.dart';
import '../game/tower_defense_game.dart';
import '../l10n/app_localizations.dart';

/// Screen-reader actions use the same cells and purchase path as Flame taps.
class BoardAccessibility extends StatelessWidget {
  const BoardAccessibility({
    super.key,
    required this.game,
    required this.child,
  });

  final TowerDefenseGame game;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Semantics(
      label: strings.boardLabel(strings.entrance, strings.base),
      explicitChildNodes: true,
      child: ListenableBuilder(
        listenable: Listenable.merge([game.match, game.selection]),
        child: child,
        builder: (context, child) => CustomPaint(
          foregroundPainter: _BoardSemanticsPainter(game, strings),
          child: child,
        ),
      ),
    );
  }
}

class _BoardSemanticsPainter extends CustomPainter {
  _BoardSemanticsPainter(this.game, this.strings);

  final TowerDefenseGame game;
  final AppLocalizations strings;

  @override
  void paint(Canvas canvas, Size size) {}

  @override
  SemanticsBuilderCallback get semanticsBuilder => (size) {
    final match = game.match;
    if (match.isPaused || match.isFinished) return [];
    final layout = BoardLayout(size);
    final nodes = <CustomPainterSemantics>[];
    for (var row = 0; row < Board.rows; row++) {
      for (var column = 0; column < Board.columns; column++) {
        final cell = (column: column, row: row);
        final tower = match.towerAt(cell);
        if (tower == null && !match.canStartWave) continue;
        final buildable = match.board.canBuild(cell);
        final label = tower != null
            ? strings.towerCell(tower.level, column + 1, row + 1)
            : !buildable
            ? strings.roadCell(column + 1, row + 1)
            : match.balance < Tower.buildCost
            ? strings.unaffordableCell(column + 1, row + 1)
            : strings.buildCell(column + 1, row + 1, Tower.buildCost);
        nodes.add(
          CustomPainterSemantics(
            key: ValueKey(cell),
            rect: layout.cellRect(cell),
            properties: SemanticsProperties(
              textDirection: TextDirection.ltr,
              label: label,
              button: true,
              selected: game.selectedCell == cell,
              onTap: () => game.selectCell(cell),
            ),
          ),
        );
      }
    }
    return nodes;
  };

  @override
  bool shouldRepaint(_BoardSemanticsPainter oldDelegate) => false;

  @override
  bool shouldRebuildSemantics(_BoardSemanticsPainter oldDelegate) => true;
}
