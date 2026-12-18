import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/painting.dart' show TextPainter, TextSpan, TextStyle;

import '../../design/game_theme.dart';
import '../board.dart';

/// The forest and construction guides are recorded once per board size.
class TerrainArt {
  Picture? _background;
  Picture? _plots;
  Picture? _labels;
  (String, String)? _labelText;

  void prepare(BoardLayout layout, Board board) {
    dispose();
    if (layout.cellSize <= 0) return;
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);
    final size = layout.cellSize;
    final bounds = layout.bounds;
    canvas.clipRect(bounds);
    canvas.drawRect(bounds, Paint()..color = GameColors.moss);
    final random = math.Random(81);
    for (var i = 0; i < 260; i++) {
      final center =
          bounds.topLeft +
          Offset(
            random.nextDouble() * bounds.width,
            random.nextDouble() * bounds.height,
          );
      final radius = size * (.13 + random.nextDouble() * .5);
      canvas.drawOval(
        Rect.fromCenter(
          center: center,
          width: radius * 2,
          height: radius * 1.2,
        ),
        Paint()
          ..color = (i.isEven ? GameColors.mossLight : GameColors.mossDark)
              .withValues(alpha: .12),
      );
      if (i.isEven) {
        final tuft = Paint()
          ..color = GameColors.grassDetail.withValues(alpha: .58)
          ..strokeWidth = size * .025
          ..strokeCap = StrokeCap.round;
        for (final angle in [-.09, 0.0, .08]) {
          canvas.drawLine(
            center,
            center.translate(size * angle, -size * .10),
            tuft,
          );
        }
      }
    }
    final start = layout.cellCenter(Board.waypoints.first);
    final end = layout.cellCenter(Board.waypoints.last);
    final route = Path()..moveTo(bounds.left - size, start.dy);
    for (final point in Board.waypoints) {
      final center = layout.cellCenter(point);
      route.lineTo(center.dx, center.dy);
    }
    route.lineTo(bounds.right + size, end.dy);
    // The soft shoulder follows the same cell centers as the simulation.
    for (final (width, color) in [
      (1.0, GameColors.shadow),
      (.96, GameColors.sandEdge),
      (.82, GameColors.sand),
    ]) {
      canvas.drawPath(
        route,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = size * width
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );
    }
    for (final cell in board.roadCells) {
      final center = layout.cellCenter(cell);
      for (var i = 0; i < 4; i++) {
        final offset =
            Offset(
              (random.nextDouble() - .5) * .55,
              (random.nextDouble() - .5) * .55,
            ) *
            size;
        canvas.drawOval(
          Rect.fromCenter(
            center: center + offset,
            width: size * .075,
            height: size * .035,
          ),
          Paint()..color = GameColors.sandEdge.withValues(alpha: .28),
        );
      }
    }
    // Small edge decorations deliberately leave the center of buildable cells clear.
    for (var row = 0; row < Board.rows; row++) {
      for (final column in [0, Board.columns - 1]) {
        final cell = (column: column, row: row);
        if (!board.canBuild(cell)) continue;
        final direction = column == 0 ? -1.0 : 1.0;
        final origin = layout
            .cellCenter(cell)
            .translate(size * direction * .47, size * ((row % 3) - 1) * .08);
        if (row % 4 == 1) {
          _rock(canvas, origin, size * .85);
        } else if (row % 4 != 3) {
          _tree(canvas, origin, size * (.78 + random.nextDouble() * .22));
        }
      }
    }
    for (var column = 1; column < Board.columns - 1; column += 2) {
      _rock(
        canvas,
        layout.cellCenter((column: column, row: 0)).translate(0, -size * .46),
        size * .8,
      );
      _tree(
        canvas,
        layout
            .cellCenter((column: column, row: Board.rows - 1))
            .translate(0, size * .47),
        size * .85,
      );
    }
    _piece(canvas, start, size, () => _entrance(canvas));
    _piece(canvas, end, size, () => _gate(canvas));
    _background = recorder.endRecording();

