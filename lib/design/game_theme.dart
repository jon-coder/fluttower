import 'package:flutter/material.dart';

abstract final class GameColors {
  static const background = Color(0xFF102B2E);
  static const panel = Color(0xFF1C3D43);
  static const border = Color(0xFF45676A);
  static const text = Color(0xFFF3F5E9);
  static const muted = Color(0xFFBBD0C9);
  static const selection = Color(0xFF79E6DD);
  static const economy = Color(0xFFFFD477);
  static const danger = Color(0xFFFF897A);
  static const disabled = Color(0xFF344C50);
  static const disabledText = Color(0xFFB1C1BC);

  static const moss = Color(0xFF54734B);
  static const mossLight = Color(0xFF607F51);
  static const mossDark = Color(0xFF354E37);
  static const grassDetail = Color(0xFF779061);
  static const sand = Color(0xFFE0C99D);
  static const sandEdge = Color(0xFF967C54);
  static const stone = Color(0xFF9DAAA4);
  static const stoneLight = Color(0xFFD7DCD0);
  static const stoneDark = Color(0xFF465C58);
  static const shell = Color(0xFF322B26);
  static const shellLight = Color(0xFF655043);
  static const health = Color(0xFFC8E79B);
  static const shadow = Color(0x550E241D);
}

abstract final class GameMetrics {
  static const radius = 12.0;
  static const touchTarget = 48.0;
  static const landscapeHudWidth = 336.0;
  static const landscapeBreakpoint = 650.0;
  static const selectionStroke = 0.065;
  static const healthWidth = 0.72;
  static const healthHeight = 0.13;
}

abstract final class GameText {
  static const title = TextStyle(
    color: GameColors.text,
    fontSize: 15,
    fontWeight: FontWeight.bold,
  );
  static const instruction = TextStyle(color: GameColors.muted, fontSize: 13);
  static const feedback = TextStyle(color: GameColors.economy, fontSize: 13);
  static const counter = TextStyle(
    color: GameColors.text,
    fontSize: 16,
    fontWeight: FontWeight.bold,
    fontFeatures: [FontFeature.tabularFigures()],
  );
  static const action = TextStyle(
    fontFamily: 'Roboto',
    fontSize: 13,
    fontWeight: FontWeight.w700,
  );
}

ThemeData fluttowerTheme() {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: GameColors.selection,
        brightness: Brightness.dark,
      ).copyWith(
        primary: GameColors.selection,
        onPrimary: GameColors.background,
        secondaryContainer: GameColors.border,
        onSecondaryContainer: GameColors.text,
        surface: GameColors.panel,
        onSurface: GameColors.text,
        error: GameColors.danger,
      );
  final shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(GameMetrics.radius),
  );
  final foreground = WidgetStateProperty.resolveWith<Color>((states) {
    if (states.contains(WidgetState.disabled)) return GameColors.disabledText;
    return GameColors.background;
  });
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: GameColors.background,
    textTheme: const TextTheme(
      titleSmall: GameText.title,
      bodySmall: GameText.instruction,
      labelLarge: GameText.action,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        shape: WidgetStatePropertyAll(shape),
        minimumSize: const WidgetStatePropertyAll(
          Size(0, GameMetrics.touchTarget),
        ),
        textStyle: const WidgetStatePropertyAll(GameText.action),
        foregroundColor: foreground,
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return GameColors.disabled;
          if (states.contains(WidgetState.pressed)) {
            return GameColors.stoneLight;
          }
          return GameColors.selection;
        }),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        shape: WidgetStatePropertyAll(shape),
        minimumSize: const WidgetStatePropertyAll(
          Size(0, GameMetrics.touchTarget),
        ),
        textStyle: const WidgetStatePropertyAll(GameText.action),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? GameColors.disabledText
              : GameColors.text,
        ),
        side: WidgetStateProperty.resolveWith(
          (states) => BorderSide(
            color: states.contains(WidgetState.pressed)
                ? GameColors.selection
                : GameColors.border,
          ),
        ),
        overlayColor: WidgetStatePropertyAll(
          GameColors.selection.withValues(alpha: 0.13),
        ),
      ),
    ),
  );
}
