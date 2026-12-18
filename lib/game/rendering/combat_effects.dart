import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../design/game_theme.dart';
import '../board.dart';
import '../match_event.dart';
import '../tower.dart';

class TowerAppearance {
  TowerAppearance(this.level, {required this.previousLevel});

  final int level;
  final int previousLevel;
  double age = 0;
  double get assembly => previousLevel > 0 ? 1 : (age / .32).clamp(0, 1);
  double crystalLight(int index) => index < previousLevel
      ? 1
      : ((age -
                    (previousLevel == 0 ? .16 : 0) -
                    (index - previousLevel) * .12) /
                .25)
            .clamp(0, 1);
}

class TimedEffect {
  TimedEffect(this.event, this.age);

  final MatchEvent event;
  double age;
  double get lifetime => switch (event) {
    ShotEvent() => .25,
    EliminationEvent() => .8,
    EscapeEvent() => .55,
  };
  double get progress => (age / lifetime).clamp(0, 1);
}

/// Presentation-only timeline, advanced by the same clock as the match.
class CombatEffects {
  final _effects = <TimedEffect>[];
  final _appearances = <Cell, TowerAppearance>{};
  final basePulse = ValueNotifier<double>(0);
  bool _reduceMotion = false;

  bool get reduceMotion => _reduceMotion;
  set reduceMotion(bool value) {
    if (_reduceMotion == value) return;
    _reduceMotion = value;
    _updateBaseSignal();
  }

  String Function(int) rewardLabel = (reward) => "+$reward";

  Iterable<TimedEffect> get active => List.unmodifiable(_effects);

  void syncTowers(Iterable<Tower> towers) {
    for (final tower in towers) {
      final old = _appearances[tower.cell];
      if (old?.level != tower.level) {
        _appearances[tower.cell] = TowerAppearance(
          tower.level,
          previousLevel: old?.level ?? 0,
        );
      }
    }
  }

  TowerAppearance appearance(Tower tower) => _appearances[tower.cell]!;

  void advance(double dt, Iterable<MatchEvent> events) {
    for (final appearance in _appearances.values) {
      appearance.age += dt;
    }
    for (final effect in _effects) {
      effect.age += dt;
    }
    for (final event in events) {
      final effect = TimedEffect(event, math.max(0, dt - event.elapsed));
      if (effect.progress < 1) _effects.add(effect);
    }
    _effects.removeWhere((effect) => effect.progress >= 1);
    _updateBaseSignal();
  }

  void _updateBaseSignal() {
    var pulse = 0.0;
    for (final effect in _effects) {
      if (effect.event is EscapeEvent) {
        pulse = math.max(
          pulse,
          reduceMotion
              ? 1.0
              : (1 - effect.progress) *
                    (.65 + .35 * math.cos(effect.progress * math.pi * 4)),
        );
      }
    }
    basePulse.value = pulse;
  }

  void dispose() {
    _effects.clear();
    _appearances.clear();
    basePulse.dispose();
  }

  void render(Canvas canvas, BoardLayout layout) {
    final size = layout.cellSize;
    for (final effect in _effects) {
      final progress = reduceMotion ? 0.0 : effect.progress;
      final opacity = 1 - progress;
      switch (effect.event) {
        case ShotEvent(:final shot):
          final source = layout.cellCenter(shot.tower.cell);
          final target = layout.positionCenter(shot.target.x, shot.target.y);
          canvas.drawLine(
            source,
            target,
            Paint()
              ..color = GameColors.selection.withValues(alpha: opacity * .45)
              ..strokeWidth = size * .18
              ..strokeCap = StrokeCap.round,
          );
          canvas.drawLine(
            source,
            target,
            Paint()
              ..color = GameColors.text.withValues(alpha: opacity)
              ..strokeWidth = size * .055
              ..strokeCap = StrokeCap.round,
          );
          canvas.drawCircle(
            source,
            size * (.13 + progress * .1),
            Paint()..color = GameColors.selection.withValues(alpha: opacity),
          );
          canvas.drawCircle(
            target,
            size * (.12 + progress * .2),
            Paint()
              ..color = GameColors.text.withValues(alpha: opacity)
              ..style = PaintingStyle.stroke
              ..strokeWidth = size * .065,
          );
        case EliminationEvent(:final position, :final reward):
          final origin = layout.positionCenter(position.x, position.y);
          for (var i = 0; i < (reduceMotion ? 0 : 4); i++) {
            final angle = i * math.pi / 2 + math.pi / 4;
            final offset =
                Offset(math.cos(angle), math.sin(angle)) *
                size *
                (.12 + progress * .35);
            canvas.drawCircle(
              origin + offset,
              size * .045 * opacity,
              Paint()..color = GameColors.economy.withValues(alpha: opacity),
            );
          }
          _label(
            canvas,
            rewardLabel(reward),
            origin.translate(0, -size * (.28 + progress * .6)),
            layout,
          );
        case EscapeEvent():
          // The gate and HUD pulse share this event's timeline.
          break;
      }
    }
    if (basePulse.value > 0) {
      final gate = layout.cellRect(Board.waypoints.last).deflate(size * .03);
      canvas.drawRRect(
        RRect.fromRectAndRadius(gate, Radius.circular(size * .13)),
        Paint()
          ..color = GameColors.danger.withValues(alpha: basePulse.value * .35),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(gate, Radius.circular(size * .13)),
        Paint()
          ..color = GameColors.danger.withValues(alpha: basePulse.value)
          ..style = PaintingStyle.stroke
          ..strokeWidth = size * .07,
      );
    }
  }

  void _label(Canvas canvas, String label, Offset center, BoardLayout layout) {
    final size = layout.cellSize;
    final text = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          fontFamily: 'Roboto',
          fontSize: math.max(10, size * .31),
          fontWeight: FontWeight.w700,
          color: GameColors.economy,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final padding = size * .07;
    final minX = layout.bounds.left + padding;
    final maxX = math.max(minX, layout.bounds.right - text.width - padding);
    final origin = Offset(
      (center.dx - text.width / 2).clamp(minX, maxX),
      center.dy - text.height / 2,
    );
    final background = (origin & text.size).inflate(size * .07);
    canvas.drawRRect(
      RRect.fromRectAndRadius(background, Radius.circular(size * .12)),
      Paint()..color = GameColors.background.withValues(alpha: .9),
    );
    text.paint(canvas, origin);
    text.dispose();
  }
}
