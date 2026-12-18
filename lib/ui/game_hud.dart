import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../design/game_theme.dart';
import '../game/board.dart';
import '../game/match_state.dart';
import '../game/tower.dart';
import '../l10n/app_localizations.dart';
import 'gate_result.dart';

const _actionPadding = EdgeInsets.symmetric(horizontal: 10);

class GameHud extends StatelessWidget {
  const GameHud({
    super.key,
    required this.match,
    required this.basePulse,
    required this.buttonWidth,
  });

  final MatchState match;
  final ValueListenable<double> basePulse;
  final double buttonWidth;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return ListenableBuilder(
      listenable: match,
      builder: (context, _) {
        final wave = math.max(1, match.currentWave);
        final status = match.isPaused
            ? strings.paused
            : switch (match.phase) {
                MatchPhase.preparation => strings.preparation,
                MatchPhase.activeWave => strings.activeWave,
                MatchPhase.interval => strings.interval,
                MatchPhase.victory || MatchPhase.defeat => strings.finished,
              };
        return Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  Expanded(
                    child: ValueListenableBuilder<double>(
                      valueListenable: basePulse,
                      child: _stat(
                        Icons.favorite,
                        strings.livesCount(match.lives),
                        GameColors.danger,
                      ),
                      builder: (context, pulse, child) => DecoratedBox(
                        decoration: BoxDecoration(
                          color: GameColors.danger.withValues(
                            alpha: pulse * .32,
                          ),
                          borderRadius: BorderRadius.circular(
                            GameMetrics.radius,
                          ),
                        ),
                        child: Transform.scale(
                          scale: reduceMotion ? 1 : 1 + pulse * .065,
                          child: child,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _stat(
                      Icons.monetization_on,
                      strings.coinsCount(match.balance),
                      GameColors.economy,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _fittedLabel(
                          strings.waveCount(wave, match.totalWaves),
                          GameText.counter,
                        ),
                        _fittedLabel(status, GameText.instruction),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (!match.isFinished)
                    SizedBox(
                      width: buttonWidth,
                      height: GameMetrics.touchTarget,
                      child: match.isPaused
                          ? FilledButton(
                              style: FilledButton.styleFrom(
                                padding: _actionPadding,
                              ),
                              onPressed: match.resume,
                              child: Text(strings.resume),
                            )
                          : OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                padding: _actionPadding,
                              ),
                              onPressed: match.pause,
                              child: Text(strings.pause),
                            ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _stat(IconData icon, String text, Color color) => Row(
    children: [
      Icon(icon, color: color, size: 20),
      const SizedBox(width: 5),
      Flexible(child: _fittedLabel(text, GameText.counter)),
    ],
  );

  // Keep the pause control at full size even if a localized counter is unusually wide.
  Widget _fittedLabel(String text, TextStyle style) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: Alignment.centerLeft,
    child: Text(text, style: style, maxLines: 1),
  );
}

class GameActions extends StatelessWidget {
  const GameActions({
    super.key,
    required this.match,
    required this.selection,
    required this.buttonWidth,
    required this.onRestart,
    required this.onMainMenu,
  });

  final MatchState match;
  final ValueListenable<Cell?> selection;
  final double buttonWidth;
  final VoidCallback onRestart;
  final VoidCallback onMainMenu;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return ListenableBuilder(
      listenable: Listenable.merge([match, selection]),
      builder: (context, _) {
        final cell = selection.value;
        final tower = cell == null ? null : match.towerAt(cell);
        final next = tower?.nextLevel;
        return Container(
          margin: const EdgeInsets.fromLTRB(8, 4, 8, 8),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: GameColors.panel,
            border: Border.all(color: GameColors.border),
            borderRadius: BorderRadius.circular(GameMetrics.radius),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: _details(strings, cell, tower),
                ),
              ),
              if (match.isFinished) ...[
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          padding: _actionPadding,
                        ),
                        onPressed: onMainMenu,
                        child: Text(
                          strings.mainMenu,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(padding: _actionPadding),
                        onPressed: onRestart,
                        child: Text(
                          strings.playAgain,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ],
                ),
              ] else if (match.isPaused) ...[
                const SizedBox(height: 6),
                OutlinedButton(
                  onPressed: () => _confirmLeave(context, strings),
                  child: Text(strings.mainMenu),
                ),
              ] else if (match.canStartWave) ...[
                const SizedBox(height: 6),
                Row(
                  children: [
                    if (tower != null && next != null)
                      Expanded(
                        child: SizedBox(
                          height: GameMetrics.touchTarget,
                          child: FilledButton.tonal(
                            style: FilledButton.styleFrom(
                              padding: _actionPadding,
                              backgroundColor: GameColors.border,
                              foregroundColor: GameColors.text,
                              disabledBackgroundColor: GameColors.disabled,
                              disabledForegroundColor: GameColors.disabledText,
                            ),
                            onPressed: match.balance >= next.cost
                                ? () => match.upgrade(tower)
                                : null,
                            child: Text(
                              strings.upgrade(next.cost),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      )
                    else
                      const Spacer(),
                    const SizedBox(width: 6),
                    SizedBox(
                      width: buttonWidth,
                      height: GameMetrics.touchTarget,
                      child: FilledButton(
                        style: FilledButton.styleFrom(padding: _actionPadding),
                        onPressed: match.startWave,
                        child: Text(strings.startWave),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmLeave(
    BuildContext context,
    AppLocalizations strings,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.leaveMatchTitle),
        content: Text(strings.leaveMatchDescription),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(strings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(strings.mainMenu),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) onMainMenu();
  }

  Widget _details(AppLocalizations strings, Cell? cell, Tower? tower) {
    if (match.isFinished) return _result(strings);
    if (match.isPaused) {
      return _copy(strings.pausedTitle, [
        Text(strings.pausedDescription, style: GameText.instruction),
      ]);
    }
    if (match.phase == MatchPhase.activeWave) {
      final remaining = match.enemiesRemaining;
      final total = math.max(remaining, match.waveSize);
      final completed = total - remaining;
      return _copy(strings.enemiesRemaining(remaining), [
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: total == 0 ? 0 : completed / total,
          minHeight: 7,
          borderRadius: BorderRadius.circular(8),
          backgroundColor: GameColors.background,
          color: GameColors.selection,
          semanticsLabel: strings.waveProgress(completed, total),
        ),
        const SizedBox(height: 4),
        Text(
          strings.waveProgress(completed, total),
          style: GameText.instruction,
        ),
        if (tower != null) ...[
          const SizedBox(height: 8),
          Text(strings.towerLevel(tower.level), style: GameText.title),
          Text(
            strings.towerStats(tower.damage, tower.range),
            style: GameText.instruction,
          ),
          if (tower.nextLevel case final next?)
            Text(
              strings.nextStats(next.damage, next.range),
              style: GameText.instruction,
            ),
        ],
      ]);
    }
    if (tower != null) {
      final next = tower.nextLevel;
      return _copy(strings.towerLevel(tower.level), [
        Text(
          strings.towerStats(tower.damage, tower.range),
          style: GameText.instruction,
        ),
        if (next != null)
          Text(
            strings.nextStats(next.damage, next.range),
            style: GameText.instruction,
          ),
        if (next == null)
          Text(strings.maxLevel, style: GameText.feedback)
        else if (match.balance < next.cost)
          Text(strings.insufficientUpgrade, style: GameText.feedback),
      ]);
    }
    final feedback = cell != null && !match.board.canBuild(cell)
        ? strings.blockedRoad
        : match.balance < Tower.buildCost
        ? strings.insufficientBuild
        : null;
    return _copy(strings.construction, [
      Text(
        strings.buildInstruction(Tower.buildCost),
        style: GameText.instruction,
      ),
      if (feedback != null) Text(feedback, style: GameText.feedback),
    ]);
  }

  Widget _copy(String title, List<Widget> children) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: GameText.title),
      const SizedBox(height: 4),
      ...children,
    ],
  );

  Widget _result(AppLocalizations strings) {
    final victory = match.phase == MatchPhase.victory;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GateResult(victory: victory),
        const SizedBox(width: 10),
        Expanded(
          child: _copy(victory ? strings.victory : strings.defeat, [
            Text(
              victory ? strings.victoryDescription : strings.defeatDescription,
              style: GameText.instruction,
            ),
            Text(
              strings.resultSummary(
                match.currentWave,
                match.totalWaves,
                match.lives,
              ),
              style: GameText.counter,
            ),
          ]),
        ),
      ],
    );
  }
}
