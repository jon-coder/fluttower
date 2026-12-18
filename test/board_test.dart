import 'dart:ui';

import 'package:fluttower/game/board.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final board = Board();

  test('all 25 route cells are reserved for the road', () {
    final expected = {
      for (var column = 0; column <= 6; column++) (column: column, row: 2),
      for (var row = 3; row <= 6; row++) (column: 6, row: row),
      for (var column = 2; column < 6; column++) (column: column, row: 6),
      for (var row = 7; row <= 10; row++) (column: 2, row: row),
      for (var column = 3; column <= 8; column++) (column: column, row: 10),
    };
    expect(board.roadCells, expected);
    for (final cell in expected) {
      expect(board.canBuild(cell), isFalse);
    }
    expect(board.canBuild((column: 0, row: 0)), isTrue);
    expect(board.canBuild((column: 9, row: 0)), isFalse);
  });

  for (final size in [const Size(390, 844), const Size(844, 390)]) {
    test('centered square grid maps margins and curves at $size', () {
      final layout = BoardLayout(size);
      expect(layout.bounds.center, Offset(size.width / 2, size.height / 2));
      expect(layout.bounds.width / 9, closeTo(layout.bounds.height / 12, 1e-9));
      expect(layout.bounds.left, greaterThanOrEqualTo(0));
      expect(layout.bounds.top, greaterThanOrEqualTo(0));

      expect(layout.cellAt(Offset.zero), isNull);
      expect(layout.cellAt(layout.bounds.bottomRight), isNull);
      for (final cell in Board.waypoints) {
        expect(layout.cellAt(layout.cellCenter(cell)), cell);
      }
    });
  }
}
