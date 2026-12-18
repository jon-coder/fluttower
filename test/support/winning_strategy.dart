import 'package:fluttower/game/board.dart';

// Affordable purchases before each wave, funded by previous eliminations.
const List<List<Cell>> winningBuildsByWave = [
  [(column: 5, row: 3), (column: 3, row: 7)],
  [],
  [(column: 1, row: 1)],
  [(column: 4, row: 3)],
  [(column: 4, row: 1)],
];
