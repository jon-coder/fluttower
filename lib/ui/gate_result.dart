import 'package:flutter/material.dart';

import '../design/game_theme.dart';
import '../l10n/app_localizations.dart';

class GateResult extends StatelessWidget {
  const GateResult({super.key, required this.victory});

  final bool victory;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Semantics(
      image: true,
      label: victory ? strings.gateIntact : strings.gateDamaged,
      child: CustomPaint(
        size: const Size(58, 58),
        painter: _GatePainter(victory),
      ),
    );
  }
}

class _GatePainter extends CustomPainter {
  const _GatePainter(this.victory);

  final bool victory;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 58, size.height / 58);
    final paint = Paint();
    canvas.drawOval(
      const Rect.fromLTWH(3, 43, 52, 12),
      paint..color = GameColors.shadow,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(7, 14, 44, 35),
        const Radius.circular(4),
      ),
      paint..color = GameColors.stoneDark,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(12, 17, 34, 28),
        const Radius.circular(3),
      ),
      paint..color = GameColors.stone,
    );
    final opening = Path()
      ..moveTo(19, 45)
      ..lineTo(19, 29)
      ..quadraticBezierTo(29, 15, 39, 29)
      ..lineTo(39, 45)
      ..close();
    canvas.drawPath(opening, paint..color = GameColors.shell);
    for (final x in [8.0, 20.0, 32.0, 44.0]) {
      canvas.drawRect(
        Rect.fromLTWH(x, 10, 7, 9),
        paint..color = GameColors.stoneLight,
      );
    }
    if (victory) {
      for (final x in [23.0, 29.0, 35.0]) {
        canvas.drawLine(
          Offset(x, 27),
          Offset(x, 44),
          paint
            ..color = GameColors.economy
            ..strokeWidth = 3,
        );
      }
      final crystal = Path()
        ..moveTo(29, 2)
        ..lineTo(35, 10)
        ..lineTo(29, 18)
        ..lineTo(23, 10)
        ..close();
      canvas.drawPath(crystal, paint..color = GameColors.selection);
    } else {
      canvas.drawLine(
        const Offset(20, 28),
        const Offset(30, 45),
        paint
          ..color = GameColors.danger
          ..strokeWidth = 3,
      );
      canvas.drawLine(
        const Offset(40, 28),
        const Offset(31, 45),
        paint
          ..color = GameColors.danger
          ..strokeWidth = 3,
      );
      final crack = Path()
        ..moveTo(47, 16)
        ..lineTo(40, 25)
        ..lineTo(46, 31)
        ..lineTo(39, 39);
      canvas.drawPath(
        crack,
        Paint()
          ..color = GameColors.shell
          ..strokeWidth = 2.5
          ..style = PaintingStyle.stroke,
      );
      canvas.drawRect(
        const Rect.fromLTWH(48, 45, 7, 4),
        paint..color = GameColors.stone,
      );
    }
  }

  @override
  bool shouldRepaint(_GatePainter oldDelegate) =>
      oldDelegate.victory != victory;
}
