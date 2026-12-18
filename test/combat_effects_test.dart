import 'package:flutter_test/flutter_test.dart';
import 'package:fluttower/game/enemy.dart';
import 'package:fluttower/game/match_event.dart';
import 'package:fluttower/game/match_state.dart';
import 'package:fluttower/game/rendering/combat_effects.dart';
import 'package:fluttower/game/tower_defense_game.dart';

void main() {
  test('two shots on one enemy produce exactly one reward effect', () {
    final match = MatchState();
    final effects = CombatEffects();
    addTearDown(match.dispose);
    addTearDown(effects.dispose);
    expect(match.build(0, 1), isTrue);
    expect(match.build(1, 1), isTrue);
    match.addEnemy(Enemy());
    final events = <MatchEvent>[];
    expect(match.update(.1, events: events), hasLength(2));
    effects.advance(.1, events);
    expect(match.defeatedEnemies, 1);
    expect(match.balance, 10);
    expect(events.whereType<ShotEvent>(), hasLength(2));
    final eliminated = events.whereType<EliminationEvent>().single;
    expect(eliminated.elapsed, 0);
    expect(eliminated.reward, 10);
    expect(
      effects.active.where((effect) => effect.event is EliminationEvent),
      hasLength(1),
    );
    expect(effects.active.first.age, .1);
    events.clear();
    match.update(.2, events: events);
    effects.advance(.2, events);
    expect(events, isEmpty);
    expect(match.balance, 10);
    expect(
      effects.active.where((effect) => effect.event is EliminationEvent),
      hasLength(1),
    );
    effects.advance(.6, []);
    expect(effects.active, isEmpty);
  });

  test('arrival pulse and assembly freeze on pause and expire on resume', () {
    final game = TowerDefenseGame();
    addTearDown(game.onDispose);
    expect(game.match.build(0, 0), isTrue);
    final tower = game.match.towers.single;
    final appearance = game.effects.appearance(tower);
    expect(appearance.assembly, 0);
    final enemy = Enemy();
    enemy.advance(enemy.timeToBase - .1);
    game.match.addEnemy(enemy);
    game.update(.1);
    expect(game.match.lives, 9);
    expect(game.match.balance, 50);
    expect(game.effects.active.single.event, isA<EscapeEvent>());
    expect(game.effects.active.single.event.elapsed, closeTo(.1, 1e-9));
    expect(game.effects.basePulse.value, greaterThan(0));
    expect(appearance.assembly, greaterThan(0));
    final pulse = game.effects.basePulse.value;
    final age = appearance.age;
    game.match.pause();
    game.update(4);
    expect(game.effects.basePulse.value, pulse);
    expect(appearance.age, age);
    game.match.resume();
    game.update(1);
    expect(game.effects.basePulse.value, 0);
    expect(game.effects.active, isEmpty);
    expect(appearance.assembly, 1);
    expect(appearance.crystalLight(0), 1);
    expect(game.match.upgrade(tower), isTrue);
    final upgrade = game.effects.appearance(tower);
    expect(upgrade.crystalLight(0), 1);
    expect(upgrade.crystalLight(1), 0);
    game.update(.3);
    expect(upgrade.crystalLight(1), 1);
  });
}
