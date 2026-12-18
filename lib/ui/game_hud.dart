import 'package:flutter/material.dart';

import '../game/match_state.dart';

class GameHud extends StatelessWidget {
  const GameHud({super.key, required this.match});

  final MatchState match;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: match,
      builder: (context, child) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            const Icon(Icons.favorite, color: Color(0xFFFF816F), size: 24),
            const SizedBox(width: 8),
            Text(
              'Vidas ${match.lives}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),
            FilledButton(
              onPressed: match.isPreparing ? match.startDemonstration : null,
              child: const Text('Iniciar combate'),
            ),
          ],
        ),
      ),
    );
  }
}
