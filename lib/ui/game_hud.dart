import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../game/board.dart';
import '../game/match_state.dart';
import '../game/tower.dart';

class GameHud extends StatelessWidget {
  const GameHud({super.key, required this.match, required this.selection});

  final MatchState match;
  final ValueListenable<Cell?> selection;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([match, selection]),
      builder: (context, child) {
        final cell = selection.value;
        final tower = cell == null ? null : match.towerAt(cell);
        final summary = _buildSummary();
        final panel = _buildSelection(cell, tower);

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: LayoutBuilder(
            builder: (context, constraints) {
              if (match.isFinished) return summary;
              if (constraints.maxWidth >= 650) {
                return Row(
                  children: [
                    Expanded(child: summary),
                    const SizedBox(width: 16),
                    Expanded(child: panel),
                  ],
                );
              }
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [summary, const SizedBox(height: 8), panel],
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildSummary() {
    final currentWave = match.currentWave == 0 ? 1 : match.currentWave;
    final status = match.isPaused
        ? 'Pausado'
        : switch (match.phase) {
            MatchPhase.preparation => 'Preparação',
            MatchPhase.activeWave => 'Em combate',
            MatchPhase.interval => 'Intervalo',
            MatchPhase.victory || MatchPhase.defeat => 'Partida encerrada',
          };

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 4,
          children: [
            _stat(
              Icons.favorite,
              'Vidas ${match.lives}',
              const Color(0xFFFF816F),
            ),
            _stat(
              Icons.monetization_on,
              'Moedas ${match.balance}',
              const Color(0xFFFFD166),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
                  Text(
                    'Construir: ${Tower.buildCost} moedas',
                    style: const TextStyle(color: Color(0xFFB7CFBD)),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FilledButton(
                  onPressed: match.canStartWave ? match.startWave : null,
                  child: const Text('Iniciar onda'),
                ),
                if (!match.isFinished)
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Color(0xFFB7CFBD)),
                    ),
                    onPressed: match.isPaused ? match.resume : match.pause,
                    child: Text(match.isPaused ? 'Retomar' : 'Pausar'),
                  ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _stat(IconData icon, String text, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSelection(Cell? cell, Tower? tower) {
    final next = tower?.nextLevel;
    final canUpgrade =
        match.canStartWave && next != null && match.balance >= next.cost;
    final String title;
    final String details;
    final String? nextEffect;
    final String? feedback;

    if (tower == null) {
      title = 'Construção';
      details = 'Toque em uma célula verde para construir.';
      nextEffect = null;
      if (match.isPaused) {
        feedback = 'Retome a partida para construir.';
      } else if (!match.canStartWave) {
        feedback = 'Construção disponível no intervalo.';
      } else if (cell != null && !match.board.canBuild(cell)) {
        feedback = 'A estrada bloqueia a construção.';
      } else if (match.balance < Tower.buildCost) {
        feedback = 'Saldo insuficiente para construir.';
      } else {
        feedback = null;
      }
    } else {
      title = 'Torre · Nível ${tower.level}';
      details = 'Dano ${tower.damage} · Raio ${_formatRange(tower.range)}';
      nextEffect = next == null
          ? null
          : 'Próximo: dano ${next.damage} · raio ${_formatRange(next.range)}';
      if (next == null) {
        feedback = 'Nível máximo';
      } else if (match.isPaused) {
        feedback = 'Retome a partida para melhorar.';
      } else if (!match.canStartWave) {
        feedback = 'Melhoria disponível no intervalo.';
      } else if (match.balance < next.cost) {
        feedback = 'Saldo insuficiente';
      } else {
        feedback = null;
      }
    }

    return Container(
      constraints: const BoxConstraints(minHeight: 94),
      decoration: BoxDecoration(
        color: const Color(0xFF244239),
        borderRadius: BorderRadius.circular(10),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(details, style: const TextStyle(color: Color(0xFFB7CFBD))),
                if (nextEffect != null)
                  Text(
                    nextEffect,
                    style: const TextStyle(color: Color(0xFFB7CFBD)),
                  ),
                if (feedback != null)
                  Text(
                    feedback,
                    style: const TextStyle(color: Color(0xFFFFD166)),
                  ),
              ],
            ),
          ),
          if (tower != null && next != null) ...[
            const SizedBox(width: 8),
            FilledButton.tonal(
              onPressed: canUpgrade ? () => match.upgrade(tower) : null,
              child: Text('Melhorar (${next.cost})'),
            ),
          ],
        ],
      ),
    );
  }

  String _formatRange(double range) => range
      .toStringAsFixed(range == range.roundToDouble() ? 0 : 1)
      .replaceAll('.', ',');
}

class GameOverlay extends StatelessWidget {
  const GameOverlay({super.key, required this.match, required this.onRestart});

  final MatchState match;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: match,
      builder: (context, child) {
        if (!match.isFinished && !match.isPaused) {
          return const SizedBox.shrink();
        }

        final paused = match.isPaused;
        final won = match.phase == MatchPhase.victory;
        final icon = paused
            ? Icons.pause_circle_outline
            : won
            ? Icons.emoji_events
            : Icons.shield_outlined;
        final color = paused
            ? const Color(0xFFB7CFBD)
            : won
            ? const Color(0xFFFFD166)
            : const Color(0xFFFF816F);
        final title = paused
            ? 'Partida pausada'
            : won
            ? 'Vitória!'
            : 'Derrota!';
        final description = paused
            ? 'Use Retomar para continuar.'
            : won
            ? 'Você defendeu a base nas cinco ondas.'
            : 'A base perdeu todas as vidas.';

        return ColoredBox(
          color: const Color(0xCC172C27),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxHeight < 260;
              return Center(
                child: SingleChildScrollView(
                  child: Card(
                    color: const Color(0xFF244239),
                    margin: EdgeInsets.all(compact ? 12 : 24),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: compact ? 12 : 24,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(icon, color: color, size: compact ? 32 : 48),
                          const SizedBox(height: 8),
                          Text(
                            title,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: compact ? 22 : 28,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            description,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Color(0xFFB7CFBD)),
                          ),
                          if (match.isFinished) ...[
                            const SizedBox(height: 12),
                            FilledButton(
                              onPressed: onRestart,
                              child: const Text('Jogar novamente'),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
