import 'dart:io';
import 'dart:ui';

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluttower/game/match_state.dart';
import 'package:fluttower/game/tower_defense_game.dart';
import 'package:fluttower/l10n/app_localizations.dart';
import 'package:fluttower/main.dart';
import 'package:integration_test/integration_test.dart';

import '../test/support/start_game.dart';
import '../test/support/winning_strategy.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('record real-time fifth-wave frame timings and restart', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await startGame(tester);
    await tester.pump(const Duration(milliseconds: 300));
    final finder = find.byType(GameWidget<TowerDefenseGame>);
    final game = tester
        .state<GameWidgetState<TowerDefenseGame>>(finder)
        .currentGame;
    final strings = AppLocalizations.of(tester.element(finder))!;
    // Replay the first four waves through the normal economy and simulation.
    // Only the fifth wave is measured at the device's actual frame cadence.
    for (var wave = 0; wave < 4; wave++) {
      for (final cell in winningBuildsByWave[wave]) {
        expect(game.match.build(cell.column, cell.row), isTrue);
      }
      expect(game.match.startWave(), isTrue);
      game.match.update(100);
      await tester.pump();
      expect(game.match.phase, MatchPhase.interval);
    }
    expect(game.match.lives, 10);
    await tester.pump(const Duration(seconds: 2));

    final timings = <FrameTiming>[];
    final callback = timings.addAll;
    binding.addTimingsCallback(callback);
    addTearDown(() => binding.removeTimingsCallback(callback));
    int now() => binding.currentSystemFrameTimeStamp.inMicroseconds;
    final ranges = <String, (int, int)>{};

    final purchaseStart = now();
    for (final cell in winningBuildsByWave[4]) {
      await tester.tapAt(
        tester.getTopLeft(finder) + game.layout.cellCenter(cell),
      );
      await tester.pump(const Duration(milliseconds: 650));
      expect(game.match.towerAt(cell), isNotNull);
    }
    final waveStart = now();
    ranges['purchase'] = (purchaseStart, waveStart);
    debugPrint('FLUTTOWER_PROFILE_WAVE5_START');
    await tester.tap(find.text(strings.startWave));
    await tester.pump();
    final clock = Stopwatch()..start();
    while (!game.match.isFinished &&
        clock.elapsed < const Duration(seconds: 75)) {
      await tester.pump(const Duration(milliseconds: 80));
    }
    clock.stop();
    final waveEnd = now();
    debugPrint('FLUTTOWER_PROFILE_WAVE5_END');
    ranges['wave5'] = (waveStart, waveEnd);
    expect(game.match.phase, MatchPhase.victory);
    expect(game.match.currentWave, 5);
    expect(game.match.lives, 10);
    expect(game.match.defeatedEnemies, 45);
    expect(game.match.balance, 300);
    await tester.pump(const Duration(milliseconds: 300));
    final restartStart = now();
    await tester.tap(find.text(strings.playAgain));
    await tester.pump(const Duration(milliseconds: 650));
    final restartEnd = now();
    ranges['restart'] = (restartStart, restartEnd);
    final restarted = tester
        .state<GameWidgetState<TowerDefenseGame>>(finder)
        .currentGame;
    expect(restarted.match.balance, 100);
    expect(restarted.match.towers, isEmpty);
    expect(restarted.effects.active, isEmpty);
    // The engine batches its timing callbacks; allow the final frames to arrive.
    await tester.pump(const Duration(seconds: 2));

    final refreshRate = View.of(tester.element(finder)).display.refreshRate;
    final budget = 1000000 / refreshRate;
    final report = <String, Object?>{
      'device_model': const String.fromEnvironment(
        'PROFILE_DEVICE_MODEL',
        defaultValue: 'unspecified',
      ),
      'os': Platform.operatingSystemVersion,
      'refresh_hz': refreshRate,
      'frame_budget_us': budget,
      'fifth_wave_elapsed_ms': clock.elapsedMilliseconds,
    };
    for (final entry in ranges.entries) {
      final (start, end) = entry.value;
      final frames = timings.where((timing) {
        final timestamp = timing.timestampInMicroseconds(FramePhase.vsyncStart);
        return timestamp >= start && timestamp < end;
      }).toList();
      expect(
        frames,
        isNotEmpty,
        reason: '${entry.key} should report device frames',
      );
      report[entry.key] = _summarize(frames, budget);
    }
    binding.reportData = report;
  });
}

Map<String, Object> _summarize(List<FrameTiming> frames, double budget) {
  final ui = frames.map((frame) => frame.buildDuration.inMicroseconds).toList();
  final raster = frames
      .map((frame) => frame.rasterDuration.inMicroseconds)
      .toList();
  return {
    'frames': frames.length,
    'ui': _durations(ui, budget),
    'raster': _durations(raster, budget),
    'samples': [
      for (var i = 0; i < frames.length; i++)
        {
          'ui_us': ui[i],
          'raster_us': raster[i],
          'total_us': frames[i].totalSpan.inMicroseconds,
        },
    ],
  };
}

Map<String, Object> _durations(List<int> values, double budget) {
  final sorted = [...values]..sort();
  final within = values.where((value) => value <= budget).length;
  return {
    'within_budget_percent': within / values.length * 100,
    'within_16_7ms_percent':
        values.where((value) => value <= 16700).length / values.length * 100,
    'p95_us': sorted[(sorted.length * .95).ceil() - 1],
    'max_us': sorted.last,
  };
}