    final plotRecorder = PictureRecorder();
    final plotCanvas = Canvas(plotRecorder);
    final paint = Paint()
      ..color = GameColors.text.withValues(alpha: .36)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size * .035
      ..strokeCap = StrokeCap.round;
    for (var row = 0; row < Board.rows; row++) {
      for (var column = 0; column < Board.columns; column++) {
        final cell = (column: column, row: row);
        if (!board.canBuild(cell)) continue;
        final rect = layout.cellRect(cell).deflate(size * .13);
        for (final x in [-1.0, 1.0]) {
          for (final y in [-1.0, 1.0]) {
            final corner = Offset(
              x < 0 ? rect.left : rect.right,
              y < 0 ? rect.top : rect.bottom,
            );
            plotCanvas.drawPath(
              Path()
                ..moveTo(corner.dx - x * size * .12, corner.dy)
                ..lineTo(corner.dx, corner.dy)
                ..lineTo(corner.dx, corner.dy - y * size * .12),
              paint,
            );
          }
        }
      }
    }
    _plots = plotRecorder.endRecording();
  }

  void render(Canvas canvas, {required bool showPlots}) {
    final background = _background;
    if (background != null) canvas.drawPicture(background);
    final plots = _plots;
    if (showPlots && plots != null) canvas.drawPicture(plots);
  }

  void renderLabels(
    Canvas canvas,
    BoardLayout layout,
    String entrance,
    String base,
  ) {
    // Text stays independent from the illustrated terrain and is re-recorded only on locale changes.
    if (_labels == null || _labelText != (entrance, base)) {
      _labels?.dispose();
      final recorder = PictureRecorder();
      final labelCanvas = Canvas(recorder);
      final size = layout.cellSize;
      final start = layout.cellCenter(Board.waypoints.first);
      final end = layout.cellCenter(Board.waypoints.last);
      _label(
        labelCanvas,
        entrance,
        Offset(layout.bounds.left + size * .08, start.dy + size * .54),
        size,
        alignRight: false,
      );
      _label(
        labelCanvas,
        base,
        Offset(layout.bounds.right - size * .08, end.dy - size * .60),
        size,
        alignRight: true,
      );
      _labels = recorder.endRecording();
      _labelText = (entrance, base);
    }
    canvas.drawPicture(_labels!);
  }

  void _label(
    Canvas canvas,
    String label,
    Offset anchor,
    double size, {
    required bool alignRight,
  }) {
    if (label.isEmpty) return;
    final painter = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          fontFamily: 'Roboto',
          color: GameColors.text,
          fontWeight: FontWeight.bold,
          fontSize: math.max(10, size * .29),
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    final origin = Offset(
      alignRight ? anchor.dx - painter.width : anchor.dx,
      anchor.dy - painter.height / 2,
    );
    final rect = (origin & painter.size).inflate(size * .055);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(size * .09)),
      Paint()..color = GameColors.background.withValues(alpha: .88),
    );
    painter.paint(canvas, origin);
    painter.dispose();
  }

  void dispose() {
    _background?.dispose();
    _plots?.dispose();
    _labels?.dispose();
    _labels = null;
    _labelText = null;
    _background = null;
    _plots = null;
  }

  void _piece(Canvas canvas, Offset center, double size, void Function() draw) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(size);
    draw();
    canvas.restore();
  }

  void _tree(Canvas canvas, Offset center, double size) => _piece(
    canvas,
    center,
    size,
    () {
      canvas.drawOval(
        const Rect.fromLTWH(-.38, -.17, .76, .55),
        Paint()..color = GameColors.shadow,
      );
      for (final (offset, radius) in [
        (const Offset(-.13, .07), .26),
        (const Offset(.15, .04), .27),
        (const Offset(0, -.15), .31),
      ]) {
        canvas.drawCircle(offset, radius, Paint()..color = GameColors.mossDark);
        canvas.drawCircle(
          offset.translate(-.05, -.06),
          radius * .8,
          Paint()..color = GameColors.moss,
        );
        canvas.drawCircle(
          offset.translate(-.10, -.10),
          radius * .33,
          Paint()..color = GameColors.grassDetail.withValues(alpha: .7),
        );
      }
    },
  );

  void _rock(Canvas canvas, Offset center, double size) =>
      _piece(canvas, center, size, () {
        canvas.drawOval(
          const Rect.fromLTWH(-.3, -.12, .68, .36),
          Paint()..color = GameColors.shadow,
        );
        final stone = Path()
          ..moveTo(-.29, .08)
          ..lineTo(-.19, -.2)
          ..lineTo(.13, -.23)
          ..lineTo(.32, -.02)
          ..lineTo(.19, .19)
          ..close();
        canvas.drawPath(stone, Paint()..color = GameColors.stoneDark);
        canvas.drawPath(
          Path()
            ..moveTo(-.29, .08)
            ..lineTo(-.19, -.2)
            ..lineTo(.13, -.23)
            ..lineTo(.23, -.07)
            ..lineTo(-.06, .04)
            ..close(),
          Paint()..color = GameColors.stone,
        );
      });

  void _entrance(Canvas canvas) {
    _rock(canvas, const Offset(-.24, -.32), .94);
    _rock(canvas, const Offset(-.24, .32), .94);
    final arrow = Path()
      ..moveTo(-.20, -.08)
      ..lineTo(.09, -.08)
      ..lineTo(.09, -.17)
      ..lineTo(.34, 0)
      ..lineTo(.09, .17)
      ..lineTo(.09, .08)
      ..lineTo(-.20, .08)
      ..close();
    canvas.drawPath(arrow, Paint()..color = GameColors.shell);
  }

  void _gate(Canvas canvas) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-.34, -.47, .82, .94),
        const Radius.circular(.09),
      ),
      Paint()..color = GameColors.stoneDark,
    );
    canvas.drawRect(
      const Rect.fromLTWH(-.25, -.23, .63, .46),
      Paint()..color = GameColors.shell,
    );
    for (final y in [-.45, .25]) {
      canvas.drawRect(
        Rect.fromLTWH(-.38, y, .76, .20),
        Paint()..color = GameColors.stone,
      );
      for (final x in [-.36, -.08, .20]) {
        canvas.drawRect(
          Rect.fromLTWH(x, y - .035, .15, .12),
          Paint()..color = GameColors.stoneLight,
        );
      }
    }
    for (final x in [-.18, -.04, .10, .24]) {
      canvas.drawRect(
        Rect.fromLTWH(x, -.21, .055, .42),
        Paint()..color = GameColors.economy,
      );
    }
  }
}
