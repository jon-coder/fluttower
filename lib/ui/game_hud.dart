import 'package:flutter/material.dart';

import '../game/match_state.dart';

class GameHud extends StatelessWidget {
  const GameHud({super.key, required this.match});

  final MatchState match;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: match,
      builder: (context, child) {
        final currentWave = match.currentWave == 0 ? 1 : match.currentWave;
        final status = switch (match.phase) {
          MatchPhase.preparation => 'Preparação',
          MatchPhase.activeWave => 'Em combate',
          MatchPhase.interval => 'Intervalo',
          MatchPhase.victory || MatchPhase.defeat => 'Partida encerrada',
        };

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.favorite,
                          color: Color(0xFFFF816F),
                          size: 24,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Vidas ${match.lives}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Onda $currentWave/${match.totalWaves}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      status,
                      style: const TextStyle(color: Color(0xFFB7CFBD)),
                    ),
                  ],
                ),
              ),
              FilledButton(
                onPressed: match.canStartWave ? match.startWave : null,
                child: const Text('Iniciar onda'),
              ),
            ],
          ),
        );
      },
    );
  }
}

class GameResultOverlay extends StatelessWidget {
  const GameResultOverlay({super.key, required this.match});

  final MatchState match;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: match,
      builder: (context, child) {
        if (!match.isFinished) return const SizedBox.shrink();

        final won = match.phase == MatchPhase.victory;
        return ColoredBox(
          color: const Color(0xCC172C27),
          child: Center(
            child: Card(
              color: const Color(0xFF244239),
              margin: const EdgeInsets.all(24),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 24,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      won ? Icons.emoji_events : Icons.shield_outlined,
                      color: won
                          ? const Color(0xFFFFD166)
                          : const Color(0xFFFF816F),
                      size: 48,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      won ? 'Vitória!' : 'Derrota!',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      won
                          ? 'Você defendeu a base nas cinco ondas.'
                          : 'A base perdeu todas as vidas.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Color(0xFFB7CFBD)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
