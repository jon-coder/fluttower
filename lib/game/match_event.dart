import 'dart:math' as math;

import 'combat.dart';

/// A simulation event at an offset (in seconds) within a single update.
sealed class MatchEvent {
  const MatchEvent(this.elapsed);

  final double elapsed;
}

final class ShotEvent extends MatchEvent {
  const ShotEvent(super.elapsed, this.shot);

  final Shot shot;
}

final class EliminationEvent extends MatchEvent {
  const EliminationEvent(super.elapsed, this.position, this.reward);

  final math.Point<double> position;
  final int reward;
}

final class EscapeEvent extends MatchEvent {
  const EscapeEvent(super.elapsed);
}
