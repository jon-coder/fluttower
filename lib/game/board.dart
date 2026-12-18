import 'dart:math' as math;
import 'dart:ui';

typedef Cell = ({int column, int row});

class Board {
  Board() : roadCells = Set.unmodifiable(_createRoad());

  static const columns = 9;
  static const rows = 12;
  static const List<Cell> waypoints = [
    (column: 0, row: 2),
    (column: 6, row: 2),
    (column: 6, row: 6),
    (column: 2, row: 6),
    (column: 2, row: 10),
    (column: 8, row: 10),
  ];

  final Set<Cell> roadCells;

  bool canBuild(Cell cell) =>
      cell.column >= 0 &&
      cell.column < columns &&
      cell.row >= 0 &&
      cell.row < rows &&
      !roadCells.contains(cell);

  static Set<Cell> _createRoad() {
    final cells = <Cell>{waypoints.first};
    for (var i = 1; i < waypoints.length; i++) {
      final start = waypoints[i - 1];
      final end = waypoints[i];
      var column = start.column;
      var row = start.row;
      while (column != end.column || row != end.row) {
        column += (end.column - column).sign;
        row += (end.row - row).sign;
        cells.add((column: column, row: row));
      }
    }
    return cells;
  }
}

class BoardLayout {
  BoardLayout(Size viewport)
    : cellSize = math.min(
        viewport.width / Board.columns,
        viewport.height / Board.rows,
      ),
      _viewport = viewport;

  final double cellSize;
  final Size _viewport;

  Rect get bounds => Rect.fromCenter(
    center: _viewport.center(Offset.zero),
    width: Board.columns * cellSize,
    height: Board.rows * cellSize,
  );

  Rect cellRect(Cell cell) => Rect.fromLTWH(
    bounds.left + cell.column * cellSize,
    bounds.top + cell.row * cellSize,
    cellSize,
    cellSize,
  );

  Offset cellCenter(Cell cell) =>
      positionCenter(cell.column.toDouble(), cell.row.toDouble());

  Offset positionCenter(double column, double row) =>
      bounds.topLeft +
      Offset((column + 0.5) * cellSize, (row + 0.5) * cellSize);

  Cell? cellAt(Offset position) {
    if (!bounds.contains(position)) return null;
    return (
      column: ((position.dx - bounds.left) / cellSize).floor(),
      row: ((position.dy - bounds.top) / cellSize).floor(),
    );
  }
}
