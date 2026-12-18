import 'package:flutter/material.dart';

import '../design/game_theme.dart';
import '../l10n/app_localizations.dart';
import 'gate_result.dart';

class MainMenu extends StatelessWidget {
  const MainMenu({super.key, required this.onPlay});

  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final emblem = DecoratedBox(
      decoration: BoxDecoration(
        color: GameColors.background,
        shape: BoxShape.circle,
        border: Border.all(color: GameColors.border, width: 2),
      ),
      child: const Padding(
        padding: EdgeInsets.all(20),
        child: ExcludeSemantics(
          child: SizedBox(
            width: 112,
            height: 112,
            child: FittedBox(child: GateResult(victory: true)),
          ),
        ),
      ),
    );
    final actions = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'Fluttower',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: GameColors.text,
            fontSize: 36,
            fontWeight: FontWeight.w800,
            letterSpacing: -.8,
          ),
        ),
        const SizedBox(height: 28),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            key: const ValueKey('main-menu-play'),
            onPressed: onPlay,
            icon: const Icon(Icons.play_arrow_rounded),
            label: Text(strings.play),
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 56),
              textStyle: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -.35),
            radius: .85,
            colors: [GameColors.panel, GameColors.background],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 560;
              return SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: (constraints.maxHeight - 48).clamp(
                      0,
                      double.infinity,
                    ),
                    minWidth: (constraints.maxWidth - 48).clamp(
                      0,
                      double.infinity,
                    ),
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: wide ? 520 : 320),
                      child: wide
                          ? Row(
                              children: [
                                emblem,
                                const SizedBox(width: 40),
                                Expanded(child: actions),
                              ],
                            )
                          : Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                emblem,
                                const SizedBox(height: 20),
                                actions,
                              ],
                            ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
